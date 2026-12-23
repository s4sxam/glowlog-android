package dev.quietlight.glowlog

import android.content.ActivityNotFoundException
import android.content.BroadcastReceiver
import android.content.Context
import android.content.IntentFilter
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val reminders by lazy { ReminderBridge(this) }
    private val updates by lazy { AppUpdateInstaller(this) }
    // Only discontinuities need a native event. Flutter owns the minute timer.
    private val clockChanges = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) {
            flutterEngine?.let {
                MethodChannel(it.dartExecutor.binaryMessenger, "dev.quietlight.glowlog/clock")
                    .invokeMethod("changed", null)
            }
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        reminders.open(intent)
    }

    override fun onResume() {
        super.onResume()
        val filter = IntentFilter(Intent.ACTION_TIME_CHANGED).apply {
            addAction(Intent.ACTION_TIMEZONE_CHANGED)
        }
        if (Build.VERSION.SDK_INT >= 33) registerReceiver(clockChanges, filter, RECEIVER_NOT_EXPORTED)
        else registerReceiver(clockChanges, filter)
        reminders.foreground(true)
        updates.foreground(true)
    }

    override fun onPause() {
        updates.foreground(false)
        unregisterReceiver(clockChanges)
        reminders.foreground(false)
        super.onPause()
    }

    override fun onDestroy() {
        updates.close()
        super.onDestroy()
    }

    override fun onRequestPermissionsResult(
        requestCode: Int, permissions: Array<out String>, grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        reminders.permissionResult(requestCode)
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        // Protect the entire host, including transient routes and the first frame.
        window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
        super.onCreate(savedInstanceState)
    }

    override fun configureFlutterEngine(engine: FlutterEngine) {
        super.configureFlutterEngine(engine)
        reminders.attach(engine)
        CoreHost.setUp(engine.dartExecutor.binaryMessenger, CoreBootstrap(applicationContext))
        MethodChannel(engine.dartExecutor.binaryMessenger, "dev.quietlight.glowlog/host")
            .setMethodCallHandler { call, result ->
                val uri = Uri.fromParts("package", packageName, null)
                try {
                    if (updates.handle(call, result)) return@setMethodCallHandler
                    when (call.method) {
                        "appVersion" -> {
                            val installed = packageManager.getPackageInfo(packageName, 0)
                            @Suppress("DEPRECATION")
                            val code = if (Build.VERSION.SDK_INT >= 28) installed.longVersionCode
                                else installed.versionCode.toLong()
                            result.success(mapOf("name" to installed.versionName, "code" to code))
                            return@setMethodCallHandler
                        }
                        "vaultOpen" -> {
                            startActivity(VaultActivity.intent(
                                this, call.argument<String>("action") ?: "home",
                                call.argument<String>("week"),
                                call.argument<Map<String, String>>("markers") ?: emptyMap()
                            ).putExtra("appearance", call.argument<String>("appearance"))
                             .putExtra("reduce", call.argument<Boolean>("reduce") == true))
                            result.success(true)
                            return@setMethodCallHandler
                        }
                        "vaultStatus" -> {
                            result.success(VaultActivity.configured(this))
                            return@setMethodCallHandler
                        }
                        "secure" -> {
                            result.success(window.attributes.flags and WindowManager.LayoutParams.FLAG_SECURE != 0)
                            return@setMethodCallHandler
                        }
                        "awake" -> window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                        "sleep" -> window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                        "dial" -> startActivity(Intent(Intent.ACTION_DIAL))
                        "settings" -> startActivity(Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, uri))
                        "notifications" -> startActivity(Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                            .putExtra(Settings.EXTRA_APP_PACKAGE, packageName))
                        "textSize" -> startActivity(Intent(Settings.ACTION_DISPLAY_SETTINGS))
                        "language" -> if (Build.VERSION.SDK_INT >= 33) {
                            startActivity(Intent(Settings.ACTION_APP_LOCALE_SETTINGS, uri))
                        } else {
                            result.success(false)
                            return@setMethodCallHandler
                        }
                        else -> {
                            result.notImplemented()
                            return@setMethodCallHandler
                        }
                    }
                    result.success(true)
                } catch (_: ActivityNotFoundException) {
                    result.success(false)
                } catch (_: SecurityException) {
                    result.success(false)
                }
            }
    }
}
