package dev.quietlight.glowlog

import java.io.File
import java.util.UUID
import org.junit.Assert.*
import org.junit.Rule
import org.junit.Test
import org.junit.rules.TemporaryFolder

class VaultRetirementTest {
    @get:Rule val temp = TemporaryFolder()

    private fun generation(root: File): File {
        val dir = File(root, UUID.randomUUID().toString())
        check(File(dir, "objects").mkdirs())
        File(dir, "catalog").writeText("synthetic")
        return dir
    }

    @Test fun retiredObjectsAndSidecarsRemovedWithoutTouchingActiveOrJournal() {
        val root = temp.newFolder("vault")
        val journal = temp.newFile("journal")
        val authority = File(root, "authority").apply { writeText("fixture") }
        val current = generation(root)
        val active = UUID.fromString(current.name)
        val retained = File(current, "objects/${UUID.randomUUID()}").apply { writeText("current") }
        val old = generation(root)
        for (suffix in listOf("", "", ".stage"))
            File(old, "objects/${UUID.randomUUID()}$suffix").writeText("retired")
        File(old, "catalog-wal").writeText("sidecar")
        val interrupted = generation(root)
        assertTrue(File(interrupted, "catalog").delete())

        val cleanup = VaultRetirement.plan(root, active)
        assertTrue(old.exists())
        cleanup()
        VaultRetirement.plan(root, active)()

        assertFalse(old.exists())
        assertFalse(interrupted.exists())
        assertEquals("current", retained.readText())
        assertEquals("fixture", authority.readText())
        assertTrue(journal.exists())
    }

    @Test fun absentHeadOrIncompleteWinnerCannotRetirePhotos() {
        val root = temp.newFolder("vault")
        val old = generation(root)
        val media = File(old, "objects/${UUID.randomUUID()}").apply { writeText("protected") }
        val candidate = generation(root)
        assertTrue(File(candidate, "catalog").delete())
        for (id in listOf(null, UUID.randomUUID(), UUID.fromString(candidate.name))) {
            assertThrows(IllegalStateException::class.java) { VaultRetirement.plan(root, id)() }
            assertEquals("protected", media.readText())
        }
    }

    @Test fun rejectUnrecognizedNestedDirectoryBeforeRemovingAnyFiles() {
        val root = temp.newFolder("vault")
        val current = generation(root)
        val old = generation(root)
        val unexpected = File(old, "objects/${UUID.randomUUID()}")
        assertTrue(unexpected.mkdir())
        assertThrows(IllegalStateException::class.java) {
            VaultRetirement.plan(root, UUID.fromString(current.name))()
        }
        assertTrue(File(old, "catalog").isFile)
        assertTrue(unexpected.isDirectory)
    }
}
