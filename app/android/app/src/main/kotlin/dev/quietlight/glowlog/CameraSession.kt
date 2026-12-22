package dev.quietlight.glowlog

import android.Manifest
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.ImageFormat
import android.graphics.Paint
import android.view.View
import android.widget.FrameLayout
import android.widget.ImageView
import android.widget.TextView
import androidx.camera.core.Camera
import androidx.camera.core.CameraSelector
import androidx.camera.core.FocusMeteringAction
import androidx.camera.core.ImageCapture
import androidx.camera.core.ImageCaptureException
import androidx.camera.core.ImageProxy
import androidx.camera.core.Preview
import androidx.camera.core.UseCaseGroup
import androidx.camera.core.resolutionselector.ResolutionSelector
import androidx.camera.core.resolutionselector.ResolutionStrategy
import androidx.camera.lifecycle.ProcessCameraProvider
import androidx.camera.view.PreviewView
import androidx.core.content.ContextCompat

/** The manual fallback in Master §38 S5 never promotes unchecked frames to
 * comparable, never starts a detector service and has no automatic shutter. */
internal class CameraSession(
    private val ui: VaultActivity, private val angle: String, private val front: Boolean,
    private val ghost: Bitmap?, private val back: () -> Unit, private val flip: () -> Unit,
    private val captured: (Bitmap) -> Unit
) : AutoCloseable {
    private var provider: ProcessCameraProvider? = null
    private var capture: ImageCapture? = null
    private var preview: Preview? = null
    private var camera: Camera? = null
    private var epoch = 0L
    private var closed = false
    private var waiting = false
    private lateinit var lens: PreviewView
    private lateinit var note: TextView
    private val executor = ContextCompat.getMainExecutor(ui)

    private fun current() = !closed && ui.current(epoch) &&
        ui.checkSelfPermission(Manifest.permission.CAMERA) == PackageManager.PERMISSION_GRANTED

    override fun close() {
        if (closed) return
        closed = true
        val sources = listOfNotNull(preview, capture)
        if (sources.isNotEmpty()) runCatching { provider?.unbind(*sources.toTypedArray()) }
        capture = null
        preview = null
        provider = null
        camera = null
    }

    fun start() {
        ui.page(angle, "Match your position and distance. Use even light and keep other people out of frame.") { close(); back() }
        epoch = ui.token()
        val stage = ui.add(FrameLayout(ui).apply { setBackgroundColor(ui.stage) }, ui.dp(340))
        stage.addOnLayoutChangeListener { view, left, _, right, _, _, _, _, _ ->
            val target = (right - left) * 4 / 3
            if (target > 0 && view.layoutParams.height != target)
                view.layoutParams = view.layoutParams.apply { height = target }
        }
        lens = PreviewView(ui).apply {
            implementationMode = PreviewView.ImplementationMode.COMPATIBLE
            scaleType = PreviewView.ScaleType.FILL_CENTER
        }
        stage.addView(lens)
        if (ghost != null) {
            // Without a recorded crop recipe, the overlay is opt-in and approximate.
            val remembered = ImageView(ui).apply {
                setImageBitmap(ghost)
                alpha = .30f
                scaleX = if (front) -1f else 1f
                scaleType = ImageView.ScaleType.CENTER_CROP
                visibility = View.GONE
                importantForAccessibility = View.IMPORTANT_FOR_ACCESSIBILITY_NO
            }
            stage.addView(remembered)
            val showText = if (angle == "Close-up") "Same area · Show previous" else "Show previous"
            val toggle = ui.button(showText) {}
            val strength = ui.line("Approximate guide · Framing and lens may differ.", 14)
            val opacity = ui.add(android.widget.SeekBar(ui).apply {
                max = 60
                progress = 30
                visibility = View.GONE
                contentDescription = "Previous photo opacity"
            }, ui.dp(52))
            opacity.setOnSeekBarChangeListener(object : android.widget.SeekBar.OnSeekBarChangeListener {
                override fun onProgressChanged(view: android.widget.SeekBar, progress: Int, fromUser: Boolean) {
                    remembered.alpha = progress / 100f
                    strength.text = "Approximate guide · $progress% opacity"
                }
                override fun onStartTrackingTouch(view: android.widget.SeekBar) {}
                override fun onStopTrackingTouch(view: android.widget.SeekBar) {}
            })
            toggle.setOnClickListener {
                if (!current()) return@setOnClickListener
                val show = remembered.visibility != View.VISIBLE
                remembered.visibility = if (show) View.VISIBLE else View.GONE
                opacity.visibility = remembered.visibility
                toggle.text = if (show) "Hide previous" else showText
                strength.text = if (show) "Approximate guide · ${opacity.progress}% opacity"
                    else "Approximate guide · Framing and lens may differ."
            }
        }
        stage.addView(object : View(ui) {
            private val outline = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = Color.WHITE
                style = Paint.Style.STROKE
                strokeWidth = ui.dp(2).toFloat()
            }
            override fun onDraw(canvas: Canvas) {
                val radius = minOf(width * .38f, height * .30f)
                canvas.drawOval(width / 2f - radius, height / 2f - radius * 1.27f,
                    width / 2f + radius, height / 2f + radius * 1.27f, outline)
            }
        })
        note = ui.line("Opening the camera…", 15)
        val shutter = ui.button("Capture anyway", true) {}
        shutter.isEnabled = false
        val switch = ui.button(if (front) "Switch to rear camera" else "Switch to front camera") { close(); flip() }
        ui.button("Cancel") { close(); back() }
        lens.post {
            if (!current()) return@post
            try {
                val request = ProcessCameraProvider.getInstance(ui)
                request.addListener({
                    if (!current()) return@addListener
                    try {
                        val service = request.get()
                        provider = service
                        val selector = if (front) CameraSelector.DEFAULT_FRONT_CAMERA else CameraSelector.DEFAULT_BACK_CAMERA
                        val reverse = if (front) CameraSelector.DEFAULT_BACK_CAMERA else CameraSelector.DEFAULT_FRONT_CAMERA
                        if (!service.hasCamera(selector)) {
                            if (service.hasCamera(reverse)) { close(); flip() } else unavailable()
                            return@addListener
                        }
                        switch.isEnabled = service.hasCamera(reverse)
                        val feed = Preview.Builder().setTargetRotation(lens.display.rotation).build()
                        preview = feed
                        feed.setSurfaceProvider(lens.surfaceProvider)
                        val resolution = ResolutionSelector.Builder().setResolutionStrategy(
                            ResolutionStrategy(android.util.Size(2048, 1536),
                                ResolutionStrategy.FALLBACK_RULE_CLOSEST_LOWER_THEN_HIGHER)
                        ).build()
                        val photo = ImageCapture.Builder().setTargetRotation(lens.display.rotation)
                            .setResolutionSelector(resolution)
                            .setCaptureMode(ImageCapture.CAPTURE_MODE_MINIMIZE_LATENCY)
                            .setFlashMode(ImageCapture.FLASH_MODE_OFF).build()
                        capture = photo
                        val group = UseCaseGroup.Builder().setViewPort(requireNotNull(lens.viewPort))
                            .addUseCase(feed).addUseCase(photo).build()
                        camera = service.bindToLifecycle(ui, selector, group)
                        note.text = "Manual guidance only. Distance, centering, exposure and sharpness are unchecked. Flash is off."
                        shutter.isEnabled = true
                        var confirmed = false
                        shutter.setOnClickListener {
                            if (!current() || waiting) return@setOnClickListener
                            if (!confirmed) {
                                confirmed = true
                                note.text = "This photo will be marked unchecked. Confirm there’s only one person in frame."
                                shutter.text = "Just me · Take photo"
                            } else {
                                waiting = true
                                shutter.isEnabled = false
                                switch.isEnabled = false
                                try { focus(photo) } catch (_: Exception) { unavailable() }
                            }
                        }
                    } catch (_: Exception) { unavailable() }
                }, executor)
            } catch (_: Exception) { unavailable() }
        }
    }

    private fun focus(photo: ImageCapture) {
        val point = lens.meteringPointFactory.createPoint(lens.width * .5f, lens.height * .5f)
        val action = FocusMeteringAction.Builder(point,
            FocusMeteringAction.FLAG_AF or FocusMeteringAction.FLAG_AE or FocusMeteringAction.FLAG_AWB)
            .disableAutoCancel().build()
        val active = camera ?: return unavailable()
        note.text = "Hold still…"
        lens.postDelayed({ if (waiting && current()) unavailable() }, 15_000L)
        if (active.cameraInfo.isFocusMeteringSupported(action)) {
            active.cameraControl.startFocusAndMetering(action).addListener({
                if (current()) captureOnce(photo)
            }, executor)
        } else captureOnce(photo)
    }

    private fun captureOnce(photo: ImageCapture) {
        if (!current()) return
        try {
            photo.takePicture(executor, object : ImageCapture.OnImageCapturedCallback() {
                override fun onError(exception: ImageCaptureException) { if (current()) unavailable() }

                override fun onCaptureSuccess(image: ImageProxy) {
                    if (!current()) { image.close(); return }
                    val imageBytes: ByteArray
                    val rotation: Int
                    val crop: android.graphics.Rect
                    try {
                        rotation = image.imageInfo.rotationDegrees
                        crop = android.graphics.Rect(image.cropRect)
                        require(image.format == ImageFormat.JPEG)
                        val plane = image.planes.single().buffer
                        require(plane.remaining() in 1..(25 shl 20))
                        imageBytes = ByteArray(plane.remaining())
                        plane.get(imageBytes)
                    } catch (_: Exception) { unavailable(); return }
                    catch (_: OutOfMemoryError) { unavailable(); return }
                    finally { image.close() }
                    close()
                    ui.work(operation = { live ->
                        try {
                            live()
                            PhotoTransfer.upright(imageBytes, "image/jpeg", rotation, crop)
                        } finally { imageBytes.fill(0) }
                    }, done = captured)
                }
            })
        } catch (_: Exception) { unavailable() }
    }

    private fun unavailable() {
        if (closed) return
        close()
        ui.page("Camera unavailable", "Check camera permission or try the other lens. No photo was saved.") { back() }
        ui.button("Return to photos", primary = true) { back() }
    }
}
