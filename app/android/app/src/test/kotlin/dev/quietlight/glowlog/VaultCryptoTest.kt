package dev.quietlight.glowlog

import java.io.ByteArrayOutputStream
import java.io.IOException
import java.security.GeneralSecurityException
import java.util.UUID
import javax.crypto.AEADBadTagException
import org.junit.Assert.*
import org.junit.Test

/** Synthetic bounded fixtures. Run against the same library entry points used by the app. */
class VaultCryptoTest {
    private val vault = UUID.fromString("11111111-1111-1111-1111-111111111111")
    private val media = UUID.fromString("22222222-2222-2222-2222-222222222222")
    private fun hex(s: String) = s.chunked(2).map { it.toInt(16).toByte() }.toByteArray()

    @Test fun credentialInputRules() {
        assertTrue(VaultCrypto.pin("037483"))
        for (value in listOf("12345", "000000", "123456", "0123456789", "121212", "654321", "77a777", " 032506"))
            assertFalse(VaultCrypto.pin(value))
        assertNull(VaultCrypto.phrase("too short"))
        assertNull(VaultCrypto.phrase("x".repeat(129)))
        assertNull(VaultCrypto.phrase("x".repeat(12) + '\uD821'))
        assertArrayEquals(VaultCrypto.phrase("e\u0301xample phrase"), VaultCrypto.phrase("éxample phrase"))
        assertFalse(VaultCrypto.phrase("example phrase ")!!.contentEquals(VaultCrypto.phrase("example phrase")!!))
    }

    @Test fun recoveryCodeFormat() {
        val fixture = hex("000102030405060708090a0b0c0deeff")
        val printed = VaultCrypto.encodeCode(fixture)
        assertEquals("0001 0203 0405 0607 0809 0A0B 0C0D EEFF", printed)
        assertArrayEquals(fixture, VaultCrypto.decodeCode(printed.lowercase().replace(' ', '-')))
        assertNull(VaultCrypto.decodeCode(printed.drop(1)))
        assertNull(VaultCrypto.decodeCode(printed.replace(' ', '\u200b')))
    }

    @Test fun fiveWrongAttemptsAndCap() {
        assertEquals(
            listOf(0L,0L,0L,0L,30_000L,60_000L,300_000L,900_000L,1_800_000L,3_600_000L,3_600_000L),
            (1..11).map { VaultCrypto.delayMs(it) }
        )
    }

    @Test fun interruptedAttemptAndReboot() {
        assertEquals(31_000L, VaultCrypto.deadlineMs(5, 0L, true, true, 1_000L))
        assertEquals(31_000L, VaultCrypto.deadlineMs(5, 31_000L, false, true, 20_000L))
        assertEquals(30_300L, VaultCrypto.deadlineMs(5, 31_000L, false, false, 300L))
        assertEquals(0L, VaultCrypto.deadlineMs(5, 31_000L, false, true, 31_000L))
        assertEquals(0L, VaultCrypto.deadlineMs(5, 0L, false, false, 300L))
    }

    @Test fun documentedArgonProfile() {
        assertArrayEquals(hex("4c19c45eb7d953a30542a16119ad86013274c2ff102005248bfe2bead05769b2"),
            VaultCrypto.argon("fixture-vault-argon2".toByteArray(), ByteArray(16) { 0x12 }))
    }

    @Test fun documentedGenerationKeyBinding() {
        fun derive(role: Int) = VaultCrypto.derive(ByteArray(32) { 0x42 }, ByteArray(16) { 0x23 },
            role, vault, media, 1L)
        assertArrayEquals(hex("cd1d4b219058915ab2e7ade7152db5a63ed5bd612d4d48be665db68b95746f0b"), derive(3))
        assertFalse(derive(3).contentEquals(derive(4)))
    }

    @Test fun slotRoundtripAndModifiedEnvelope() {
        val key = VaultCrypto.aes(VaultCrypto.bytes(32))
        val root = VaultCrypto.bytes(32)
        val aad = VaultCrypto.bytes(64)
        val envelope = VaultCrypto.encrypt(key, root, aad)
        assertArrayEquals(root, VaultCrypto.decrypt(key, envelope, aad))
        assertThrows(AEADBadTagException::class.java) {
            VaultCrypto.decrypt(key, envelope, aad + 1.toByte())
        }
        envelope[27] = (envelope[27].toInt() xor 1).toByte()
        assertThrows(AEADBadTagException::class.java) { VaultCrypto.decrypt(key, envelope, aad) }
    }

    @Test fun mediaRoundtripAndStaleOrCorruptObject() {
        val key = VaultCrypto.aes(VaultCrypto.bytes(32))
        val aad = VaultCrypto.bytes(65)
        val envelope = VaultCrypto.createKeyset(key, aad)
        assertThrows(GeneralSecurityException::class.java) {
            VaultCrypto.openKeyset(key, aad + 0.toByte(), envelope)
        }
        val stream = VaultCrypto.openKeyset(key, aad, envelope)
        val fixture = ByteArray(1_048_580) { 0x45 }
        val header = VaultCrypto.mediaHeader(1, 4, vault, media, fixture.size)
        val bytes = ByteArrayOutputStream()
        stream.newEncryptingStream(bytes, header).use { it.write(fixture) }
        val body = bytes.toByteArray()
        fun read(h: ByteArray, data: ByteArray) =
            stream.newDecryptingStream(data.inputStream(), h).use { it.readBytes() }
        assertArrayEquals(fixture, read(header, body))
        val thumbnail = VaultCrypto.mediaHeader(2, 4, vault, media, fixture.size)
        val otherEpoch = VaultCrypto.mediaHeader(1, 5, vault, media, fixture.size)
        assertThrows(IOException::class.java) { read(thumbnail, body) }
        assertThrows(IOException::class.java) { read(otherEpoch, body) }
        assertThrows(IOException::class.java) { read(header, body.copyOf(body.size - 1)) }
        body[body.lastIndex] = (body.last().toInt() xor 1).toByte()
        assertThrows(IOException::class.java) { read(header, body) }
    }
}
