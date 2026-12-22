package dev.quietlight.glowlog

import android.Manifest
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.drawable.GradientDrawable
import android.view.Gravity
import android.widget.CheckBox
import android.view.View
import android.widget.ImageView
import android.widget.LinearLayout
import android.widget.SeekBar
import android.widget.TextView
import java.time.LocalDate
import java.time.YearMonth
import java.time.format.DateTimeFormatter
import java.util.Locale

/** One session, one purpose. Weekly grants have no mutation or full timeline path. */
internal class PhotoWorkflow(
    private val ui: VaultActivity, private val db: VaultCatalog,
    private val week: LocalDate?, private val markers: Map<String, String>
) : AutoCloseable {
    companion object {
        val angles = listOf("Front", "Left", "Right", "Close-up")
        private val format = DateTimeFormatter.ofPattern("EEE, d MMM yyyy", Locale.ENGLISH)
    }
    private var angle: String? = null
    private var month: YearMonth? = null
    private var offset = 0
    private var selection = linkedSetOf<VaultPhoto>()
    private var camera: CameraSession? = null
    private var pending: PhotoTransfer? = null
    private var index = 0
    private var saved = 0
    private var shotSet = listOf<String>()
    private var closed = false
    private val active get() = week == null
    private fun title(p: VaultPhoto) = "${p.angle}  ·  ${p.date.format(format)}"

    override fun close() {
        if (closed) return
        closed = true
        camera?.close()
        camera = null
        pending = null
        selection.clear()
        VaultLane.io.execute { db.close() }
    }

    private fun image(bitmap: Bitmap, label: String) = ImageView(ui).apply {
        setBackgroundColor(ui.stage)
        scaleType = ImageView.ScaleType.FIT_CENTER
        contentDescription = label
        setImageBitmap(bitmap)
    }

    private fun lockButton() { ui.button("Lock now") { ui.leave() } }

    fun timeline(message: String = "") {
        camera?.close()
        camera = null
        pending = null
        ui.work(operation = { db.list(offset, angle, month?.toString()) }) { rows ->
            if (rows.isEmpty() && offset > 0) { offset = 0; timeline(message); return@work }
            ui.page(if (active) "Your photos" else "Photos this week")
            if (week != null) ui.line("${week.format(format)} – ${week.plusDays(6).format(format)}")
            if (message.isNotEmpty()) ui.line(message, 16, ui.accent, true)
            if (active) {
                ui.button("Take photos", primary = true) { startSet() }
                ui.button("Import from this device") { importGuide() }
            }
            if (rows.isNotEmpty() || angle != null || month != null) {
                ui.button("${angle ?: "All angles"}  ·  ${month?.toString() ?: if (active) "All months" else "This week"}") { filters() }
            }
            if (rows.isEmpty()) {
                ui.line(if (angle == null && month == null) "No photos yet" else "No matching photos", 20, ui.ink, true)
                if (active) ui.line("Take a photo near the same window at the same time of day. Next time a faint guide will help you line up.")
            } else {
                ui.line("Open a photo to review it. Choose two camera photos to compare the same angle.", 14)
            }
            if (selection.isNotEmpty()) {
                ui.line("${selection.size} selected", 17, ui.ink, true)
                if (selection.size == 2) {
                    if (selection.none { it.imported }) {
                        ui.button("Compare selected", true) { compare(selection.toList()) }
                    } else ui.line("Imported photos are view-only until quality checks are available.")
                }
                if (active) ui.button("Delete selected", destructive = true) { remove(selection.toList()) }
                ui.button("Clear selection") { selection.clear(); timeline() }
            }
            var last: LocalDate? = null
            val epoch = ui.token()
            for (p in rows.take(9)) {
                if (last != p.date) {
                    last = p.date
                    ui.line(p.date.format(format), 17, ui.ink, true)
                    if (active) markers[p.date.toString()]?.let { ui.line(it, 14, ui.accent) }
                }
                val row = ui.add(LinearLayout(ui).apply {
                    gravity = Gravity.CENTER_VERTICAL
                    setPadding(ui.dp(8), ui.dp(8), ui.dp(8), ui.dp(8))
                    background = GradientDrawable().apply {
                        setColor(ui.tone("#FFFFFF", "#19231D"))
                        cornerRadius = ui.dp(16).toFloat()
                    }
                })
                val thumb = ImageView(ui).apply {
                    scaleType = ImageView.ScaleType.CENTER_CROP
                    setBackgroundColor(ui.stage)
                    contentDescription = "Open ${title(p)}"
                    setOnClickListener { if (ui.current(epoch)) detail(p) }
                }
                row.addView(thumb, LinearLayout.LayoutParams(ui.dp(72), ui.dp(88)))
                val name = TextView(ui).apply {
                    text = "${p.angle}\n${if (p.imported) "Imported" else "Manual"} · Unchecked"
                    setTextColor(ui.ink)
                    textSize = 15f
                    setPadding(ui.dp(12), ui.dp(8), ui.dp(4), ui.dp(8))
                    minHeight = ui.dp(56)
                    gravity = Gravity.CENTER_VERTICAL
                    setOnClickListener { if (ui.current(epoch)) detail(p) }
                }
                row.addView(name, LinearLayout.LayoutParams(0, -2, 1f))
                row.addView(CheckBox(ui).apply {
                    contentDescription = "Select ${title(p)}"
                    minHeight = ui.dp(52)
                    minWidth = ui.dp(52)
                    isChecked = p in selection
                    setOnClickListener {
                        if (!ui.current(epoch)) return@setOnClickListener
                        if (isChecked) selection.add(p) else selection.remove(p)
                        timeline()
                    }
                })
                ui.work(hold = false, onError = { name.text = "${p.angle}\nPhoto unavailable" },
                    operation = { db.bitmap(p, true) }) { thumb.setImageBitmap(it) }
            }
            if (offset > 0) ui.button("Newer photos") { offset -= 9; timeline() }
            if (rows.size > 9) ui.button("Older photos") { offset += 9; timeline() }
            lockButton()
        }
    }

    private fun filters() {
        ui.page("Filter photos", "Choose a view.") { timeline() }
        for (value in listOf<String?>(null) + angles) {
            ui.button(value ?: "All angles", value == angle) { angle = value; offset = 0; timeline() }
        }
        if (active) {
            val current = month ?: YearMonth.now()
            ui.line("Month", 18, ui.ink, true)
            ui.button("All months") { month = null; offset = 0; timeline() }
            ui.button("View $current") { month = current; offset = 0; timeline() }
            ui.button("Previous month") { month = current.minusMonths(1); filters() }
            if (current < YearMonth.now()) ui.button("Next month") { month = current.plusMonths(1); filters() }
        }
        ui.button("Done") { offset = 0; timeline() }
    }

    private fun detail(photo: VaultPhoto) {
        ui.work(onError = {
            ui.page("Photo unavailable", "This encrypted photo couldn’t be verified.") { timeline() }
            ui.button("Back to photos") { timeline() }
            if (active) ui.button("Delete this photo", destructive = true) { remove(listOf(photo)) }
        }, operation = { db.bitmap(photo) }) { bitmap ->
            ui.page(photo.angle, photo.date.format(format)) { timeline() }
            ui.add(image(bitmap, title(photo)), ui.dp(338))
            ui.line("Quality unchecked · Not ideal for comparison", 16, ui.ink, true)
            ui.line("Lighting, pose and sharpness couldn’t be verified. Check these yourself.", 14)
            if (active) {
                val note = ui.field("Private note", 500, hidden = false)
                note.setText(photo.note)
                ui.button("Save note", primary = true) {
                    val text = note.text.toString()
                    ui.work(operation = { live -> db.note(photo, text, live) }) {
                        selection.clear()
                        timeline("Note saved")
                    }
                }
            } else if (photo.note.isNotBlank()) ui.line(photo.note)
            if (photo.imported) ui.line("Imported photos are view-only until quality checks are available.")
            else ui.button("Choose a photo to compare") {
                selection.clear()
                selection.add(photo)
                angle = photo.angle
                month = null
                offset = 0
                timeline("Select another photo from the same angle.")
            }
            if (active) {
                ui.button("Export a copy") {
                    ui.page("Export a copy?", "This saves an unencrypted JPEG outside GlowLog. A device service could back it up or share it. The copy includes no notes or location tags. It may remain if export is interrupted.") { detail(photo) }
                    ui.line("Pick a local folder, then confirm your lock. Never choose a shared or automatically synced folder.")
                    ui.button("Choose a folder", true) { ui.pick(PhotoTransfer(photo.id, photo.revision, db.epoch)) }
                    ui.button("Cancel") { detail(photo) }
                }
                ui.button("Delete photo", destructive = true) { remove(listOf(photo)) }
            }
            ui.button("Back to photos") { timeline() }
            lockButton()
        }
    }

    private fun remove(photos: List<VaultPhoto>) {
        check(active)
        ui.page("Delete selected photos?", "This permanently removes the selected photos, thumbnails and notes. Exports or original imports may remain.") { timeline() }
        photos.forEach { ui.line(title(it), 15, ui.ink) }
        ui.button("Delete permanently", destructive = true) {
            ui.authorize("Delete ${photos.size} selected", db.epoch, { live -> db.delete(photos, live) }) {
                selection.clear()
                timeline("Deleted")
            }
        }
        ui.button("Cancel") { timeline() }
    }

    private fun compare(pair: List<VaultPhoto>, sameArea: Boolean = false) {
        val sorted = pair.sortedBy { it.date }
        val first = sorted.first()
        val last = sorted.last()
        if (first.angle != last.angle || sorted.any { it.imported } || first.id == last.id) {
            timeline("Choose two camera photos from the same angle.")
            return
        }
        if (first.angle == "Close-up" && !sameArea) {
            ui.page("Same area?", "Close-ups can be misleading if the area or framing changes.") { timeline() }
            ui.button("Yes, compare originals", true) { compare(pair, true) }
            ui.button("Cancel") { timeline() }
            return
        }
        ui.work(onError = {
            selection.clear()
            timeline("One photo is unavailable. Open it individually to check it.")
        }, operation = { live ->
            val a = db.bitmap(first)
            try { live(); a to db.bitmap(last) }
            catch (error: Throwable) { a.recycle(); throw error }
        }) { (a, b) ->
            val sameDay = first.date == last.date
            val left = if (sameDay) "First selection" else "Earlier"
            val right = if (sameDay) "Second selection" else "Later"
            ui.page("Compare originals", "$left · ${title(first)}\n$right · ${title(last)}") { timeline() }
            ui.line("Quality unchecked · Not ideal for comparison", 15, ui.ink, true)
            ui.line("Lighting and pose can change what you see. Zoom or pan to explore both originals together.", 14)
            val frame = ui.add(PhotoComparison(ui, a, b, "$left on left, $right on right."), ui.dp(356))
            val bar = ui.add(SeekBar(ui).apply {
                max = 1000
                progress = 500
                contentDescription = "Share showing the first photo"
                progressTintList = android.content.res.ColorStateList.valueOf(ui.accent)
                thumbTintList = progressTintList
            }, ui.dp(52))
            val mode = ui.button("Show side by side") {}
            fun select(side: Boolean, value: Int = 500) {
                if (frame.sideBySide != side) frame.sideBySide = side
                bar.visibility = if (side) View.GONE else View.VISIBLE
                bar.progress = value
                mode.text = if (side) "Show divider" else "Show side by side"
            }
            val token = ui.token()
            mode.setOnClickListener {
                if (ui.current(token)) select(!frame.sideBySide)
            }
            bar.setOnSeekBarChangeListener(object : SeekBar.OnSeekBarChangeListener {
                private var dragging = false
                override fun onProgressChanged(view: SeekBar, progress: Int, fromUser: Boolean) {
                    frame.setSplit(progress / 1000f, dragging)
                    if (android.os.Build.VERSION.SDK_INT >= 30) bar.stateDescription = "${progress / 10}% first photo"
                }
                override fun onStartTrackingTouch(view: SeekBar) { dragging = true }
                override fun onStopTrackingTouch(view: SeekBar) { dragging = false }
            })
            ui.button(left) { select(false, 1000) }
            ui.button("Split evenly") { select(false) }
            ui.button(right) { select(false, 0) }
            ui.button("Zoom in") { frame.magnify(1.5f) }
            ui.button("Zoom out") { frame.magnify(1f / 1.5f) }
            ui.button("Reset view") { frame.reset() }
            ui.button("Done") { selection.clear(); timeline() }
            lockButton()
        }
    }

    fun importGuide() {
        check(active)
        ui.page("Import from this device", "Select up to 20 local JPEG or PNG images from internal storage. Each must be at most 25 MiB and 24 megapixels.") { timeline() }
        ui.line("The original stays outside GlowLog. After checking your import, delete the original yourself if you wish. Other copies may remain in backups or Trash.")
        ui.button("Choose local photos", primary = true) { ui.pick(PhotoTransfer()) }
        ui.button("Cancel") { timeline() }
    }

    fun receive(result: PhotoTransfer) {
        check(active)
        val id = result.exportId
        if (id != null) {
            ui.work(operation = { db.exportSource(id, result.revision, result.epoch) }) { p ->
                ui.page("Save an external copy?", "${title(p)}\nA full unencrypted copy will be saved to the local folder you selected. Interrupted exports may leave partial copies there.") { timeline() }
                ui.button("Confirm export", true) {
                    ui.authorize("Confirm single export", db.epoch, { live ->
                        val original = db.export(p)
                        try { result.write(ui, original, live) } finally { original.fill(0) }
                    }) { timeline("Copy saved outside GlowLog.") }
                }
                ui.button("Cancel") { timeline() }
            }
        } else {
            pending = result
            index = 0
            saved = 0
            nextImport()
        }
    }

    private fun nextImport() {
        val batch = requireNotNull(pending)
        if (index >= batch.documents.size) {
            timeline("Imported $saved of ${batch.documents.size}. Originals stay outside GlowLog.")
            return
        }
        ui.work(onError = {
            ui.page("Can’t import this item", "Choose local, static JPEG or PNG files within the size limits. Originals weren’t changed.") { timeline() }
            ui.button("Skip this item") { index++; nextImport() }
            ui.button("Stop importing") { timeline() }
        }, operation = { live -> batch.decode(ui, index, live) }) { image -> review(image, "Front", true) }
    }

    fun startSet() {
        check(active)
        if (ui.checkSelfPermission(Manifest.permission.CAMERA) != PackageManager.PERMISSION_GRANTED) {
            ui.page("Camera access", "Allow the in-app camera for this photo. You can continue without it by importing a local image.") { timeline() }
            ui.button("Allow camera", true) { ui.requestCamera() }
            ui.button("Import instead") { importGuide() }
            ui.button("Cancel") { timeline() }
            return
        }
        ui.page("Choose your angles", "Take photos near the same window at the same time of day. Keep the light even and only yourself in frame.") { timeline() }
        val boxes = angles.mapIndexed { i, value -> ui.add(CheckBox(ui).apply {
            text = value
            textSize = 17f
            setTextColor(ui.ink)
            isChecked = i < 3
            minHeight = ui.dp(50)
            buttonTintList = android.content.res.ColorStateList.valueOf(ui.accent)
        }) }
        val message = ui.line("Manual guidance only. The camera can’t verify faces, light, pose or sharpness.", 15)
        ui.button("Start", primary = true) {
            shotSet = angles.filterIndexed { i, _ -> boxes[i].isChecked }
            if (shotSet.isEmpty()) message.text = "Choose at least one angle." else capture()
        }
        ui.button("Cancel") { timeline() }
    }

    private fun capture(front: Boolean = true) {
        val value = shotSet.first()
        ui.work(operation = { live ->
            db.list(angle = value, cameraOnly = true).firstNotNullOfOrNull {
                live()
                try { db.bitmap(it) } catch (_: Exception) { null }
            }
        }) { ghost ->
            camera?.close()
            val next = CameraSession(ui, value, front, ghost,
                back = { timeline() }, flip = { capture(!front) },
                captured = { bmp -> camera?.close(); camera = null; review(bmp, value, false) })
            camera = next
            next.start()
        }
    }

    private fun review(bitmap: Bitmap, value: String, imported: Boolean) {
        ui.page(if (imported) "Import ${index + 1} of ${pending!!.documents.size}" else "Review · $value",
            "Lighting, pose and sharpness are unchecked. This photo may be less useful for comparison.") { timeline() }
        ui.add(image(bitmap, "Review original"), ui.dp(306))
        var selected = value
        val date = if (imported) {
            val label = ui.button("Angle · $value") {}
            val epoch = ui.token()
            label.setOnClickListener {
                if (!ui.current(epoch)) return@setOnClickListener
                selected = angles[(angles.indexOf(selected) + 1) % angles.size]
                label.text = "Angle · $selected"
            }
            ui.line("Tap the angle to change it. Enter the photo date as YYYY-MM-DD.", 14)
            ui.field("Photo date", 10, hidden = false).apply { setText(LocalDate.now().toString()) }
        } else null
        val note = ui.field("Private note (optional)", 500, hidden = false)
        val warning = ui.line("", 15, ui.danger)
        ui.button(if (imported) "Import into Vault" else "Keep photo", primary = true) {
            val day = if (date == null) LocalDate.now() else runCatching { LocalDate.parse(date.text.toString()) }.getOrNull()
            if (day == null || day.year < 1 || day > LocalDate.now()) {
                warning.text = "Enter today or an earlier date."
            } else {
                val text = note.text.toString()
                ui.work(operation = { live -> db.save(bitmap, day, selected, imported, text, live) }) {
                    bitmap.recycle()
                    if (imported) { saved++; index++; nextImport() }
                    else {
                        shotSet = shotSet.drop(1)
                        if (shotSet.isNotEmpty()) capture()
                        else { angle = null; month = null; offset = 0; timeline("Saved in your Vault") }
                    }
                }
            }
        }
        if (imported) ui.button("Skip") { index++; nextImport() }
        else ui.button("Retake") { capture() }
        ui.button("Discard and stop") { timeline() }
    }
}
