package dev.quietlight.glowlog

import android.app.AlarmManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.SystemClock
import java.util.concurrent.ArrayBlockingQueue
import java.util.concurrent.RejectedExecutionException
import java.util.concurrent.ThreadPoolExecutor
import java.util.concurrent.TimeUnit

internal val alarmLane = ThreadPoolExecutor(
    1, 1, 30, TimeUnit.SECONDS, ArrayBlockingQueue(64)
).apply { allowCoreThreadTimeOut(true) }

private val nonceFormat = Regex("[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}")

internal fun Intent.reminderToken(actionName: String): Pair<String, String>? {
    if (action != actionName) return null
    val uri = data ?: return null
    if (uri.scheme != "glowlog-local" || uri.authority != "reminders") return null
    val parts = uri.pathSegments
    if (parts.size != 2 || !nonceFormat.matches(parts[1])) return null
    return parts[0] to parts[1]
}

/** This receiver never opens a Flutter engine, vault, App DB, or Activity. */
class AlarmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val (op, nonce) = when (intent.action) {
            FIRE -> intent.reminderToken(FIRE)?.takeIf { it.first == "alarm" } ?: return
            ACTION -> intent.reminderToken(ACTION)?.takeIf {
                it.first in setOf("snooze", "skip", "dismiss")
            } ?: return
            Intent.ACTION_LOCKED_BOOT_COMPLETED, Intent.ACTION_BOOT_COMPLETED,
            Intent.ACTION_USER_UNLOCKED, Intent.ACTION_MY_PACKAGE_REPLACED,
            Intent.ACTION_TIMEZONE_CHANGED, Intent.ACTION_TIME_CHANGED,
            AlarmManager.ACTION_SCHEDULE_EXACT_ALARM_PERMISSION_STATE_CHANGED -> "repair" to ""
            else -> return
        }
        val app = context.applicationContext
        val deadline = SystemClock.elapsedRealtime() + 7000L
        val pending = goAsync()
        try {
            alarmLane.execute {
                try {
                    if (SystemClock.elapsedRealtime() < deadline) {
                        operate(app, op, nonce)
                        ReminderBridge.signal()
                    }
                } catch (_: Exception) {
                    // No fallback from untrusted extras. Foreground reconcile retries
                    // future slots, while durable unknown claims never replay.
                } finally { pending.finish() }
            }
        } catch (_: RejectedExecutionException) { pending.finish() }
    }
}
