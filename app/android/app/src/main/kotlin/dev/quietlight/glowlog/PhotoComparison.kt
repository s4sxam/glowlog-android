package dev.quietlight.glowlog

import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.RectF
import android.view.MotionEvent
import android.view.ScaleGestureDetector
import android.view.View

/** Rendering only. Transform changes are shared and never alter the stored originals. */
internal class PhotoComparison(
    private val ui: VaultActivity,
    private val earlier: Bitmap,
    private val later: Bitmap,
    label: String
) : View(ui) {
    private val epoch = ui.token()
    private val brush = Paint(Paint.FILTER_BITMAP_FLAG)
    private val divider = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.WHITE
        strokeWidth = ui.dp(2).toFloat()
    }
    private val rect = RectF()
    private var zoom = 1f
    private var xShift = 0f
    private var yShift = 0f
    private var lastX = 0f
    private var lastY = 0f
    var sideBySide = false
        set(value) {
            field = value
            reset()
        }
    private var settle: android.animation.ValueAnimator? = null
    private var fraction = .5f
        set(value) {
            field = value.coerceIn(0f, 1f)
            invalidate()
        }

    fun setSplit(target: Float, dragging: Boolean) {
        settle?.cancel()
        settle = null
        if (!ui.current(epoch)) return
        if (dragging || ui.reduceMotion || sideBySide || target == fraction) {
            fraction = target
            return
        }
        settle = android.animation.ValueAnimator.ofFloat(fraction, target).apply {
            duration = 160
            interpolator = android.view.animation.DecelerateInterpolator()
            addUpdateListener {
                if (ui.current(epoch)) fraction = it.animatedValue as Float else it.cancel()
            }
            start()
        }
    }

    override fun onDetachedFromWindow() {
        settle?.cancel()
        settle = null
        super.onDetachedFromWindow()
    }

    private val pinch = ScaleGestureDetector(ui, object : ScaleGestureDetector.SimpleOnScaleGestureListener() {
        override fun onScale(detector: ScaleGestureDetector): Boolean {
            magnify(detector.scaleFactor)
            return true
        }
    })

    init {
        contentDescription = label
        setBackgroundColor(ui.stage)
        isSaveEnabled = false
    }

    fun reset() {
        zoom = 1f
        xShift = 0f
        yShift = 0f
        invalidate()
    }

    fun magnify(factor: Float) {
        zoom = (zoom * factor).coerceIn(1f, 4f)
        move(0f, 0f)
    }

    fun move(dx: Float, dy: Float) {
        val limit = (zoom - 1f) / 2f
        xShift = (xShift + dx).coerceIn(-limit, limit)
        yShift = (yShift + dy).coerceIn(-limit, limit)
        invalidate()
    }

    override fun onTouchEvent(event: MotionEvent): Boolean {
        if (!ui.current(epoch)) return false
        pinch.onTouchEvent(event)
        when (event.actionMasked) {
            MotionEvent.ACTION_DOWN, MotionEvent.ACTION_POINTER_DOWN ->
                parent.requestDisallowInterceptTouchEvent(zoom > 1f || event.pointerCount > 1)
            MotionEvent.ACTION_MOVE -> if (!pinch.isInProgress && zoom > 1f && event.pointerCount == 1) {
                val span = if (sideBySide) width / 2f else width.toFloat()
                move((event.x - lastX) / span.coerceAtLeast(1f), (event.y - lastY) / height.coerceAtLeast(1))
            }
            MotionEvent.ACTION_UP, MotionEvent.ACTION_CANCEL ->
                parent.requestDisallowInterceptTouchEvent(false)
        }
        lastX = event.x
        lastY = event.y
        return true
    }

    private fun show(canvas: Canvas, photo: Bitmap, left: Float, right: Float) {
        val w = right - left
        val h = height.toFloat()
        val scale = minOf(w / photo.width, h / photo.height) * zoom
        val scaledW = photo.width * scale
        val scaledH = photo.height * scale
        val x = left + (w - scaledW) / 2 + (xShift * w).coerceIn(
            -maxOf(0f, scaledW - w) / 2, maxOf(0f, scaledW - w) / 2)
        val y = (h - scaledH) / 2 + (yShift * h).coerceIn(
            -maxOf(0f, scaledH - h) / 2, maxOf(0f, scaledH - h) / 2)
        rect.set(x, y, x + scaledW, y + scaledH)
        canvas.save()
        canvas.clipRect(left, 0f, right, h)
        canvas.drawColor(ui.stage)
        canvas.drawBitmap(photo, null, rect, brush)
        canvas.restore()
    }

    override fun onDraw(canvas: Canvas) {
        if (!ui.current(epoch)) return
        val end = width.toFloat()
        val split = if (sideBySide) end / 2 else end * fraction
        if (sideBySide) {
            show(canvas, earlier, 0f, split)
            show(canvas, later, split, end)
        } else {
            show(canvas, later, 0f, end)
            canvas.save()
            canvas.clipRect(0f, 0f, split, height.toFloat())
            show(canvas, earlier, 0f, end)
            canvas.restore()
        }
        if (split > 0f && split < end) canvas.drawLine(split, 0f, split, height.toFloat(), divider)
    }
}
