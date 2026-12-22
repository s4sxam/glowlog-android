package dev.quietlight.glowlog

import android.app.ActivityManager
import android.content.Context
import android.os.Build
import android.os.PowerManager
import dev.quietlight.glowlog.delivery.*
import org.json.JSONArray
import org.json.JSONObject
import java.time.LocalDate
import java.time.ZoneId

private val normal = setOf("routine", "follow", "snooze")
private val nudges = setOf("patch", "weekly", "combined", "photo", "follow")
private val recurring = setOf("routine", "patch", "weekly", "combined", "photo")
private val priorities = listOf("patch", "combined", "weekly", "photo", "follow")
private val JSONObject.id get() = getString("token")
private val JSONObject.kind get() = getString("kind")
private val JSONObject.day get() = getLong("day")
private val JSONObject.at get() = getLong("at")
private val JSONObject.state get() = getString("state")
private val JSONObject.revision get() = getLong("revision")
private val JSONObject.slot get() = getString("slot")
private val JSONObject.route get() = getString("route")
private val JSONObject.relative get() = has("elapsed")
private fun JSONObject.delay(os: AlarmAndroid): Long =
    if (relative) os.elapsed - getLong("elapsed") else System.currentTimeMillis() - at

private fun directBoot(os: AlarmAndroid, index: AlarmJournal, op: String, nonce: String) {
    val rows = index.data.rows("routines")
    val zone = ZoneId.systemDefault()
    val now = System.currentTimeMillis()
    for (row in rows) {
        if (row.state != "wanted" || row.getString("channel") != ROUTINE_CHANNEL) continue
        val original = row.at
        val day = AlarmPolicy.day(original, zone)
        if (op == "alarm" && row.id != nonce) continue
        if (op == "repair") {
            // An opaque instant alone cannot disambiguate an arbitrary zone jump.
            // Keep only slots whose original minute/day still agrees with this zone.
            val delta = AlarmPolicy.local(day, row.getInt("minute"), zone)
            val mask = 1 shl (LocalDate.ofEpochDay(day).dayOfWeek.value - 1)
            if (row.getInt("mask") != mask || delta != original || original <= now) continue
        }
        if (!os.allows("routine")) continue
        if (original > now) {
            os.arm(row.id, original, false, true)
        } else if (op == "alarm" && now - original <= AlarmPolicy.LATEST &&
            AlarmPolicy.day(now, zone) == day &&
            AlarmPolicy.local(day, row.getInt("minute"), zone) == original &&
            (1 shl (LocalDate.ofEpochDay(day).dayOfWeek.value - 1)) == row.getInt("mask")) {
            // Persist the unknown outcome *before* asking NotificationManager.
            row.put("state", "unknown")
            index.writeIndex(rows)
            os.post(row, AlarmPolicy.local(day + 1, 0, zone) - now, locked = true)
            row.put("state", "locked")
            index.writeIndex(rows)
        }
    }
}

/** Entry point shared by the receiver and the Flutter bridge. Both run exclusively
 * on one serial lane. Construct no credential-protected object before the unlock probe. */
internal fun operate(context: Context, op: String = "", nonce: String = "",
                     command: ReminderCommand? = null): ReminderStatus? {
    val os = AlarmAndroid(context)
    os.channels()
    AlarmJournal(context, true).use { index ->
        if (!os.unlocked) {
            require(command == null)
            directBoot(os, index, op, nonce)
            return null
        }
        AlarmJournal(context, false).use { store ->
            val engine = AlarmEngine(context, os, store, index)
            if (command != null) return engine.execute(command)
            when (op) {
                "repair" -> engine.repair()
                "alarm" -> engine.fire(nonce)
                "open", "skip", "snooze", "dismiss" -> engine.engage(op, nonce)
            }
            return null
        }
    }
}

private class AlarmEngine(
    private val context: Context,
    private val os: AlarmAndroid,
    private val store: AlarmJournal,
    private val index: AlarmJournal,
) {
    private val data = store.data
    private val namespace = data.optString("namespace").ifEmpty { token() }
    private val zone = ZoneId.systemDefault()
    private val today get() = LocalDate.now(zone).toEpochDay()
    private val now get() = System.currentTimeMillis()
    private val jobs = data.rows("jobs")
    private val events = data.rows("entries")
    private val ledger = data.rows("ledger")
    private val fenced get() = data.optBoolean("fenced")
    private val limit get() = data.optInt("budget", 3)
    private val boot = os.boot

    init {
        // Import locked claims before any new admission, including a repeated boot.
        val outcomes = index.data.rows("routines").filter { it.state != "wanted" }
        for (claim in outcomes) {
            val row = jobs.firstOrNull { it.id == claim.id && it.revision == claim.revision &&
                it.kind == "routine" && it.state == "wanted" } ?: continue
            row.put("state", claim.state)
            record(row, "unknown").put("claim", true)
        }
        if (outcomes.isNotEmpty()) save()
    }

    private fun save() {
        data.put("namespace", namespace)
            .put("ledger", JSONArray(ledger))
            .put("entries", JSONArray(events))
            .put("jobs", JSONArray(jobs))
        store.save()
    }

    private fun mirror() {
        val rows = if (fenced) emptyList() else jobs.filter {
            it.kind == "routine" && it.state == "wanted"
        }.map {
            JSONObject().put("token", it.id).put("revision", it.revision)
                .put("minute", it.getInt("minute")).put("at", it.at)
                .put("mask", 1 shl (LocalDate.ofEpochDay(it.day).dayOfWeek.value - 1))
                .put("channel", ROUTINE_CHANNEL).put("state", "wanted")
        }
        index.writeIndex(rows)
    }

    private fun record(row: JSONObject, outcome: String): JSONObject {
        val receipt = JSONObject().put("day", row.day).put("slot", row.slot)
            .put("kind", row.kind).put("state", outcome)
            .put("mode", row.optString("mode", "unknown"))
        ledger.add(receipt)
        return receipt
    }

    private fun spent(day: Long) = ledger.count { it.day == day && it.optBoolean("charge") }
    private fun claimed(row: JSONObject) = ledger.any { it.slot == row.slot && it.optBoolean("claim") }
    private fun quiet(at: Long) = data.optBoolean("quiet") &&
        AlarmPolicy.quiet(AlarmPolicy.minute(at, zone), data.getInt("start"), data.getInt("end"))

    private fun reserve(row: JSONObject): Int {
        val other = jobs.filter {
            it !== row && it.kind in nudges && it.day == row.day && it.state == "wanted" &&
                it.at >= row.at - AlarmPolicy.LATEST && !claimed(it) && os.allows(it.kind)
        }
        val byPriority = compareBy<JSONObject>({ priorities.indexOf(it.kind) }, { it.at }, { it.slot })
        return other.count { byPriority.compare(it, row) < 0 }
    }

    private fun expire(row: JSONObject, reason: String) {
        row.put("state", reason)
        row.remove("action")
        record(row, reason)
    }

    private fun child(parent: JSONObject, kind: String, due: Long): JSONObject =
        JSONObject(parent.toString()).apply {
            put("kind", kind).put("at", due).put("token", token()).put("state", "wanted")
            put("parent", parent.id).put("slot", parent.slot + "/" + kind)
            remove("action")
            remove("engaged")
            remove("posted")
            remove("mode")
        }

    private fun follow(parent: JSONObject) {
        if (!data.optBoolean("follow") || limit == 0 || parent.state != "submitted" ||
            parent.has("engaged") || parent.kind != "routine" ||
            jobs.any { it.optString("parent") == parent.id }) return
        val at = parent.getLong("posted") + AlarmPolicy.FOLLOW_UP
        if (AlarmPolicy.day(at, zone) != parent.day || quiet(at) || at <= now) return
        jobs.add(child(parent, "follow", at))
    }

    /** A job ID describes a single civil slot. A new arm token invalidates all old
     * Android callbacks, even when the user edits back to the previous clock time. */
    private fun projected(job: ReminderJob): JSONObject? {
        require(job.key.isNotEmpty() && job.key.length <= 256)
        require(job.day in today..(today + 6) && job.minute in 0L..1439L && job.generation >= 0)
        val kind = when (job.kind) {
            ReminderKind.ROUTINE -> "routine"
            ReminderKind.PATCH -> "patch"
            ReminderKind.TIMER -> "timer"
            ReminderKind.COMBINED -> "combined"
            ReminderKind.WEEKLY -> "weekly"
            else -> "photo"
        }
        val route = opaque(namespace, job.key)
        val family = when (kind) {
            "weekly", "combined", "photo" -> "weekly"
            "timer" -> "timer/" + job.elapsedDeadline
            else -> kind
        }
        val slot = opaque(namespace, route + "/" + job.day + "/" + family)
        val result = JSONObject().put("token", token()).put("slot", slot)
            .put("route", route).put("day", job.day).put("kind", kind)
            .put("revision", job.generation).put("minute", job.minute)
            .put("state", "wanted")
        if (kind == "timer") {
            if (!AlarmPolicy.sameBoot(job.boot, boot) || job.day != today) return null
            val due = now + (job.elapsedDeadline - os.elapsed)
            if (AlarmPolicy.day(due, zone) != job.day) return null
            result.put("at", due).put("elapsed", job.elapsedDeadline).put("boot", boot)
        } else {
            if (kind == "routine") {
                require(job.snooze == 5L || job.snooze == 10L || job.snooze == 15L)
                result.put("snooze", job.snooze)
            }
            var at = AlarmPolicy.local(job.day, job.minute.toInt(), zone)
            if (kind in nudges && quiet(at)) {
                at = AlarmPolicy.whenAllowed(at, zone, data.getInt("start"), data.getInt("end"))
                    ?: return null
            }
            if (AlarmPolicy.day(at, zone) != job.day) return null
            result.put("at", at)
        }
        return result
    }

    private fun replace(plan: ReminderPlan) {
        require(plan.today == today && plan.jobs.size <= 512 && plan.budget in 0L..5L)
        require(plan.quietStart in 0L..1439L && plan.quietEnd in 0L..1439L &&
            plan.quietStart != plan.quietEnd)
        data.put("quiet", plan.quiet).put("start", plan.quietStart).put("end", plan.quietEnd)
            .put("budget", plan.budget).put("follow", plan.follow)
        val next = mutableListOf<JSONObject>()
        val seen = mutableSetOf<String>()
        for (job in plan.jobs) {
            val candidate = projected(job) ?: continue
            require(seen.add(candidate.slot))
            val found = jobs.firstOrNull { row ->
                row.slot == candidate.slot && row.kind == candidate.kind && row.revision == candidate.revision &&
                    (row.kind == "timer" || row.at == candidate.at) &&
                    row.optInt("snooze") == candidate.optInt("snooze")
            }
            if (found != null) {
                next.add(found)
            } else if (candidate.delay(os) < 0 && !claimed(candidate)) {
                next.add(candidate)
            }
        }
        val keep = next.mapTo(mutableSetOf()) { it.id }
        for (old in jobs) {
            if (old.kind == "test" && old.day == today) next.add(old)
            if (old.optString("parent") in keep &&
                (old.kind == "snooze" || old.kind == "follow" && plan.follow && !quiet(old.at))) {
                next.add(old)
            }
        }
        val obsolete = jobs.filter { it !in next }
        // A stale alarm dispatched after this swap can no longer find a valid token.
        index.writeIndex(emptyList())
        jobs.clear()
        jobs.addAll(next)
        for (parent in jobs.filter { it.kind == "routine" }) follow(parent)
        for (old in obsolete) {
            if (old.state == "wanted" && old.kind == "routine") {
                val outcome = when {
                    old.optString("mode") == "blocked" -> "blocked"
                    old.optString("mode") == "repair" -> "unknown"
                    old.delay(os) > AlarmPolicy.LATEST -> "missed"
                    else -> "cancelled"
                }
                record(old, outcome)
            }
        }
        data.put("fenced", false).put("zone", zone.id)
        save()
        obsolete.forEach { os.cancel(it.id) }
        repair()
    }

    private fun arm(row: JSONObject) {
        if (row.state != "wanted" || (fenced && row.kind != "test")) return
        if (!os.allows(row.kind)) {
            os.cancel(row.id)
            row.put("mode", "blocked")
            return
        }
        val due = if (row.relative) row.getLong("elapsed") else row.at
        try {
            row.put("mode", os.arm(row.id, due, row.relative, row.kind !in nudges))
        } catch (_: RuntimeException) {
            row.put("mode", "repair")
        }
    }

    /** Keep the Android request count bounded independently from the journal.
     * One slot is reserved for maintenance; consume the earliest two active
     * elapsed cues first. Never re-arm jobs whose callbacks could be in flight.
     */
    private fun refill(rearm: Boolean = false) {
        if (fenced) return
        val order = compareBy<JSONObject>({ it.at }, { priorities.indexOf(it.kind) }, { it.slot })
        val future = jobs.filter { it.state == "wanted" && it.delay(os) < 0 }.sortedWith(order)
        val (cues, calendar) = future.partition { it.kind == "timer" || it.kind == "test" }
        val active = cues.take(2)
        val selected = (active + calendar.take(minOf(30, 31 - active.size))).toSet()
        for (row in future) {
            if (row !in selected) {
                if (row.optString("mode") in setOf("exact", "approximate")) os.cancel(row.id)
                row.put("mode", "queued")
            }
        }
        for (row in selected) {
            if (rearm || row.optString("mode") !in setOf("exact", "approximate")) arm(row)
        }
    }

    fun repair() {
        val zoneChange = data.optString("zone", zone.id) != zone.id
        val retired = mutableSetOf<String>()
        ledger.removeAll { it.day < today - 28 }
        events.removeAll { it.day < today - 28 }
        for (row in jobs) {
            if (row.day < today || row.relative && !AlarmPolicy.sameBoot(row.getLong("boot"), boot)) {
                retired.add(row.id)
                if (row.state == "wanted") {
                    val outcome = when {
                        row.kind != "routine" -> "expired"
                        row.optString("mode") == "blocked" -> "blocked"
                        row.optString("mode") == "repair" -> "unknown"
                        else -> "missed"
                    }
                    record(row, outcome)
                }
                continue
            }
            if (zoneChange && row.kind in recurring && row.state == "wanted") {
                val target = AlarmPolicy.local(row.day, row.getInt("minute"), zone)
                retired.add(row.id)
                row.put("token", token()).put("at", target)
                if (target <= now || AlarmPolicy.day(target, zone) != row.day) expire(row, "expired")
            } else if (zoneChange && (row.kind in normal || row.kind in nudges)) {
                retired.add(row.id)
                continue
            }
            if (row.state == "wanted" && row.delay(os) > AlarmPolicy.LATEST) {
                retired.add(row.id)
                expire(row, if (os.allows(row.kind)) "missed" else "blocked")
            }
        }
        jobs.removeAll { it.id in retired && it.kind != "test" }
        data.put("zone", zone.id)
        save()
        mirror()
        retired.forEach { os.cancel(it) }
        refill(rearm = true)
        save()
    }

    fun fire(nonce: String) {
        val job = jobs.firstOrNull { it.id == nonce } ?: return
        if (!AlarmPolicy.stillCurrent(nonce, job.revision, job.id, job.revision, job.state,
                fenced && job.kind != "test") || claimed(job)) return
        if (job.optString("mode") == "queued") return
        if (job.relative && !AlarmPolicy.sameBoot(job.getLong("boot"), boot)) return
        if (!job.relative && data.optString("zone", zone.id) != zone.id) return repair()
        val delay = job.delay(os)
        if (delay < 0) {
            arm(job)
            save()
            return
        }
        val parent = jobs.firstOrNull { it.id == job.optString("parent") }
        val suppressed = when {
            job.day != today && job.kind != "test" -> "expired"
            !os.allows(job.kind) -> "blocked"
            delay > AlarmPolicy.LATEST -> "missed"
            job.kind == "timer" && ReminderBridge.visible -> "foreground"
            job.kind in nudges && quiet(now) -> "quiet"
            job.kind == "follow" && (parent == null || parent.state != "submitted" ||
                parent.has("engaged") || now - parent.getLong("posted") < AlarmPolicy.FOLLOW_UP) -> "engaged"
            job.kind == "snooze" && parent?.optString("engaged") != "snooze" -> "stale"
            job.kind in nudges && !AlarmPolicy.budgetAvailable(limit, spent(job.day), reserve(job)) -> "budget"
            else -> null
        }
        if (suppressed != null) {
            expire(job, suppressed)
            refill()
            save()
            mirror()
            return
        }
        val claim = record(job, "unknown").put("claim", true).put("charge", job.kind in nudges)
        job.put("state", "unknown").put("action", token())
        if (job.kind == "routine") index.writeIndex(emptyList())
        // A killed process between claim and acknowledgment never retries the post or
        // refunds an ambiguous charge. Unknown is kept separate from confirmed attempts.
        save()
        mirror()
        if (!os.allows(job.kind)) {
            claim.put("state", "blocked").put("charge", false)
            job.put("state", "blocked")
            refill()
            save()
            return
        }
        val wall = now
        val lateness = job.delay(os)
        if (lateness !in 0L..AlarmPolicy.LATEST) {
            claim.put("state", "missed").put("charge", false)
            job.put("state", "missed")
            refill()
            save()
            return
        }
        os.post(job, AlarmPolicy.local(today + 1, 0, zone) - wall)
        job.put("state", "submitted").put("posted", wall).put("lateness", lateness)
        claim.put("state", AlarmPolicy.bucket(lateness))
        if (job.kind == "follow") parent?.let { os.dismiss(it.id) }
        follow(job)
        save()
        refill()
        save()
    }

    fun engage(op: String, nonce: String) {
        if (fenced || nonce.isEmpty()) return
        val job = jobs.firstOrNull { it.optString("action") == nonce } ?: return
        if (job.day != today || job.has("engaged") || job.state !in setOf("submitted", "unknown")) return
        if (op == "skip" && job.kind !in normal || op == "snooze" && job.kind != "routine") return
        val family = jobs.filter { it.day == job.day && it.route == job.route && it.kind in normal }
        if (job.kind in normal && family.any { it.optString("engaged") in setOf("open", "dismiss", "skip") }) return
        if (op == "snooze") {
            val delta = job.getLong("snooze") * AlarmPolicy.MINUTE
            val due = now + delta
            if (boot < 0L || AlarmPolicy.day(due, zone) != today || !os.allows("snooze")) return
            val snoozed = child(job, "snooze", due)
                .put("elapsed", os.elapsed + delta).put("boot", boot)
            jobs.add(snoozed)
        }
        val cancel = if (job.kind in normal) family else listOf(job)
        for (related in cancel) {
            related.put("engaged", op)
            related.remove("action")
            if (related.state == "wanted") related.put("state", "cancelled")
        }
        if (op == "open" || op == "skip") {
            // Preserve skips until the ordinary App transaction is durably acknowledged.
            if (events.size >= 32) {
                val replaceable = events.firstOrNull { it.getString("op") != "skip" }
                if (replaceable == null) return
                events.remove(replaceable)
            }
            events.add(JSONObject().put("op", op).put("kind", job.kind)
                .put("route", job.route).put("day", job.day).put("revision", job.revision)
                .put("receipt", token()))
        }
        save()
        cancel.forEach { os.cancel(it.id) }
        refill()
        save()
    }

    private fun entry(routes: List<String>): ReminderEntry? {
        val event = events.firstOrNull() ?: return null
        val action = when {
            event.getString("op") == "skip" -> ReminderAction.SKIP
            event.day != today -> ReminderAction.TODAY
            event.kind == "test" -> ReminderAction.HEALTH
            event.kind == "photo" -> ReminderAction.VAULT
            event.kind == "combined" || event.kind == "weekly" -> ReminderAction.REPORTS
            event.kind in normal || event.kind == "timer" -> ReminderAction.START
            else -> ReminderAction.TODAY
        }
        val index = routes.indexOfFirst { opaque(namespace, it) == event.route }
        return ReminderEntry(event.getString("receipt"), action, event.day, event.revision, index.toLong())
    }

    private fun test() {
        if (jobs.any { it.kind == "test" && it.state == "wanted" &&
                AlarmPolicy.sameBoot(it.getLong("boot"), boot) && it.delay(os) <= AlarmPolicy.LATEST }) return
        jobs.filter { it.kind == "test" }.forEach { os.cancel(it.id) }
        jobs.removeAll { it.kind == "test" }
        val id = token()
        val test = JSONObject().put("token", id).put("kind", "test").put("slot", id)
            .put("route", id).put("day", today).put("revision", 1).put("at", now + 10_000L)
            .put("elapsed", os.elapsed + 10_000L).put("boot", boot)
            .put("state", if (boot < 0L || !os.allows("test")) "blocked" else "wanted")
        jobs.add(test)
        save()
        if (fenced) arm(test) else refill()
        save()
    }

    private fun status(routes: List<String>): ReminderStatus {
        val test = jobs.lastOrNull { it.kind == "test" }
        val outcome = when {
            test == null -> ReminderTest.NONE
            test.state == "unknown" -> ReminderTest.UNCERTAIN
            test.state == "submitted" && test.getLong("lateness") <= AlarmPolicy.MINUTE -> ReminderTest.ON_TIME
            test.state == "submitted" -> ReminderTest.LATE
            test.state == "wanted" && test.optString("mode") != "repair" &&
                test.delay(os) <= AlarmPolicy.LATEST &&
                AlarmPolicy.sameBoot(test.getLong("boot"), boot) -> ReminderTest.PENDING
            else -> ReminderTest.FAILED
        }
        val restricted = Build.VERSION.SDK_INT >= 28 &&
            context.getSystemService(ActivityManager::class.java)?.isBackgroundRestricted == true
        val saver = context.getSystemService(PowerManager::class.java)?.isPowerSaveMode == true
        val routines = ledger.filter { it.kind == "routine" }
        fun count(outcome: String) = routines.count { it.state == outcome }.toLong()
        return ReminderStatus(
            version = 1L, notifications = os.enabled, channel = os.active("routine"),
            timers = os.allows("timer"), exact = os.exact, restricted = restricted,
            saver = saver, spent = spent(today).toLong(), boot = boot, elapsed = os.elapsed,
            test = outcome, testSeconds = if (test == null) 0L else ((-test.delay(os) + 999L) / 1000L).coerceIn(0L, 10L),
            entry = entry(routes), repair = jobs.any { it.state == "wanted" && it.optString("mode") == "repair" },
            pending = fenced, onTime = count("onTime"), late = count("late"), missed = count("missed"),
            blocked = count("blocked"), unknown = count("unknown")
        )
    }

    fun execute(command: ReminderCommand): ReminderStatus {
        require(command.version == 1L)
        when (command.operation) {
            ReminderOperation.PREPARE -> {
                if (!fenced) {
                    index.writeIndex(emptyList())
                    data.put("fenced", true)
                    save()
                }
            }
            ReminderOperation.ABORT -> {
                data.put("fenced", false)
                repair()
            }
            ReminderOperation.PROJECT -> replace(requireNotNull(command.plan))
            ReminderOperation.ACKNOWLEDGE -> {
                if (events.firstOrNull()?.getString("receipt") == command.receipt) {
                    events.removeAt(0)
                    save()
                }
            }
            ReminderOperation.SEND_TEST -> test()
            ReminderOperation.CLEAR -> {
                index.clear()
                store.clear()
                jobs.forEach { os.cancel(it.id) }
                jobs.clear()
                ledger.clear()
                events.clear()
            }
            else -> Unit // permission and system settings are handled by the activity
        }
        return status(command.routes)
    }
}
