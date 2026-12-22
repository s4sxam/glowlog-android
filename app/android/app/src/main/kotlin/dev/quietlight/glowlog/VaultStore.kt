package dev.quietlight.glowlog

import android.content.Context
import android.os.Build
import android.os.SystemClock
import android.provider.Settings
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyInfo
import android.security.keystore.KeyProperties
import android.util.AtomicFile
import android.util.Base64
import dev.quietlight.glowlog.VaultCrypto.aes
import dev.quietlight.glowlog.VaultCrypto.bytes
import dev.quietlight.glowlog.VaultCrypto.decrypt
import dev.quietlight.glowlog.VaultCrypto.derive
import dev.quietlight.glowlog.VaultCrypto.encrypt
import dev.quietlight.glowlog.VaultCrypto.putId
import org.json.JSONObject
import java.io.File
import java.nio.ByteBuffer
import java.security.KeyStore
import java.util.UUID
import javax.crypto.AEADBadTagException
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.SecretKeyFactory

internal class InvalidProof : Exception()
internal class VaultWait(val seconds: Long) : Exception()
internal class DeviceUnavailable : Exception()
internal data class VaultStatus(val passphrase: Boolean, val bio: Boolean, val seconds: Long, val idle: Int)
internal class VaultProof(val key: ByteArray, val vault: UUID, val auth: Long, val epoch: Long) : AutoCloseable {
    private val born = SystemClock.elapsedRealtime()
    private var closed = false
    fun valid() = !closed && SystemClock.elapsedRealtime() - born in 0..60_000L
    override fun close() { closed = true; key.fill(0) }
}
internal class VaultBiometric(val cipher: Cipher, val record: JSONObject, val proof: VaultProof?) : AutoCloseable {
    override fun close() { proof?.close() }
}

/** Accessed only on the single Vault lane. The CE head is the commit point for both
 * slot rotation and catalog replacement. No missing-key retry ever creates a key. */
internal class VaultStore(private val context: Context) {
    companion object {
        private const val PREFIX = "dev.quietlight.glowlog.vault."
        private const val CONTROL = PREFIX + "head.1"
        private val DOMAIN = "GLCT-1".toByteArray()
        private fun root(context: Context) = File(context.noBackupFilesDir, "private-vault")
        fun configured(context: Context) = File(root(context), "authority").isFile ||
            File(root(context), "authority.bak").isFile
    }

    private val dir = root(context)
    private val file get() = AtomicFile(File(dir, "authority"))
    private val keystore by lazy { KeyStore.getInstance("AndroidKeyStore").apply { load(null) } }
    private val processNonce = VaultLane.processNonce
    private val boot get() = Settings.Global.getString(context.contentResolver, Settings.Global.BOOT_COUNT)
        ?.toLongOrNull()?.takeIf { it >= 0 }?.toString() ?: processNonce

    private fun JSONObject.uuid(name: String): UUID = UUID.fromString(getString(name))
    private fun JSONObject.raw(name: String) = Base64.decode(getString(name), Base64.NO_WRAP)
    private fun JSONObject.setRaw(name: String, data: ByteArray) = put(name, Base64.encodeToString(data, Base64.NO_WRAP))
    private fun JSONObject.alias() = PREFIX + uuid("id")
    private fun JSONObject.header(): ByteArray {
        val kind = getInt("kind")
        val tag = if (kind == 0) "GLGE" else "GLSE"
        val profile = when (kind) { 0 -> byteArrayOf(1, 0); 1, 2 -> byteArrayOf(kind.toByte(), 1)
            3 -> byteArrayOf(3, 2); 4 -> byteArrayOf(4, 3); else -> error("Unknown format") }
        val salt = raw("salt")
        require(salt.size == 16 && getLong("revision") > 0)
        return ByteBuffer.allocate(64).put(tag.toByteArray()).put(1).put(profile).put(0)
            .putId(uuid("vault")).putId(uuid("id")).putLong(getLong("revision")).put(salt).array()
    }

    @Suppress("DEPRECATION")
    private fun requireHardware(key: SecretKey): SecretKey {
        val info = SecretKeyFactory.getInstance("AES", "AndroidKeyStore")
            .getKeySpec(key, KeyInfo::class.java) as KeyInfo
        if (info.keySize != 256 || !info.isInsideSecureHardware) throw DeviceUnavailable()
        return key
    }

    private fun guard(alias: String): SecretKey =
        requireHardware(keystore.getKey(alias, null) as? SecretKey ?: throw DeviceUnavailable())

    private fun create(alias: String, biometric: Boolean = false): SecretKey {
        check(!keystore.containsAlias(alias))
        val spec = KeyGenParameterSpec.Builder(alias, KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT)
            .setKeySize(256).setBlockModes(KeyProperties.BLOCK_MODE_GCM)
            .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
            .setRandomizedEncryptionRequired(true)
        if (biometric) {
            check(Build.VERSION.SDK_INT >= 30)
            spec.setUserAuthenticationRequired(true).setInvalidatedByBiometricEnrollment(true)
                .setUserAuthenticationParameters(0, KeyProperties.AUTH_BIOMETRIC_STRONG)
        }
        val gen = KeyGenerator.getInstance("AES", "AndroidKeyStore")
        gen.init(spec.build())
        return requireHardware(gen.generateKey())
    }

    private fun read(): JSONObject {
        val sealed = file.openRead().use {
            require(it.channel.size() in 28..65_536L)
            it.readBytes()
        }
        val body = decrypt(guard(CONTROL), sealed, DOMAIN)
        return try {
            JSONObject(body.toString(Charsets.UTF_8)).also { h ->
                require(h.getInt("version") == 1 && h.getInt("fail") in 0..10 &&
                    h.getInt("idle") in setOf(0, 30, 60) && h.getLong("serial") > 0)
                for ((name, types) in listOf("primary" to 1..2, "recovery" to 3..3, "data" to 0..0, "bio" to 4..4)) {
                    if (name == "bio" && !h.has(name)) continue
                    val rec = h.getJSONObject(name)
                    require(rec.uuid("vault") == h.uuid("vault") && rec.getInt("kind") in types)
                    require(rec.raw("wrapped").size == if (name == "bio") 60 else 88)
                    rec.header()
                }
            }
        } finally { body.fill(0) }
    }

    private fun write(h: JSONObject) {
        val seq = Math.addExact(h.getLong("serial"), 1L)
        h.put("serial", seq)
        val plain = h.toString().toByteArray()
        val sealed = try { encrypt(guard(CONTROL), plain, DOMAIN) } finally { plain.fill(0) }
        val f = file
        val stream = f.startWrite()
        try {
            stream.write(sealed)
            stream.fd.sync()
            f.finishWrite(stream)
        } catch (e: Exception) {
            f.failWrite(stream)
            throw e
        }
        check(read().getLong("serial") == seq)
    }

    // Only reclaim after a verified authority read. This also finishes an
    // interrupted generation swap on restart or removes an abandoned setup.
    private fun reclaim(h: JSONObject?) {
        val keep = mutableSetOf<String>()
        var current: UUID? = null
        if (h != null) {
            keep += CONTROL
            for (key in listOf("primary", "recovery", "data", "bio"))
                h.optJSONObject(key)?.let { keep += it.alias() }
            current = h.getJSONObject("data").uuid("id")
        }
        // A missing head must not trigger removal of media or its keys.
        val cleanup = VaultRetirement.plan(dir, current)
        for (alias in keystore.aliases().toList()) {
            if (alias.startsWith(PREFIX) && alias !in keep) {
                keystore.deleteEntry(alias)
                check(!keystore.containsAlias(alias))
            }
        }
        cleanup()
    }

    private fun newRecord(h: JSONObject, type: Int, revision: Long) = JSONObject()
        .put("vault", h.getString("vault")).put("kind", type)
        .put("id", UUID.randomUUID().toString()).put("revision", revision)
        .setRaw("salt", if (type == 4) ByteArray(16) else bytes(16))

    private fun deriveFor(r: JSONObject, input: ByteArray, purpose: Int): SecretKey {
        val source = if (purpose == 1) VaultCrypto.argon(input, r.raw("salt")) else input
        val key = try {
            derive(source, if (purpose == 1) null else r.raw("salt"), purpose,
                r.uuid("vault"), r.uuid("id"), r.getLong("revision"))
        } finally { if (source !== input) source.fill(0) }
        return try { aes(key) } finally { key.fill(0) }
    }

    private fun seal(r: JSONObject, input: ByteArray, purpose: Int, root: ByteArray): JSONObject {
        val header = r.header()
        val inner = encrypt(deriveFor(r, input, purpose), root, header + if (purpose == 3) 0x11.toByte() else 1.toByte())
        val outer = encrypt(create(r.alias()), inner, header + if (purpose == 3) 0x12.toByte() else 2.toByte())
        return r.setRaw("wrapped", outer)
    }

    private fun unwrap(r: JSONObject, input: ByteArray, purpose: Int): ByteArray {
        val header = r.header()
        val inner = decrypt(guard(r.alias()), r.raw("wrapped"), header + if (purpose == 3) 0x12.toByte() else 2.toByte())
        return try {
            decrypt(deriveFor(r, input, purpose), inner, header + if (purpose == 3) 0x11.toByte() else 1.toByte())
                .also { require(it.size == 32) }
        } catch (bad: AEADBadTagException) {
            if (purpose == 3) throw bad
            throw InvalidProof()
        }
    }

    private fun generation(h: JSONObject, key: ByteArray, epoch: Long) {
        val secret = bytes(32)
        try {
            val r = seal(newRecord(h, 0, epoch), key, 3, secret)
            for (role in 1..2) r.setRaw("role$role", VaultCrypto.createKeyset(
                deriveFor(r, secret, 4 + role), r.header() + role.toByte()))
            h.put("data", r)
            catalog(h, key, true, null).close()
            catalog(h, key, false, null).close()
        } finally { secret.fill(0) }
    }

    private fun catalog(h: JSONObject, key: ByteArray, create: Boolean, week: java.time.LocalDate?): VaultCatalog {
        val r = h.getJSONObject("data")
        val epoch = r.getLong("revision")
        val id = r.uuid("id")
        val vault = h.uuid("vault")
        val secret = unwrap(r, key, 3)
        try {
            val streams = (1..2).map { role -> VaultCrypto.openKeyset(
                deriveFor(r, secret, 4 + role), r.header() + role.toByte(), r.raw("role$role")) }
            val pass = derive(secret, r.raw("salt"), 4, vault, id, epoch)
            return try {
                VaultCatalog(File(dir, id.toString()), vault, epoch, streams, pass, create, week)
            } finally { pass.fill(0) }
        } finally { secret.fill(0) }
    }

    private fun penalty(h: JSONObject): Long {
        val now = SystemClock.elapsedRealtime()
        val until = h.getLong("until")
        val pending = h.getBoolean("pending")
        val bootId = boot
        val sameBoot = bootId == h.optString("boot")
        val deadline = VaultCrypto.deadlineMs(h.getInt("fail"), until, pending, sameBoot, now)
        if (pending || deadline != until || (deadline > 0 && !sameBoot)) {
            h.put("boot", bootId).put("until", deadline).put("pending", false)
            write(h)
        }
        if (deadline == 0L) return 0
        return (deadline - now + 999) / 1000
    }

    fun status(): VaultStatus? {
        if (!configured(context)) {
            // Never reinitialize over an orphaned encrypted photo collection.
            if (dir.exists()) check(requireNotNull(dir.listFiles()).none { generation ->
                val media = File(generation, "objects")
                media.exists() && requireNotNull(media.listFiles()).isNotEmpty()
            })
            return null
        }
        val h = read()
        reclaim(h)
        return VaultStatus(h.getJSONObject("primary").getInt("kind") == 2, h.has("bio"), penalty(h), h.getInt("idle"))
    }

    private fun proof(h: JSONObject, root: ByteArray) =
        VaultProof(root, h.uuid("vault"), h.getLong("auth"), h.getJSONObject("data").getLong("revision"))

    private fun verified(p: VaultProof): JSONObject {
        val h = read()
        check(p.valid() && h.uuid("vault") == p.vault && h.getLong("auth") == p.auth &&
            h.getJSONObject("data").getLong("revision") == p.epoch)
        return h
    }

    fun prove(input: ByteArray, recovery: Boolean, checkLive: () -> Unit): VaultProof {
        val h = read()
        val wait = penalty(h)
        if (wait > 0) throw VaultWait(wait)
        val r = h.getJSONObject(if (recovery) "recovery" else "primary")
        checkLive()
        h.put("fail", (h.getInt("fail") + 1).coerceAtMost(10)).put("pending", true)
        write(h)
        val root = try { unwrap(r, input, if (recovery) 2 else 1) }
        catch (e: Exception) { penalty(h); throw e }
        try {
            checkLive()
            h.put("pending", false).put("fail", 0).put("until", 0L)
            write(h)
            return proof(h, root)
        } catch (e: Exception) { root.fill(0); throw e }
    }

    fun open(p: VaultProof, week: java.time.LocalDate?): VaultCatalog =
        catalog(verified(p), p.key, false, week)

    fun credentials(p: VaultProof?, primary: ByteArray?, passphrase: Boolean,
                    recovery: ByteArray?, checkLive: () -> Unit) {
        checkLive()
        val h = if (p == null) {
            check(primary != null && recovery != null && !configured(context))
            check(dir.isDirectory || dir.mkdirs())
            reclaim(null)
            create(CONTROL)
            JSONObject().put("version", 1).put("vault", UUID.randomUUID().toString())
                .put("serial", 0L).put("auth", 0L).put("fail", 0).put("pending", false)
                .put("until", 0L).put("idle", 0)
        } else verified(p)
        val key = p?.key ?: bytes(32)
        try {
            val revision = Math.addExact(h.getLong("auth"), 1L)
            h.put("auth", revision)
            if (primary != null) {
                h.put("primary", seal(newRecord(h, if (passphrase) 2 else 1, revision), primary, 1, key))
                h.remove("bio")
            }
            if (recovery != null) h.put("recovery", seal(newRecord(h, 3, revision), recovery, 2, key))
            if (p == null) generation(h, key, 1L)
            checkLive()
            check(p == null || p.valid())
            write(h)
            reclaim(h)
        } finally { key.fill(0) }
    }

    fun wipePhotos(p: VaultProof, checkLive: () -> Unit) {
        val h = verified(p)
        generation(h, p.key, Math.addExact(p.epoch, 1L))
        checkLive()
        check(p.valid())
        write(h)
        reclaim(h)
    }

    fun preferences(p: VaultProof, idle: Int?, checkLive: () -> Unit) {
        val h = verified(p)
        if (idle == null) h.remove("bio") else {
            require(idle in setOf(0, 30, 60))
            h.put("idle", idle)
        }
        h.put("auth", p.auth + 1)
        checkLive()
        write(h)
        reclaim(h)
    }

    fun prepareBio(p: VaultProof?): VaultBiometric {
        if (p != null) {
            val r = newRecord(verified(p), 4, p.auth + 1)
            return VaultBiometric(VaultCrypto.cipher(create(r.alias(), true)), r, p)
        }
        val h = read()
        val wait = penalty(h)
        if (wait > 0) throw VaultWait(wait)
        val r = h.getJSONObject("bio")
        return VaultBiometric(VaultCrypto.cipher(guard(r.alias()), r.raw("wrapped")), r, null)
    }

    fun finishBio(op: VaultBiometric, checkLive: () -> Unit): VaultProof? {
        val r = op.record
        val c = op.cipher
        c.updateAAD(r.header() + 3.toByte())
        val p = op.proof
        if (p != null) {
            val h = verified(p)
            r.setRaw("wrapped", c.iv + c.doFinal(p.key))
            h.put("bio", r).put("auth", p.auth + 1)
            checkLive()
            write(h)
            reclaim(h)
            return null
        }
        val h = read()
        require(h.getJSONObject("bio").alias() == r.alias() && penalty(h) == 0L)
        val sealed = r.raw("wrapped")
        checkLive()
        return proof(h, c.doFinal(sealed, 12, sealed.size - 12))
    }
}

internal object VaultLane {
    val processNonce = UUID.randomUUID().toString()
    val io = java.util.concurrent.Executors.newSingleThreadExecutor()
}
