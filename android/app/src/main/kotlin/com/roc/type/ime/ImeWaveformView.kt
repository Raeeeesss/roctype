package com.roc.type.ime

import android.content.Context
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.RadialGradient
import android.graphics.RectF
import android.graphics.Shader
import android.view.View
import kotlin.math.max
import kotlin.math.min

/**
 * Custom 60fps Warm Editorial IME Waveform + Breathing Terracotta Bottom Aura View.
 * Renders 40 center-mirrored grey rounded bars (`#9E9891` -> `#4A4642`) over
 * the subtle radial terracotta glow (`#61E8926D` -> `#38F4B89B` -> transparent).
 */
class ImeWaveformView(context: Context) : View(context) {

    private var bars: FloatArray = FloatArray(ImeAudioCapture.BAR_COUNT) { 0.12f }
    private var auraLevel: Float = 0.0f

    private val barPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        style = Paint.Style.FILL
    }
    private val baselinePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.argb(56, 0x9E, 0x98, 0x91)
        strokeWidth = dp(1f)
    }
    private val auraPaint = Paint(Paint.ANTI_ALIAS_FLAG)
    private val rectF = RectF()

    private val mutedColor = Color.rgb(0x9E, 0x98, 0x91)
    private val peakColor = Color.rgb(0x4A, 0x46, 0x42)

    fun updateWaveform(newBars: FloatArray, normalizedLevel: Float) {
        bars = newBars
        auraLevel = normalizedLevel.coerceIn(0f, 1f)
        postInvalidateOnAnimation()
    }

    fun resetIdle() {
        bars = FloatArray(ImeAudioCapture.BAR_COUNT) { 0.12f }
        auraLevel = 0f
        postInvalidateOnAnimation()
    }

    override fun onDraw(canvas: Canvas) {
        super.onDraw(canvas)
        val w = width.toFloat()
        val h = height.toFloat()
        if (w <= 0f || h <= 0f) return

        // 1. Subtle Warm Terracotta Radial Aura behind the waveform
        val auraRadius = max(w * 0.45f, dp(90f)) * (0.96f + auraLevel * 0.12f)
        auraPaint.shader = RadialGradient(
            w * 0.5f,
            h * 0.95f,
            auraRadius,
            intArrayOf(
                Color.argb(96, 0xE8, 0x92, 0x6D),
                Color.argb(54, 0xF4, 0xB8, 0x9B),
                Color.argb(0, 0xFA, 0xF8, 0xF5),
            ),
            floatArrayOf(0f, 0.55f, 1f),
            Shader.TileMode.CLAMP
        )
        canvas.drawRect(0f, 0f, w, h, auraPaint)

        // 2. 40-bar symmetric horizontal center-mirrored grey pill waveform
        val barWidth = dp(3f)
        val gap = dp(3f)
        val step = barWidth + gap

        val maxFit = max(8, ((w - dp(24f) + gap) / step).toInt())
        val count = min(bars.size, maxFit)
        val totalW = count * barWidth + (count - 1) * gap
        val startX = (w - totalW) * 0.5f
        val centerY = h * 0.5f
        val offset = (bars.size - count) / 2

        canvas.drawLine(dp(12f), centerY, w - dp(12f), centerY, baselinePaint)

        val maxBarHeight = h * 0.82f
        val radius = dp(99f)

        for (i in 0 until count) {
            val level = bars[offset + i].coerceIn(0.10f, 1.0f)
            val barH = max(dp(4f), level * maxBarHeight)
            val left = startX + i * step
            rectF.set(
                left,
                centerY - barH * 0.5f,
                left + barWidth,
                centerY + barH * 0.5f
            )
            barPaint.color = lerpColor(mutedColor, peakColor, level)
            canvas.drawRoundRect(rectF, radius, radius, barPaint)
        }
    }

    private fun lerpColor(start: Int, end: Int, t: Float): Int {
        val clamped = t.coerceIn(0f, 1f)
        val r = (Color.red(start) + (Color.red(end) - Color.red(start)) * clamped).toInt()
        val g = (Color.green(start) + (Color.green(end) - Color.green(start)) * clamped).toInt()
        val b = (Color.blue(start) + (Color.blue(end) - Color.blue(start)) * clamped).toInt()
        return Color.rgb(r, g, b)
    }

    private fun dp(value: Float): Float = value * resources.displayMetrics.density
}
