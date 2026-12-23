package dev.quietlight.glowlog

import java.io.InputStream
import java.io.OutputStream
import java.net.URI
import java.security.MessageDigest

internal data class UpdateIdentity(
    val packageName: String,
    val version: String?,
    val code: Long,
    val signers: Set<String>
)

/** The channel is an input boundary. Never fetch an arbitrary URL supplied by a caller. */
internal class UpdateRelease private constructor(
    val url: String,
    val version: String,
    val size: Long,
    private val digest: String
) {
    companion object {
        private const val PREFIX = "https://github.com/s4sxam/glowlog-android/releases/download/v"
        private const val MAX_SIZE = 200L * 1024 * 1024
        private val VERSION = Regex("""(?:0|[1-9]\d{0,8})(?:\.(?:0|[1-9]\d{0,8})){2}""")
        private val APK = Regex("""[A-Za-z0-9][A-Za-z0-9_+.\-]{0,190}\.apk""")
        private val DIGEST = Regex("[0-9a-f]{64}")

        fun parse(arguments: Any?): UpdateRelease? {
            val input = arguments as? Map<*, *> ?: return null
            val version = input["version"] as? String ?: return null
            val url = input["url"] as? String ?: return null
            val size = (input["size"] as? Number)?.toLong() ?: return null
            val hash = (input["sha256"] as? String)?.lowercase()?.removePrefix("sha256:") ?: return null
            val prefix = "$PREFIX$version/"
            if (!VERSION.matches(version) || size !in 1..MAX_SIZE || !DIGEST.matches(hash) ||
                !url.startsWith(prefix) || !APK.matches(url.removePrefix(prefix))) return null
            return UpdateRelease(url, version, size, hash)
        }

        // GitHub redirects public release downloads to a signed, short-lived URL.
        // Restrict its origin and path to this repository's release storage.
        fun allowsRedirect(location: String): Boolean {
            val uri = runCatching { URI(location) }.getOrNull() ?: return false
            return uri.scheme == "https" && uri.port == -1 && uri.rawUserInfo == null &&
                uri.rawFragment == null && uri.host in setOf(
                    "release-assets.githubusercontent.com", "objects.githubusercontent.com"
                ) && uri.rawPath.matches(
                    Regex("/github-production-release-asset/1507182153/[a-zA-Z0-9_-]+")
                )
        }
    }

    fun accepts(current: UpdateIdentity, candidate: UpdateIdentity): Boolean =
        candidate.packageName == current.packageName && candidate.version == version &&
            candidate.code > current.code && current.signers.isNotEmpty() &&
            candidate.signers == current.signers

    fun copyVerified(input: InputStream, output: OutputStream, checkActive: () -> Unit): Boolean {
        val sha = MessageDigest.getInstance("SHA-256")
        val buffer = ByteArray(64 * 1024)
        var received = 0L
        while (true) {
            checkActive()
            val count = input.read(buffer)
            if (count == -1) break
            received += count
            if (received > size) return false
            sha.update(buffer, 0, count)
            output.write(buffer, 0, count)
        }
        return received == size && sha.digest().joinToString("") { "%02x".format(it) } == digest
    }
}
