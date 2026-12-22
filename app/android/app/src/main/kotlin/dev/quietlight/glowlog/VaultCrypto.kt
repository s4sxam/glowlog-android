package dev.quietlight.glowlog

import com.google.crypto.tink.Aead
import com.google.crypto.tink.KeysetHandle
import com.google.crypto.tink.StreamingAead
import com.google.crypto.tink.TinkProtoKeysetFormat
import com.google.crypto.tink.streamingaead.PredefinedStreamingAeadParameters
import com.google.crypto.tink.streamingaead.StreamingAeadConfig2026
import org.bouncycastle.crypto.digests.SHA256Digest
import org.bouncycastle.crypto.generators.Argon2BytesGenerator
import org.bouncycastle.crypto.generators.HKDFBytesGenerator
import org.bouncycastle.crypto.params.Argon2Parameters
import org.bouncycastle.crypto.params.HKDFParameters
import java.nio.ByteBuffer
import java.security.SecureRandom
import java.text.Normalizer
import java.util.UUID
import javax.crypto.Cipher
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec
import javax.crypto.spec.SecretKeySpec

internal object VaultCrypto {
    val random = SecureRandom()
    fun bytes(size: Int) = ByteArray(size).also(random::nextBytes)

    fun pin(input: String) = input.matches(Regex("[0-9]{6,12}")) &&
        input.toSet().size > 1 && !("012345678901234567890".contains(input) ||
        "987654321098765432109".contains(input)) &&
        input !in setOf("121212", "112233", "123123", "654321", "123321", "101010",
            "000001", "696969", "159753", "147258", "258025", "111222")

    fun phrase(text: String): ByteArray? {
        val n = Normalizer.normalize(text, Normalizer.Form.NFC)
        if (n.codePointCount(0, n.length) !in 10..128 || !Charsets.UTF_8.newEncoder().canEncode(n)) return null
        return n.toByteArray()
    }

    fun encodeCode(bytes: ByteArray): String {
        require(bytes.size == 16)
        return bytes.joinToString("") { "%02X".format(java.util.Locale.ROOT, it) }.chunked(4).joinToString(" ")
    }

    fun decodeCode(input: String): ByteArray? {
        val n = input.replace(" ", "").replace("-", "")
        if (!n.matches(Regex("[A-Fa-f0-9]{32}"))) return null
        return ByteArray(16) { n.substring(2 * it, 2 * it + 2).toInt(16).toByte() }
    }

    fun delayMs(attempt: Int): Long = when {
        attempt < 5 -> 0L
        attempt == 5 -> 30_000L
        attempt == 6 -> 60_000L
        attempt == 7 -> 300_000L
        attempt == 8 -> 900_000L
        attempt == 9 -> 1_800_000L
        else -> 3_600_000L
    }

    /** Elapsed time resets on boot. Never consult the mutable wall clock. */
    fun deadlineMs(failures: Int, until: Long, pending: Boolean, sameBoot: Boolean, now: Long): Long {
        require(failures in 0..10 && until >= 0L && now >= 0L)
        val end = if (pending || (!sameBoot && until > 0L)) {
            Math.addExact(now, delayMs(failures))
        } else until
        return if (end > now) end else 0L
    }

    fun argon(password: ByteArray, salt: ByteArray): ByteArray {
        require(salt.size == 16 && password.size in 1..512)
        val params = Argon2Parameters.Builder(Argon2Parameters.ARGON2_id)
            .withVersion(Argon2Parameters.ARGON2_VERSION_13)
            .withMemoryAsKB(65536).withIterations(3).withParallelism(4).withSalt(salt).build()
        val generator = Argon2BytesGenerator()
        generator.init(params)
        return ByteArray(32).also { generator.generateBytes(password, it) }
    }

    fun ByteBuffer.putId(id: UUID): ByteBuffer = putLong(id.mostSignificantBits).putLong(id.leastSignificantBits)
    fun derive(secret: ByteArray, salt: ByteArray?, purpose: Int, vault: UUID, id: UUID, revision: Long): ByteArray {
        require(purpose in 1..6 && revision > 0)
        val info = ByteBuffer.allocate(47).put("GLKDF".toByteArray()).put(1).put(purpose.toByte())
            .putId(vault).putId(id).putLong(revision).array()
        val generator = HKDFBytesGenerator(SHA256Digest())
        generator.init(HKDFParameters(secret, salt, info))
        return ByteArray(32).also { generator.generateBytes(it, 0, it.size) }
    }

    fun aes(key: ByteArray): SecretKey = SecretKeySpec(key, "AES")
    fun cipher(key: SecretKey, encrypted: ByteArray? = null): Cipher {
        val cipher = Cipher.getInstance("AES/GCM/NoPadding")
        if (encrypted == null) {
            cipher.init(Cipher.ENCRYPT_MODE, key)
            require(cipher.iv.size == 12)
        } else {
            require(encrypted.size >= 28)
            cipher.init(Cipher.DECRYPT_MODE, key, GCMParameterSpec(128, encrypted, 0, 12))
        }
        return cipher
    }

    fun encrypt(key: SecretKey, body: ByteArray, aad: ByteArray): ByteArray {
        val cipher = cipher(key)
        cipher.updateAAD(aad)
        return cipher.iv + cipher.doFinal(body)
    }

    fun decrypt(key: SecretKey, body: ByteArray, aad: ByteArray): ByteArray {
        val cipher = cipher(key, body)
        cipher.updateAAD(aad)
        return cipher.doFinal(body, 12, body.size - 12)
    }

    private fun wrapper(key: SecretKey) = object : Aead {
        override fun encrypt(plaintext: ByteArray, associatedData: ByteArray) =
            encrypt(key, plaintext, associatedData)
        override fun decrypt(ciphertext: ByteArray, associatedData: ByteArray) =
            decrypt(key, ciphertext, associatedData)
    }

    fun createKeyset(key: SecretKey, aad: ByteArray): ByteArray {
        val config = StreamingAeadConfig2026.get()
        val handle = KeysetHandle.generateNew(PredefinedStreamingAeadParameters.AES256_GCM_HKDF_1MB, config)
        return TinkProtoKeysetFormat.serializeEncryptedKeyset(handle, wrapper(key), aad, config)
    }

    fun openKeyset(key: SecretKey, aad: ByteArray, sealed: ByteArray): StreamingAead {
        val config = StreamingAeadConfig2026.get()
        require(sealed.size in 1..4096)
        return TinkProtoKeysetFormat.parseEncryptedKeyset(sealed, wrapper(key), aad, config)
            .getPrimitive(config, StreamingAead::class.java)
    }

    fun mediaHeader(role: Int, epoch: Long, vault: UUID, id: UUID, length: Int): ByteArray {
        require(role in 1..2 && epoch > 0 && length in 1..(32 shl 20))
        return ByteBuffer.allocate(56).put("GLVF".toByteArray())
            .put(byteArrayOf(1, 1, role.toByte(), 0)).putLong(epoch).putId(vault).putId(id)
            .putLong(length.toLong()).array()
    }
}
