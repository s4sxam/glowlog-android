package dev.quietlight.glowlog

import android.app.Activity
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageInfo
import android.content.pm.PackageInstaller
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.Settings
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.IOException
import java.net.URL
import javax.net.ssl.HttpsURLConnection
import kotlin.coroutines.EmptyCoroutineContext
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.NonCancellable
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.TimeoutCancellationException
import kotlinx.coroutines.cancel
import kotlinx.coroutines.currentCoroutineContext
import kotlinx.coroutines.ensureActive
import kotlinx.coroutines.launch
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.withContext
import kotlinx.coroutines.withTimeout

/** Only the explicit, non-exported PendingIntent for the current session can deliver results. */
class UpdateStatusReceiver : BroadcastReceiver() {
    internal companion object {
        var action: String? = null
        var receive: ((Intent) -> Unit)? = null
    }

    override fun onReceive(context: Context, intent: Intent) {
        if (action != null && intent.action == action) receive?.invoke(intent)
    }
}

/** Stage the signed replacement privately. Android owns consent and the atomic package swap. */
internal class AppUpdateInstaller(private val host: Activity) {
    private companion object {
        // An Android task may have more than one Activity instance. Allow one writer only.
        val slot = Mutex()
    }

    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate)
    private val pm get() = host.packageManager
    private val installer get() = pm.packageInstaller
    private val file get() = File(host.cacheDir, "glowlog-update.apk")
    private var running: Job? = null
    private var visible = false
    private var closed = false
    private var confirming = false
    @Volatile private var transfer: HttpsURLConnection? = null

    init {
        // Recover private staging files or abandoned sessions following a process death.
        scope.launch(Dispatchers.IO) {
            if (slot.tryLock()) {
                try {
                    runCatching {
                        file.delete()
                        installer.mySessions.filter { it.appPackageName == host.packageName }
                            .forEach { abandon(it.sessionId) }
                    }
                } finally { slot.unlock() }
            }
        }
    }

    private fun allowed() = runCatching { pm.canRequestPackageInstalls() }.getOrDefault(false)
    private fun active() = visible && !closed && !host.isFinishing && !host.isDestroyed

    fun handle(call: MethodCall, result: MethodChannel.Result): Boolean {
        when (call.method) {
            "canInstallUpdate" -> result.success(allowed())
            "updateSettings" -> result.success(active() && runCatching {
                host.startActivity(Intent(Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                    Uri.fromParts("package", host.packageName, null)))
            }.isSuccess)
            "cancelUpdate" -> result.success(cancel())
            "installUpdate" -> {
                val release = UpdateRelease.parse(call.arguments)
                when {
                    release == null -> result.success("invalid")
                    !active() -> result.success("cancelled")
                    !allowed() -> result.success("permission")
                    !slot.tryLock() -> result.success("busy")
                    else -> running = scope.launch {
                        val status = try {
                            withTimeout(15 * 60_000L) { install(release) }
                        } catch (_: TimeoutCancellationException) {
                            "failed"
                        } catch (_: CancellationException) {
                            "cancelled"
                        } catch (_: SecurityException) {
                            if (allowed()) "failed" else "permission"
                        } catch (_: IOException) {
                            "storage"
                        } catch (_: Exception) {
                            "failed"
                        } finally {
                            confirming = false
                            slot.unlock()
                        }
                        if (!closed) result.success(status)
                    }
                }
            }
            else -> return false
        }
        return true
    }

    fun foreground(active: Boolean) {
        visible = active
        // The Android confirmation screen itself pauses the host. Wait for its result.
        if (!active) cancel()
    }

    private fun cancel(): Boolean {
        val task = running ?: return false
        if (confirming || !task.isActive) return false
        task.cancel()
        transfer?.let { connection ->
            Dispatchers.IO.dispatch(EmptyCoroutineContext) { runCatching { connection.disconnect() } }
        }
        return true
    }

    fun close() {
        closed = true
        cancel()
        scope.cancel()
    }

    private suspend fun download(release: UpdateRelease): String? {
        val context = currentCoroutineContext()
        var url = release.url
        repeat(3) {
            val connection = URL(url).openConnection() as HttpsURLConnection
            transfer = connection
            try {
                context.ensureActive()
                connection.apply {
                    instanceFollowRedirects = false
                    useCaches = false
                    connectTimeout = 15_000
                    readTimeout = 20_000
                    setRequestProperty("Accept-Encoding", "identity")
                    setRequestProperty("Accept", "application/octet-stream")
                }
                when (connection.responseCode) {
                    301, 302, 303, 307, 308 -> {
                        url = connection.getHeaderField("Location") ?: return "invalid"
                        if (!UpdateRelease.allowsRedirect(url)) return "invalid"
                    }
                    200 -> {
                        val length = connection.contentLengthLong
                        if (length >= 0 && length != release.size) return "invalid"
                        val valid = connection.inputStream.use { input ->
                            file.outputStream().use { output ->
                                release.copyVerified(input, output) { context.ensureActive() }
                            }
                        }
                        return if (valid) null else "invalid"
                    }
                    else -> return "network"
                }
            } catch (_: IOException) {
                context.ensureActive()
                return if (host.cacheDir.usableSpace < release.size) "storage" else "network"
            } finally {
                transfer = null
                connection.disconnect()
            }
        }
        return "invalid"
    }

    @Suppress("DEPRECATION")
    private fun PackageInfo.identity(): UpdateIdentity {
        val certificates = if (Build.VERSION.SDK_INT >= 28) signingInfo?.apkContentsSigners else signatures
        val build = if (Build.VERSION.SDK_INT >= 28) longVersionCode else versionCode.toLong()
        return UpdateIdentity(packageName, versionName, build,
            certificates.orEmpty().mapTo(mutableSetOf()) { it.toCharsString() })
    }

    @Suppress("DEPRECATION")
    private fun validPackage(release: UpdateRelease): Boolean {
        val flags = if (Build.VERSION.SDK_INT >= 28) PackageManager.GET_SIGNING_CERTIFICATES
                    else PackageManager.GET_SIGNATURES
        val current = pm.getPackageInfo(host.packageName, flags)
        val candidate = pm.getPackageArchiveInfo(file.path, flags) ?: return false
        return release.accepts(current.identity(), candidate.identity())
    }

    private fun abandon(id: Int) {
        runCatching { installer.abandonSession(id) }
    }

    private suspend fun install(release: UpdateRelease): String {
        var id = -1
        var callback: PendingIntent? = null
        try {
            val failure = withContext(Dispatchers.IO) {
                if (host.cacheDir.usableSpace < release.size * 2) return@withContext "storage"
                download(release)?.let { return@withContext it }
                ensureActive()
                if (!validPackage(release)) return@withContext "invalid"
                if (!allowed()) return@withContext "permission"
                val params = PackageInstaller.SessionParams(PackageInstaller.SessionParams.MODE_FULL_INSTALL)
                params.setAppPackageName(host.packageName)
                params.setSize(release.size)
                if (Build.VERSION.SDK_INT >= 31) {
                    params.setRequireUserAction(PackageInstaller.SessionParams.USER_ACTION_REQUIRED)
                }
                if (Build.VERSION.SDK_INT >= 33) {
                    params.setPackageSource(PackageInstaller.PACKAGE_SOURCE_DOWNLOADED_FILE)
                }
                ensureActive()
                id = installer.createSession(params)
                installer.openSession(id).use { session ->
                    session.openWrite("base.apk", 0, release.size).use { output ->
                        file.inputStream().use { it.copyTo(output) }
                        session.fsync(output)
                    }
                }
                file.delete()
                null
            }
            if (failure != null) return failure
            if (!active()) return "cancelled"
            val completion = CompletableDeferred<String>()
            val owner = currentCoroutineContext()
            val action = "${host.packageName}.UPDATE_STATUS.$id"
            val intent = Intent(host, UpdateStatusReceiver::class.java).setAction(action)
            // PackageInstaller supplies status and confirmation extras at send time.
            val flags = if (Build.VERSION.SDK_INT >= 31) PendingIntent.FLAG_MUTABLE else 0
            val receiver = PendingIntent.getBroadcast(host, id, intent, flags or PendingIntent.FLAG_CANCEL_CURRENT)
            callback = receiver
            UpdateStatusReceiver.action = action
            UpdateStatusReceiver.receive = { event ->
                if (owner[Job]?.isActive == true && !completion.isCompleted) {
                    handleStatus(event)?.let { completion.complete(it) }
                }
            }
            withContext(Dispatchers.IO) {
                installer.openSession(id).use { it.commit(receiver.intentSender) }
            }
            val status = completion.await()
            if (status == "installed") id = -1
            return status
        } finally {
            UpdateStatusReceiver.action = null
            UpdateStatusReceiver.receive = null
            runCatching { callback?.cancel() }
            withContext(NonCancellable + Dispatchers.IO) {
                runCatching { file.delete() }
                if (id >= 0) abandon(id)
            }
        }
    }

    @Suppress("DEPRECATION")
    private fun handleStatus(event: Intent): String? = when (
        event.getIntExtra(PackageInstaller.EXTRA_STATUS, PackageInstaller.STATUS_FAILURE)
    ) {
        PackageInstaller.STATUS_PENDING_USER_ACTION -> {
            if (!active() || !host.hasWindowFocus()) "cancelled"
            else try {
                val prompt = event.getParcelableExtra<Intent>(Intent.EXTRA_INTENT)
                if (prompt == null) "failed" else {
                    confirming = true
                    host.startActivity(prompt)
                    null
                }
            } catch (_: Exception) { "failed" }
        }
        PackageInstaller.STATUS_SUCCESS -> "installed"
        PackageInstaller.STATUS_FAILURE_ABORTED -> "cancelled"
        PackageInstaller.STATUS_FAILURE_STORAGE -> "storage"
        PackageInstaller.STATUS_FAILURE_INVALID,
        PackageInstaller.STATUS_FAILURE_CONFLICT,
        PackageInstaller.STATUS_FAILURE_INCOMPATIBLE -> "invalid"
        PackageInstaller.STATUS_FAILURE_BLOCKED -> if (allowed()) "failed" else "permission"
        else -> "failed"
    }
}
