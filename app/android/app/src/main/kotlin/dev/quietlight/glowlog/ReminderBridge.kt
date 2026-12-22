package dev.quietlight.glowlog

import android.Manifest
import android.app.Activity
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import dev.quietlight.glowlog.delivery.*
import io.flutter.embedding.engine.FlutterEngine
import java.lang.ref.WeakReference
import java.util.concurrent.RejectedExecutionException
import java.util.concurrent.TimeUnit
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.suspendCancellableCoroutine

private const val REQUEST = 3519
private val mainThread = Handler(Looper.getMainLooper())

class ReminderBridge(private val activity: Activity) : ReminderHost {
    private var events: ReminderEvents? = null
    private var waiting: (() -> Unit)? = null

    companion object {
        @Volatile private var current = WeakReference<ReminderBridge>(null)
        @Volatile var visible = false
            private set

        internal fun signal() {
            mainThread.post {
                val events = current.get()?.events ?: return@post
                if (visible) CoroutineScope(Dispatchers.Main).launch {
                    // The Flutter engine may be starting or going away. The journal
                    // still owns the receipt and will offer it at the next resume.
                    try { events.changed() } catch (_: Exception) { }
                }
            }
        }

        /** Called on a wipe worker before ActivityManager clears app storage. */
        fun clearBlocking(context: Context) {
            check(Looper.myLooper() != Looper.getMainLooper())
            alarmLane.submit {
                operate(context.applicationContext, command = ReminderCommand(
                    version = 1L, operation = ReminderOperation.CLEAR, routes = emptyList()
                ))
            }.get(8, TimeUnit.SECONDS)
        }
    }

    fun attach(engine: FlutterEngine) {
        val messenger = engine.dartExecutor.binaryMessenger
        ReminderHost.setUp(messenger, this)
        events = ReminderEvents(messenger)
        current = WeakReference(this)
        open(activity.intent)
    }

    fun foreground(value: Boolean) {
        if (current.get() === this) visible = value
    }

    fun open(intent: Intent?) {
        val (op, nonce) = intent?.reminderToken(ENTRY) ?: return
        if (op != "open") return
        try {
            alarmLane.execute {
                try {
                    operate(activity.applicationContext, op, nonce)
                    signal()
                } catch (_: Exception) { /* Never route invalid or unreadable entries. */ }
            }
        } catch (_: RejectedExecutionException) { /* ordinary launch */ }
    }

    fun permissionResult(code: Int) {
        if (code != REQUEST) return
        val complete = waiting
        waiting = null
        complete?.invoke()
    }

    private fun settings(operation: ReminderOperation) {
        val uri = Uri.fromParts("package", activity.packageName, null)
        val target = when (operation) {
            ReminderOperation.OPEN_CHANNEL -> Intent(Settings.ACTION_CHANNEL_NOTIFICATION_SETTINGS)
                .putExtra(Settings.EXTRA_APP_PACKAGE, activity.packageName)
                .putExtra(Settings.EXTRA_CHANNEL_ID, ROUTINE_CHANNEL)
            ReminderOperation.OPEN_EXACT -> {
                if (Build.VERSION.SDK_INT < 31 || AlarmAndroid(activity).exact) return
                Intent(Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM, uri)
            }
            ReminderOperation.OPEN_BATTERY -> Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, uri)
            else -> Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                .putExtra(Settings.EXTRA_APP_PACKAGE, activity.packageName)
        }
        try {
            activity.startActivity(target)
        } catch (_: android.content.ActivityNotFoundException) {
            activity.startActivity(Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, uri))
        }
    }

    override suspend fun execute(command: ReminderCommand): ReminderStatus =
        suspendCancellableCoroutine { continuation ->
            dispatch(command) { result ->
                if (continuation.isActive) continuation.resumeWith(result)
            }
        }

    private fun dispatch(command: ReminderCommand, callback: (Result<ReminderStatus>) -> Unit) {
        fun fail() = callback(Result.failure(IllegalStateException("REMINDER_UNAVAILABLE")))
        fun run() {
            try {
                alarmLane.execute {
                    val result = try {
                        Result.success(requireNotNull(operate(activity.applicationContext, command = command)))
                    } catch (_: Exception) {
                        Result.failure(IllegalStateException("REMINDER_UNAVAILABLE"))
                    }
                    mainThread.post { callback(result) }
                }
            } catch (_: RejectedExecutionException) { fail() }
        }
        var requestedHere = false
        try {
            require(command.version == 1L)
            when (command.operation) {
                ReminderOperation.REQUEST -> {
                    if (Build.VERSION.SDK_INT >= 33 &&
                        activity.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) !=
                        PackageManager.PERMISSION_GRANTED) {
                        check(waiting == null)
                        requestedHere = true
                        waiting = { run() }
                        activity.requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), REQUEST)
                        return
                    }
                }
                ReminderOperation.OPEN_EXACT, ReminderOperation.OPEN_NOTIFICATIONS,
                ReminderOperation.OPEN_CHANNEL, ReminderOperation.OPEN_BATTERY -> settings(command.operation)
                else -> Unit
            }
            run()
        } catch (_: Exception) {
            if (requestedHere) waiting = null
            fail()
        }
    }
}
