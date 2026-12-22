package dev.quietlight.glowlog

import java.time.Instant
import java.time.LocalDate
import java.time.ZoneId

/** The civil day is independent of how many elapsed hours it contains. */
internal object AlarmPolicy {
    const val MINUTE = 60_000L
    const val FOLLOW_UP = 30L * MINUTE
    const val LATEST = 10L * MINUTE

    fun local(day: Long, minute: Int, zone: ZoneId): Long {
        require(minute in 0..1439)
        val desired = LocalDate.ofEpochDay(day).atStartOfDay().plusMinutes(minute.toLong())
        // atZone alone keeps the offset into a DST gap, e.g. 02:30 → 03:30.
        // GlowLog requires the very first valid instant, e.g. 03:00.
        val transition = zone.rules.getTransition(desired)
        return if (transition?.isGap == true) transition.instant.toEpochMilli()
        else desired.atZone(zone).withEarlierOffsetAtOverlap().toInstant().toEpochMilli()
    }

    fun day(at: Long, zone: ZoneId): Long =
        Instant.ofEpochMilli(at).atZone(zone).toLocalDate().toEpochDay()

    fun minute(at: Long, zone: ZoneId): Int =
        Instant.ofEpochMilli(at).atZone(zone).toLocalTime().toSecondOfDay() / 60

    fun quiet(minute: Int, start: Int, end: Int): Boolean {
        require(minute in 0..1439 && start in 0..1439 && end in 0..1439 && start != end)
        return if (start < end) minute in start until end else minute >= start || minute < end
    }

    fun whenAllowed(requested: Long, zone: ZoneId, start: Int, end: Int): Long? {
        if (!quiet(minute(requested, zone), start, end)) return requested
        val day = day(requested, zone)
        val after = local(day, end, zone)
        return after.takeIf {
            it >= requested && day(it, zone) == day && !quiet(minute(it, zone), start, end)
        }
    }

    fun bucket(delay: Long) = when {
        delay < 0 -> "early"
        delay <= MINUTE -> "onTime"
        delay <= LATEST -> "late"
        else -> "missed"
    }

    fun budgetAvailable(limit: Int, spent: Int, reserved: Int): Boolean =
        limit in 1..5 && spent >= 0 && reserved >= 0 && spent + reserved < limit

    fun stillCurrent(token: String, generation: Long, expected: String, revision: Long,
                     state: String, fenced: Boolean): Boolean =
        !fenced && state == "wanted" && token == expected && generation == revision

    fun sameBoot(old: Long, current: Long): Boolean = old >= 0 && old == current
}
