package dev.quietlight.glowlog

import android.content.Context
import android.database.DatabaseErrorHandler
import android.database.sqlite.SQLiteDatabase
import org.json.JSONArray
import org.json.JSONObject
import java.io.Closeable
import java.io.File
import java.security.MessageDigest
import java.util.UUID

internal fun token() = UUID.randomUUID().toString()
internal fun opaque(namespace: String, key: String): String =
    android.util.Base64.encodeToString(
        MessageDigest.getInstance("SHA-256").digest((namespace + ":" + key).toByteArray()),
        android.util.Base64.NO_WRAP or android.util.Base64.URL_SAFE or android.util.Base64.NO_PADDING
    )

internal fun JSONObject.rows(name: String): MutableList<JSONObject> {
    val array = optJSONArray(name) ?: return mutableListOf()
    return MutableList(array.length()) { array.getJSONObject(it) }
}

/**
 * Private bounded OS projection. No user-entered content, app database or vault access.
 * The two files are deliberately distinct. Direct Boot can only read the routine index.
 * The custom corruption handler fails closed instead of silently recreating an empty ledger.
 */
internal class AlarmJournal(context: Context, lockedIndex: Boolean) : Closeable {
    // The ordinary application context is credential protected on API 26+.
    // Opening a CE ledger is forbidden while locked or from the DP context.
    private val base = if (lockedIndex) context.createDeviceProtectedStorageContext()
                       else context.applicationContext.also { check(!it.isDeviceProtectedStorage) }
    private val file = File(base.noBackupFilesDir, if (lockedIndex) "routine-index.db" else "delivery.db")
    private val db = SQLiteDatabase.openDatabase(file.path, null,
        SQLiteDatabase.CREATE_IF_NECESSARY or SQLiteDatabase.NO_LOCALIZED_COLLATORS,
        DatabaseErrorHandler { throw IllegalStateException("DELIVERY_CORRUPT") })
    val data: JSONObject

    init {
        try {
            db.execSQL("PRAGMA synchronous=FULL")
            db.rawQuery("PRAGMA busy_timeout=1000", null).use { it.moveToFirst() }
            require(db.version == 0 || db.version == 1)
            if (db.version == 0) {
                db.beginTransaction()
                try {
                    db.execSQL("CREATE TABLE current(id INTEGER PRIMARY KEY CHECK(id=1), body TEXT NOT NULL)")
                    db.execSQL("INSERT INTO current(id,body) VALUES(1,'{}')")
                    db.version = 1
                    db.setTransactionSuccessful()
                } finally { db.endTransaction() }
            }
            data = db.rawQuery("SELECT body FROM current WHERE id=1", null).use {
                check(it.moveToFirst())
                JSONObject(it.getString(0))
            }
        } catch (e: Exception) {
            db.close()
            throw e
        }
    }

    fun save() {
        db.compileStatement("UPDATE current SET body=? WHERE id=1").use {
            it.bindString(1, data.toString())
            check(it.executeUpdateDelete() == 1)
        }
    }

    fun writeIndex(rows: Collection<JSONObject>) {
        data.put("routines", JSONArray(rows))
        save()
    }

    fun clear() {
        data.keys().asSequence().toList().forEach { data.remove(it) }
        save()
    }

    override fun close() = db.close()
}
