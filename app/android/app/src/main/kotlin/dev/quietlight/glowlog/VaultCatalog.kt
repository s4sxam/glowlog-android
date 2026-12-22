package dev.quietlight.glowlog

import android.database.Cursor
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.system.Os
import android.system.OsConstants
import com.google.crypto.tink.StreamingAead
import net.zetetic.database.DatabaseErrorHandler
import net.zetetic.database.sqlcipher.SQLiteDatabase
import java.io.ByteArrayOutputStream
import java.io.DataInputStream
import java.io.File
import java.io.FileOutputStream
import java.io.FilterOutputStream
import java.time.LocalDate
import java.util.UUID
import kotlin.math.roundToInt

internal data class VaultPhoto(
    val id: UUID, val revision: Long, val date: LocalDate, val angle: String,
    val imported: Boolean, val note: String, val full: UUID, val thumb: UUID
)

internal class VaultCatalog(
    private val root: File, private val vault: UUID, val epoch: Long,
    private val streams: List<StreamingAead>, pass: ByteArray,
    create: Boolean, private val week: LocalDate?
) : AutoCloseable {
    private val db: SQLiteDatabase
    // SQLCipher's Android connection pool holds the supplied binary password.
    private val material = pass.copyOf()
    private val media = File(root, "objects")
    private val fields = "id,rev,day,angle,imported,note,original,thumb"
    private val table = "photo"
    private val scope = if (week != null) "day >= '$week' AND day < '${week.plusDays(7)}'" else "1"

    init {
        System.loadLibrary("sqlcipher")
        val path = File(root, "catalog")
        if (create) check(!root.exists() && media.mkdirs()) else check(path.isFile && media.isDirectory)
        val flags = if (create) SQLiteDatabase.CREATE_IF_NECESSARY else SQLiteDatabase.OPEN_READWRITE
        // The vendor's default corruption callback can delete files. Always preserve evidence.
        db = SQLiteDatabase.openDatabase(path.absolutePath, material, null, flags,
            DatabaseErrorHandler { _, error -> throw error }, null)
        try {
            require(scalar("PRAGMA cipher_version").startsWith("4."))
            db.execSQL("PRAGMA foreign_keys=ON")
            db.execSQL("PRAGMA temp_store=MEMORY")
            db.execSQL("PRAGMA synchronous=FULL")
            if (create) transaction({}) {
                db.execSQL("PRAGMA application_id=1196185174")
                db.execSQL("PRAGMA user_version=1")
                db.execSQL("CREATE TABLE vault_meta(epoch INTEGER PRIMARY KEY, vault TEXT NOT NULL)")
                db.execSQL("INSERT INTO vault_meta VALUES(?,?)", arrayOf<Any>(epoch, vault.toString()))
                db.execSQL("CREATE TABLE photo(id TEXT PRIMARY KEY NOT NULL, rev INTEGER NOT NULL," +
                    "day TEXT NOT NULL, angle TEXT NOT NULL, imported INTEGER NOT NULL, note TEXT NOT NULL," +
                    "original TEXT UNIQUE NOT NULL, thumb TEXT UNIQUE NOT NULL, created INTEGER NOT NULL," +
                    "quality TEXT NOT NULL CHECK(quality='unchecked'), quality_version INTEGER NOT NULL)")
                db.execSQL("CREATE INDEX by_date ON photo(day DESC, created DESC)")
                db.execSQL("CREATE INDEX by_angle ON photo(angle, day DESC, created DESC)")
            }
            check(scalar("PRAGMA application_id") == "1196185174" && scalar("PRAGMA user_version") == "1")
            check(scalar("SELECT vault FROM vault_meta WHERE epoch=$epoch") == vault.toString())
            check(scalar("PRAGMA quick_check") == "ok")
            query("PRAGMA cipher_integrity_check").use { check(!it.moveToFirst()) }
            if (week == null) reconcile()
        } catch (e: Throwable) {
            close()
            throw e
        }
    }

    override fun close() { try { db.close() } finally { material.fill(0) } }

    private fun query(sql: String, vararg args: String): Cursor = db.rawQuery(sql, args)
    private fun scalar(sql: String): String = query(sql).use { check(it.moveToFirst()); it.getString(0) }
    private fun transaction(live: () -> Unit, operation: () -> Unit) {
        db.beginTransaction()
        try {
            operation()
            live()
            db.setTransactionSuccessful()
        } finally { db.endTransaction() }
    }

    private fun reconcile() {
        val live = HashSet<String>()
        query("SELECT original,thumb FROM photo").use { rows ->
            while (rows.moveToNext()) { live += rows.getString(0); live += rows.getString(1) }
        }
        media.listFiles()?.forEach { f ->
            if (f.name !in live && (f.name.endsWith(".stage") ||
                runCatching { UUID.fromString(f.name).toString() == f.name }.getOrDefault(false))) {
                check(f.delete())
            }
        }
    }

    private fun Cursor.photo() = VaultPhoto(UUID.fromString(getString(0)), getLong(1), LocalDate.parse(getString(2)),
        getString(3), getInt(4) == 1, getString(5), UUID.fromString(getString(6)), UUID.fromString(getString(7)))

    fun list(offset: Int = 0, angle: String? = null, month: String? = null, cameraOnly: Boolean = false): List<VaultPhoto> {
        require(offset >= 0)
        val filter = StringBuilder(scope)
        val args = mutableListOf<String>()
        if (angle != null) { filter.append(" AND angle=?"); args += angle }
        if (cameraOnly) filter.append(" AND imported=0")
        if (month != null) { filter.append(" AND substr(day,1,7)=?"); args += month }
        return query("SELECT $fields FROM $table WHERE $filter ORDER BY day DESC,created DESC,id DESC LIMIT 10 OFFSET $offset",
            *args.toTypedArray()).use { c -> buildList { while (c.moveToNext()) add(c.photo()) } }
    }

    private fun requireCurrent(p: VaultPhoto) {
        query("SELECT $fields FROM photo WHERE $scope AND id=? AND rev=?", p.id.toString(), p.revision.toString()).use {
            check(it.moveToFirst() && it.photo() == p)
        }
    }

    private fun read(file: File, role: Int, id: UUID): ByteArray {
        check(file.canonicalFile == file.absoluteFile && file.length() in 57..(32L shl 20))
        return DataInputStream(file.inputStream()).use { input ->
            val header = ByteArray(56)
            input.readFully(header)
            val length = java.nio.ByteBuffer.wrap(header).getLong(48)
            require(length in 1..minOf((32L shl 20), file.length() - 56))
            require(header.contentEquals(VaultCrypto.mediaHeader(role, epoch, vault, id, length.toInt())))
            val bytes = ByteArray(length.toInt())
            try {
                DataInputStream(streams[role - 1].newDecryptingStream(input, header)).use {
                    it.readFully(bytes)
                    check(it.read() == -1)
                }
                bytes
            } catch (e: Throwable) { bytes.fill(0); throw e }
        }
    }

    private fun stage(role: Int, id: UUID, data: ByteArray) {
        val temp = File(media, "$id.stage")
        val final = File(media, "$id")
        check(!final.exists() && temp.createNewFile())
        FileOutputStream(temp).use { output ->
            val header = VaultCrypto.mediaHeader(role, epoch, vault, id, data.size)
            output.write(header)
            val target = object : FilterOutputStream(output) {
                override fun close() { flush() }
                override fun write(buffer: ByteArray, offset: Int, count: Int) = out.write(buffer, offset, count)
            }
            streams[role - 1].newEncryptingStream(target, header).use { it.write(data) }
            output.fd.sync()
        }
        val verified = read(temp, role, id)
        try { check(verified.contentEquals(data)) } finally { verified.fill(0) }
        check(temp.renameTo(final))
    }

    private fun encode(bitmap: Bitmap, target: Int): ByteArray {
        val ratio = minOf(1.0, target.toDouble() / maxOf(bitmap.width, bitmap.height))
        val scaled = if (ratio == 1.0) bitmap else Bitmap.createScaledBitmap(bitmap,
            (bitmap.width * ratio).roundToInt().coerceAtLeast(1), (bitmap.height * ratio).roundToInt().coerceAtLeast(1), true)
        val body = ByteArrayOutputStream()
        try {
            check(scaled.compress(Bitmap.CompressFormat.JPEG, 92, body))
            return body.toByteArray()
        } finally { if (scaled !== bitmap) scaled.recycle() }
    }

    fun save(bitmap: Bitmap, day: LocalDate, angle: String, imported: Boolean, note: String, live: () -> Unit) {
        check(week == null && day <= LocalDate.now() && note.length <= 500)
        check(angle in PhotoWorkflow.angles)
        live()
        val id = UUID.randomUUID()
        val original = UUID.randomUUID()
        val thumb = UUID.randomUUID()
        try {
            for ((role, obj) in listOf(1 to original, 2 to thumb)) {
                live()
                val bytes = encode(bitmap, if (role == 1) 4096 else 512)
                try { stage(role, obj, bytes) } finally { bytes.fill(0) }
            }
            val fd = Os.open(media.absolutePath, OsConstants.O_RDONLY or OsConstants.O_NOFOLLOW, 0)
            try {
                check(OsConstants.S_ISDIR(Os.fstat(fd).st_mode))
                Os.fsync(fd)
            } finally { Os.close(fd) }
            transaction(live) {
                db.execSQL("INSERT INTO photo VALUES (?,1,?,?,?,?,?,?,?,'unchecked',1)", arrayOf<Any>(
                    id.toString(), day.toString(), angle, if (imported) 1 else 0, note,
                    original.toString(), thumb.toString(), System.currentTimeMillis()))
            }
        } catch (e: Throwable) {
            // Only the catalog can adjudicate a failed commit with unknown outcome.
            runCatching { reconcile() }
            throw e
        }
    }

    fun note(p: VaultPhoto, text: String, live: () -> Unit) {
        check(week == null && text.length <= 500)
        transaction(live) {
            requireCurrent(p)
            db.execSQL("UPDATE photo SET note=?,rev=rev+1 WHERE id=?", arrayOf(text, p.id.toString()))
        }
    }

    fun delete(photos: List<VaultPhoto>, live: () -> Unit) {
        check(week == null && photos.isNotEmpty())
        transaction(live) {
            for (p in photos) {
                requireCurrent(p)
                db.execSQL("DELETE FROM photo WHERE id=?", arrayOf(p.id.toString()))
            }
        }
        reconcile()
    }

    fun exportSource(id: UUID, revision: Long, generation: Long): VaultPhoto {
        check(week == null && epoch == generation)
        return query("SELECT $fields FROM photo WHERE id=? AND rev=?", id.toString(), revision.toString()).use {
            check(it.moveToFirst())
            it.photo()
        }
    }

    fun export(p: VaultPhoto): ByteArray {
        check(week == null)
        requireCurrent(p)
        return read(File(media, p.full.toString()), 1, p.full)
    }

    fun bitmap(p: VaultPhoto, thumbnail: Boolean = false): Bitmap {
        requireCurrent(p)
        val id = if (thumbnail) p.thumb else p.full
        val data = read(File(media, "$id"), if (thumbnail) 2 else 1, id)
        return try {
            val options = BitmapFactory.Options().apply { inJustDecodeBounds = true }
            BitmapFactory.decodeByteArray(data, 0, data.size, options)
            require(options.outWidth in 1..4096 && options.outHeight in 1..4096)
            var sample = 1
            val edge = if (thumbnail) 512 else 1600
            while (maxOf(options.outWidth, options.outHeight) / sample > edge) sample *= 2
            options.inJustDecodeBounds = false
            options.inSampleSize = sample
            checkNotNull(BitmapFactory.decodeByteArray(data, 0, data.size, options))
        } finally { data.fill(0) }
    }
}
