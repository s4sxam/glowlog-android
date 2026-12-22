package dev.quietlight.glowlog

import java.io.File
import java.nio.file.Files
import java.nio.file.LinkOption.NOFOLLOW_LINKS
import java.util.UUID

/** Called only on the serialized Vault lane. Validate ownership before retiring
 * keys. A partially removed generation is safe to visit again on the next open. */
internal object VaultRetirement {
    private val databaseFiles = setOf("catalog", "catalog-journal", "catalog-wal", "catalog-shm")

    private fun isId(name: String) =
        runCatching { UUID.fromString(name).toString() == name }.getOrDefault(false)

    private fun children(dir: File): Array<File> {
        check(Files.isDirectory(dir.toPath(), NOFOLLOW_LINKS))
        return checkNotNull(dir.listFiles())
    }

    fun plan(root: File, active: UUID?): () -> Unit {
        val generations = children(root)
        if (active != null) {
            val current = File(root, active.toString())
            check(Files.isDirectory(current.toPath(), NOFOLLOW_LINKS))
            check(Files.isRegularFile(File(current, "catalog").toPath(), NOFOLLOW_LINKS))
            check(Files.isDirectory(File(current, "objects").toPath(), NOFOLLOW_LINKS))
        }
        val retired = mutableListOf<File>()
        for (dir in generations) {
            if (!isId(dir.name) || dir.name == active?.toString()) continue
            for (child in children(dir)) {
                if (child.name == "objects") {
                    for (file in children(child)) {
                        check(active != null && isId(file.name.removeSuffix(".stage")))
                        check(Files.isRegularFile(file.toPath(), NOFOLLOW_LINKS))
                        retired += file
                    }
                } else {
                    check(child.name in databaseFiles && Files.isRegularFile(child.toPath(), NOFOLLOW_LINKS))
                }
                retired += child
            }
            retired += dir
        }
        return { for (file in retired) check(file.delete()) }
    }
}
