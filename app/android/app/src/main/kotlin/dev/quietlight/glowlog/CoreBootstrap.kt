package dev.quietlight.glowlog

import android.content.Context
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import android.util.AtomicFile
import java.io.File
import java.security.KeyStore
import java.security.SecureRandom
import java.util.TimeZone
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec

/** Credential-encrypted storage only. Does not share keys, files or auth with the Vault. */
internal class CoreBootstrap(private val context: Context) : CoreHost {
    private companion object {
        const val ALIAS = "dev.quietlight.glowlog.core.v1"
        const val PROVIDER = "AndroidKeyStore"
        const val TRANSFORM = "AES/GCM/NoPadding"
    }

    override fun zone(): String = TimeZone.getDefault().id

    override suspend fun open(version: Long): CoreLease = withContext(Dispatchers.IO) {
        try {
            require(version == 1L)
            val base = File(context.noBackupFilesDir, "core")
            check(base.isDirectory || base.mkdirs())
            val database = File(base, "journal.db")
            val secret = load(AtomicFile(File(base, "slot")), database)
            CoreLease(version, database.absolutePath, secret, zone())
        } catch (_: Exception) {
            throw IllegalStateException("CORE_UNAVAILABLE")
        }
    }

    private fun load(slot: AtomicFile, db: File): ByteArray {
        val keys = KeyStore.getInstance(PROVIDER).apply { load(null) }
        val current = keys.getKey(ALIAS, null) as? SecretKey
        val cipher = Cipher.getInstance(TRANSFORM)
        val aad = ALIAS.toByteArray(Charsets.UTF_8)
        val stored = try {
            slot.readFully()
        } catch (_: java.io.FileNotFoundException) {
            check(!db.exists() && !slot.baseFile.exists())
            null
        }
        if (stored != null) {
            check(stored.size == 61 && stored[0].toInt() == 1 && current != null)
            cipher.init(Cipher.DECRYPT_MODE, current, GCMParameterSpec(128, stored, 1, 12))
            cipher.updateAAD(aad)
            return cipher.doFinal(stored, 13, 48).also { check(it.size == 32) }
        }
        val wrappingKey = current ?: KeyGenerator.getInstance(
            KeyProperties.KEY_ALGORITHM_AES, PROVIDER
        ).run {
            init(KeyGenParameterSpec.Builder(ALIAS,
                KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT)
                .setKeySize(256)
                .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
                .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
                .setUserAuthenticationRequired(false)
                .build())
            generateKey()
        }
        cipher.init(Cipher.ENCRYPT_MODE, wrappingKey)
        cipher.updateAAD(aad)
        check(cipher.iv.size == 12)
        val secret = ByteArray(32).also(SecureRandom()::nextBytes)
        try {
            val envelope = byteArrayOf(1) + cipher.iv + cipher.doFinal(secret)
            val out = slot.startWrite()
            try {
                out.write(envelope)
                slot.finishWrite(out)
            } catch (e: Exception) {
                slot.failWrite(out)
                throw e
            }
            check(slot.readFully().contentEquals(envelope))
            return secret
        } catch (e: Exception) {
            secret.fill(0)
            throw e
        }
    }
}
