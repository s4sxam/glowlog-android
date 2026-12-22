package dev.quietlight.glowlog

import android.content.Context
import android.content.Intent
import android.content.pm.ApplicationInfo
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Matrix
import android.graphics.Rect
import android.graphics.ColorSpace
import android.net.Uri
import android.provider.DocumentsContract
import androidx.exifinterface.media.ExifInterface
import java.io.ByteArrayInputStream
import java.io.ByteArrayOutputStream
import java.util.UUID

/** A one-use picker continuation. No persistent read or write permission is taken. */
internal class PhotoTransfer(
    val exportId: UUID? = null,
    val revision: Long = 0L,
    val epoch: Long = 0L,
    val documents: List<Uri> = emptyList(),
    val target: Uri? = null
) {
    private val tree get() = exportId != null

    @Suppress("DEPRECATION")
    fun request(context: Context): Intent {
        val action = if (tree) Intent.ACTION_OPEN_DOCUMENT_TREE else Intent.ACTION_OPEN_DOCUMENT
        val request = Intent(action).putExtra(Intent.EXTRA_LOCAL_ONLY, true)
        if (!tree) {
            request.addCategory(Intent.CATEGORY_OPENABLE)
            request.type = "image/*"
            request.putExtra(Intent.EXTRA_MIME_TYPES, arrayOf("image/jpeg", "image/png"))
            request.putExtra(Intent.EXTRA_ALLOW_MULTIPLE, true)
        }
        val match = context.packageManager.resolveActivity(request, PackageManager.MATCH_DEFAULT_ONLY)?.activityInfo
        require(match != null && trusted(match.applicationInfo) &&
            match.packageName in setOf("com.android.documentsui", "com.google.android.documentsui"))
        request.setClassName(match.packageName, match.name)
        return request
    }

    private fun trusted(info: ApplicationInfo) =
        info.flags and (ApplicationInfo.FLAG_SYSTEM or ApplicationInfo.FLAG_UPDATED_SYSTEM_APP) != 0

    @Suppress("DEPRECATION")
    private fun verify(context: Context, uri: Uri) {
        require(uri.scheme == "content" && uri.userInfo == null)
        val authority = requireNotNull(uri.authority)
        val provider = context.packageManager.resolveContentProvider(authority, 0)
        require(provider != null && trusted(provider.applicationInfo))
        val id = if (tree) DocumentsContract.getTreeDocumentId(uri) else {
            require(DocumentsContract.isDocumentUri(context, uri))
            DocumentsContract.getDocumentId(uri)
        }
        when (authority) {
            "com.android.externalstorage.documents" -> require(id.startsWith("primary:") && ".." !in id.split('/'))
            "com.android.providers.media.documents" -> require(!tree && Regex("image:[0-9]+").matches(id))
            else -> error("Unavailable local document")
        }
        val doc = if (tree) DocumentsContract.buildDocumentUriUsingTree(uri, id) else uri
        val flags = context.contentResolver.query(doc, arrayOf(DocumentsContract.Document.COLUMN_FLAGS),
            null, null, null)?.use { cursor -> check(cursor.moveToFirst()); cursor.getInt(0) } ?: error("No metadata")
        require(flags and DocumentsContract.Document.FLAG_VIRTUAL_DOCUMENT == 0)
        if (tree) require(flags and DocumentsContract.Document.FLAG_DIR_SUPPORTS_CREATE != 0)
    }

    fun selected(data: Intent): PhotoTransfer {
        if (tree) {
            val uri = requireNotNull(data.data)
            require(uri.scheme == "content" && DocumentsContract.isTreeUri(uri))
            return PhotoTransfer(exportId, revision, epoch, target = uri)
        }
        val clip = data.clipData
        val docs = if (clip == null) listOf(requireNotNull(data.data)) else {
            require(clip.itemCount in 1..20)
            List(clip.itemCount) { requireNotNull(clip.getItemAt(it).uri) }.distinct()
        }
        require(docs.size in 1..20)
        return PhotoTransfer(documents = docs)
    }

    fun decode(context: Context, index: Int, live: () -> Unit): Bitmap {
        val doc = documents[index]
        verify(context, doc)
        val mime = context.contentResolver.getType(doc)
        require(mime == "image/jpeg" || mime == "image/png")
        val memory = ByteArrayOutputStream()
        val chunk = ByteArray(64 * 1024)
        try {
            requireNotNull(context.contentResolver.openInputStream(doc)).use { source ->
                while (true) {
                    live()
                    val count = source.read(chunk)
                    if (count < 0) break
                    require(count > 0 && memory.size() + count <= 25 shl 20)
                    memory.write(chunk, 0, count)
                }
            }
        } finally { chunk.fill(0) }
        val bytes = memory.toByteArray()
        try {
            live()
            return upright(bytes, mime)
        } finally { bytes.fill(0) }
    }

    fun write(context: Context, original: ByteArray, live: () -> Unit) {
        val uri = requireNotNull(target)
        verify(context, uri)
        val root = DocumentsContract.buildDocumentUriUsingTree(uri, DocumentsContract.getTreeDocumentId(uri))
        val cr = context.contentResolver
        val name = UUID.randomUUID().toString()
        live()
        val partial = requireNotNull(DocumentsContract.createDocument(cr, root, "image/jpeg", "incomplete-$name.jpg"))
        var complete = false
        try {
            val flags = cr.query(partial, arrayOf(DocumentsContract.Document.COLUMN_FLAGS), null, null, null)?.use {
                require(it.moveToFirst()); it.getInt(0)
            } ?: error("Missing capabilities")
            val required = DocumentsContract.Document.FLAG_SUPPORTS_RENAME or
                DocumentsContract.Document.FLAG_SUPPORTS_DELETE or DocumentsContract.Document.FLAG_SUPPORTS_WRITE
            require(flags and required == required)
            live()
            requireNotNull(cr.openOutputStream(partial, "w")).use { output ->
                var position = 0
                while (position < original.size) {
                    live()
                    val count = minOf(original.size - position, 65536)
                    output.write(original, position, count)
                    position += count
                }
                output.flush()
            }
            live()
            requireNotNull(cr.openInputStream(partial)).use { input ->
                val buffer = ByteArray(65536)
                try {
                    var pos = 0
                    while (pos < original.size) {
                        live()
                        val len = input.read(buffer)
                        check(len > 0 && pos + len <= original.size)
                        for (i in 0 until len) check(original[pos + i] == buffer[i])
                        pos += len
                    }
                    check(input.read() == -1)
                } finally { buffer.fill(0) }
            }
            live()
            requireNotNull(DocumentsContract.renameDocument(cr, partial, "GlowLog-$name.jpg"))
            complete = true
        } finally {
            if (!complete) runCatching { DocumentsContract.deleteDocument(cr, partial) }
        }
    }

    companion object {
        private fun isStaticPng(data: ByteArray): Boolean {
            if (data.size < 33 || !data.copyOfRange(0, 8).contentEquals(
                    byteArrayOf(-119, 80, 78, 71, 13, 10, 26, 10))) return false
            val input = java.nio.ByteBuffer.wrap(data)
            input.position(8)
            while (input.remaining() >= 12) {
                val size = input.int
                val type = input.int
                if (size < 0 || size > input.remaining() - 4 || type == 0x6163544c) return false
                if (type == 0x49454e44) return size == 0 && input.remaining() == 4
                input.position(input.position() + size + 4)
            }
            return false
        }

        fun upright(data: ByteArray, mime: String, cameraRotation: Int? = null, crop: Rect? = null): Bitmap {
            require(data.size in 12..(25 shl 20))
            val jpeg = data[0] == (-1).toByte() && data[1] == (-40).toByte() && data[2] == (-1).toByte() &&
                data[data.lastIndex - 1] == (-1).toByte() && data.last() == (-39).toByte()
            require(mime == "image/jpeg" && jpeg || mime == "image/png" && isStaticPng(data))
            val options = BitmapFactory.Options().apply { inJustDecodeBounds = true }
            BitmapFactory.decodeByteArray(data, 0, data.size, options)
            require(options.outMimeType == mime && options.outWidth in 1..8192 && options.outHeight in 1..8192 &&
                options.outWidth.toLong() * options.outHeight <= 24_000_000L)
            val frame = Rect(0, 0, options.outWidth, options.outHeight)
            val area = crop ?: frame
            require(!area.isEmpty && frame.contains(area))
            val exif = ExifInterface(ByteArrayInputStream(data))
            val angle = cameraRotation ?: exif.rotationDegrees
            if (cameraRotation != null) require(!exif.isFlipped && exif.rotationDegrees in setOf(0, angle))
            require(angle in listOf(0, 90, 180, 270))
            val matrix = Matrix()
            if (exif.isFlipped) matrix.postScale(-1f, 1f)
            matrix.postRotate(angle.toFloat())
            var sample = 1
            while (maxOf(options.outWidth, options.outHeight) / sample > 3072) sample *= 2
            options.inJustDecodeBounds = false
            options.inSampleSize = sample
            options.inPreferredColorSpace = ColorSpace.get(ColorSpace.Named.SRGB)
            val raw = requireNotNull(BitmapFactory.decodeByteArray(data, 0, data.size, options))
            if (matrix.isIdentity && area == frame) return raw
            val left = area.left * raw.width / frame.width()
            val top = area.top * raw.height / frame.height()
            val right = (area.right * raw.width + frame.width() - 1) / frame.width()
            val bottom = (area.bottom * raw.height + frame.height() - 1) / frame.height()
            val oriented = try {
                Bitmap.createBitmap(raw, left, top, right - left, bottom - top, matrix, true)
            } catch (failure: Throwable) {
                raw.recycle()
                throw failure
            }
            if (oriented !== raw) raw.recycle()
            return oriented
        }
    }
}
