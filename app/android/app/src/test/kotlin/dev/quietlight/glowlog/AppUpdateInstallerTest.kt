package dev.quietlight.glowlog

import java.io.ByteArrayOutputStream
import java.util.concurrent.CancellationException
import org.junit.Assert.*
import org.junit.Test

class AppUpdateInstallerTest {
    private val url = "https://github.com/s4sxam/glowlog-android/releases/download/v1.0.2/GlowLog-1.0.2-Android-Test.apk"
    private val fields = mapOf(
        "url" to url, "version" to "1.0.2", "size" to 3,
        "sha256" to "sha256:ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad"
    )
    private val release = checkNotNull(UpdateRelease.parse(fields))

    @Test fun onlyTaggedApksFromThisRepository() {
        assertNotNull(UpdateRelease.parse(fields + ("size" to 209715200L)))
        for (unsafe in listOf(
            url.replace("https:", "http:"),
            url.replace("github.com", "github.com@invalid.example"),
            url.replace("s4sxam", "other"),
            url.replace("v1.0.2", "v1.0.1"),
            url.replace("/GlowLog-", "/../GlowLog-"),
            url.replace("GlowLog-", "%2fGlowLog-"),
            "$url?next=other", "$url.zip"
        )) assertNull(UpdateRelease.parse(fields + ("url" to unsafe)))
        assertNull(UpdateRelease.parse(fields + ("size" to 0)))
        assertNull(UpdateRelease.parse(fields + ("size" to 209715201L)))
        assertNull(UpdateRelease.parse(fields + ("sha256" to "unknown")))
        assertNull(UpdateRelease.parse(fields - "sha256"))
    }

    @Test fun signedRedirectMustStayOnTheReleaseCdn() {
        val redirect = "https://release-assets.githubusercontent.com/github-production-release-asset/1507182153/abc-123?token=test"
        assertTrue(UpdateRelease.allowsRedirect(redirect))
        assertFalse(UpdateRelease.allowsRedirect(redirect.replace("https:", "http:")))
        assertFalse(UpdateRelease.allowsRedirect(redirect.replace(".com/", ".com.example/")))
        assertFalse(UpdateRelease.allowsRedirect(redirect.replace(".com/", ".com:8443/")))
        assertFalse(UpdateRelease.allowsRedirect(redirect.replace("1507182153", "123")))
        assertFalse(UpdateRelease.allowsRedirect(redirect.replace("abc-123", "../123")))
        assertFalse(UpdateRelease.allowsRedirect("https://invalid url"))
    }

    @Test fun onlyNewerMatchingPackageAndExactCurrentSigners() {
        val now = UpdateIdentity("dev.quietlight.glowlog", "1.0.1", 2, setOf("a", "b"))
        val next = now.copy(version = "1.0.2", code = 3, signers = setOf("b", "a"))
        assertTrue(release.accepts(now, next))
        assertFalse(release.accepts(now, next.copy(packageName = "another.app")))
        assertFalse(release.accepts(now, next.copy(version = "1.0.3")))
        assertFalse(release.accepts(now, next.copy(code = 2)))
        assertFalse(release.accepts(now, next.copy(code = 1)))
        assertFalse(release.accepts(now, next.copy(signers = setOf("a"))))
        assertFalse(release.accepts(now, next.copy(signers = setOf("a", "c"))))
        assertFalse(release.accepts(now.copy(signers = emptySet()), next.copy(signers = emptySet())))
    }

    @Test fun digestAndByteCountAreBothRequired() {
        fun valid(text: String): Boolean {
            val out = ByteArrayOutputStream()
            val result = release.copyVerified(text.byteInputStream(), out) {}
            assertTrue(out.size() <= 3)
            return result
        }
        assertTrue(valid("abc"))
        assertFalse(valid("ab"))
        assertFalse(valid("adc"))
        assertFalse(valid("abcd"))
    }

    @Test fun cancelledTransferDoesNotWriteTheNextChunk() {
        val out = ByteArrayOutputStream()
        try {
            release.copyVerified("abc".byteInputStream(), out) { throw CancellationException() }
            fail("A cancellation must terminate the copy")
        } catch (_: CancellationException) {
            assertEquals(0, out.size())
        }
    }
}
