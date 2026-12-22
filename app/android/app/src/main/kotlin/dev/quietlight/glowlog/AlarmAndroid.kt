package dev.quietlight.glowlog

import android.Manifest
import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.SystemClock
import android.os.UserManager
import android.provider.Settings
import org.json.JSONObject

internal const val ROUTINE_CHANNEL = "glowlog.routines"
internal const val FIRE = "dev.quietlight.glowlog.reminder.FIRE"
internal const val ACTION = "dev.quietlight.glowlog.reminder.ACTION"
internal const val ENTRY = "dev.quietlight.glowlog.reminder.ENTRY"
private const val TAG_ID = 7
private const val FLAGS = PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT

/** Android is the only notification and alarm adapter. All PendingIntents are immutable
 * and explicit. Both activity and broadcast routes carry a random nonce, never a path
 * supplied by Flutter. PendingIntent identity does not depend on hashCode(). */
internal class AlarmAndroid(private val context: Context) {
    private val alarm = requireNotNull(context.getSystemService(AlarmManager::class.java))
    private val notifications = requireNotNull(context.getSystemService(NotificationManager::class.java))
    val unlocked get() = context.getSystemService(UserManager::class.java)?.isUserUnlocked == true
    val elapsed get() = SystemClock.elapsedRealtime()
    val boot: Long get() = runCatching {
        Settings.Global.getInt(context.contentResolver, Settings.Global.BOOT_COUNT).toLong()
    }.getOrDefault(-1L)

    val exact get() = Build.VERSION.SDK_INT < 31 || alarm.canScheduleExactAlarms()
    val enabled get() = notifications.areNotificationsEnabled() &&
        (Build.VERSION.SDK_INT < 33 ||
         context.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) == PackageManager.PERMISSION_GRANTED)

    private fun channel(kind: String): String = when (kind) {
        "photo" -> "glowlog.photo_day"
        "weekly", "combined" -> "glowlog.weekly"
        "patch" -> "glowlog.product"
        "timer" -> "glowlog.timer"
        "test" -> "glowlog.test"
        else -> ROUTINE_CHANNEL
    }

    fun channels() {
        val labels = listOf(
            "routine" to R.string.reminder_routines, "weekly" to R.string.reminder_weekly,
            "photo" to R.string.reminder_photo_day, "patch" to R.string.reminder_product,
            "timer" to R.string.reminder_timer, "test" to R.string.reminder_test
        )
        notifications.createNotificationChannels(labels.map { (kind, name) ->
            val importance = if (kind == "routine") NotificationManager.IMPORTANCE_HIGH
                             else NotificationManager.IMPORTANCE_DEFAULT
            NotificationChannel(channel(kind), context.getString(name), importance).apply {
                lockscreenVisibility = Notification.VISIBILITY_PRIVATE
            }
        })
    }

    fun active(kind: String): Boolean {
        val value = notifications.getNotificationChannel(channel(kind)) ?: return false
        return value.importance != NotificationManager.IMPORTANCE_NONE &&
            (kind != "combined" || active("photo"))
    }

    fun allows(kind: String): Boolean = enabled && active(kind)

    private fun intent(action: String, op: String, nonce: String): Intent {
        val target = if (action == ENTRY) MainActivity::class.java else AlarmReceiver::class.java
        return Intent(context, target).setAction(action)
            .setData(Uri.Builder().scheme("glowlog-local").authority("reminders")
                .appendPath(op).appendPath(nonce).build())
    }

    fun arm(id: String, due: Long, relative: Boolean, highPriority: Boolean): String {
        val pi = PendingIntent.getBroadcast(context, 0, intent(FIRE, "alarm", id), FLAGS)
        val type = if (relative) AlarmManager.ELAPSED_REALTIME_WAKEUP else AlarmManager.RTC_WAKEUP
        if (highPriority && exact) {
            try {
                alarm.setExactAndAllowWhileIdle(type, due, pi)
                return "exact"
            } catch (_: SecurityException) {
                // Exact access can change between our check and the Binder call.
            }
        }
        alarm.setAndAllowWhileIdle(type, due, pi)
        return "approximate"
    }

    fun cancel(id: String) {
        val pi = PendingIntent.getBroadcast(context, 0, intent(FIRE, "alarm", id),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_NO_CREATE)
        if (pi != null) {
            alarm.cancel(pi)
            pi.cancel()
        }
        dismiss(id)
    }

    fun dismiss(id: String) = notifications.cancel(id, TAG_ID)

    private fun broadcast(op: String, nonce: String) =
        PendingIntent.getBroadcast(context, 0, intent(ACTION, op, nonce), FLAGS)

    @Suppress("DEPRECATION")
    private fun action(label: String, pending: PendingIntent): Notification.Action =
        Notification.Action.Builder(0, label, pending).build()

    fun post(job: JSONObject, timeout: Long, locked: Boolean = false) {
        val kind = if (locked) "routine" else job.getString("kind")
        val id = job.getString("token")
        val notice = when (kind) {
            "timer" -> R.string.notice_timer
            "test" -> R.string.notice_test
            "patch" -> R.string.notice_patch
            "weekly" -> R.string.notice_weekly
            "combined" -> R.string.notice_both
            "photo" -> R.string.notice_photo
            "follow" -> R.string.notice_follow
            else -> R.string.notice_routine
        }
        fun base(resource: Int) = Notification.Builder(context, channel(kind))
            .setSmallIcon(R.drawable.ic_notification)
            .setContentTitle(context.getString(R.string.app_name))
            .setContentText(context.getString(resource))
            .setOnlyAlertOnce(true)
            .setColor(0xff246b50.toInt())
            .setTimeoutAfter(timeout.coerceAtLeast(1L))

        val builder = base(notice)
            .setPublicVersion(base(R.string.notice_private).build())
            .setVisibility(Notification.VISIBILITY_PRIVATE)
            .setAutoCancel(true)

        if (!locked) {
            val nonce = job.getString("action")
            val launch = intent(ENTRY, "open", nonce).addFlags(
                Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
            val open = PendingIntent.getActivity(context, 0, launch, FLAGS)
            builder.setContentIntent(open)
            builder.setDeleteIntent(broadcast("dismiss", nonce))
            if (kind == "routine" || kind == "snooze" || kind == "follow") {
                builder.addAction(action(context.getString(R.string.notice_start), open))
                if (kind == "routine") {
                    val label = context.getString(R.string.notice_snooze, job.getInt("snooze"))
                    builder.addAction(action(label, broadcast("snooze", nonce)))
                }
                builder.addAction(action(context.getString(R.string.notice_skip), broadcast("skip", nonce)))
            }
        }
        notifications.notify(id, TAG_ID, builder.build())
    }
}
