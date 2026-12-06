package com.talktime.talktime

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.LinearGradient
import android.graphics.Paint
import android.graphics.Path
import android.graphics.RadialGradient
import android.graphics.RectF
import android.graphics.Shader
import android.graphics.Typeface
import android.net.Uri
import android.os.Bundle
import android.view.View
import android.widget.RemoteViews
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Locale
import kotlin.math.cos
import kotlin.math.min
import kotlin.math.sin

object TalkTimeWidgetRenderer {
    private const val HOME_WIDGET_PREFS = "HomeWidgetPreferences"

    enum class WidgetSize {
        SMALL,
        MEDIUM,
        LARGE
    }

    fun updateAllWidgets(context: Context) {
        val manager = AppWidgetManager.getInstance(context)

        val smallIds = manager.getAppWidgetIds(
            ComponentName(context, TalkTimeSmallWidgetProvider::class.java)
        )
        for (id in smallIds) {
            updateWidget(
                context = context,
                appWidgetManager = manager,
                appWidgetId = id,
                layoutResId = R.layout.talktime_widget_small,
                size = WidgetSize.SMALL,
                options = manager.getAppWidgetOptions(id)
            )
        }

        val mediumIds = manager.getAppWidgetIds(
            ComponentName(context, TalkTimeMediumWidgetProvider::class.java)
        )
        for (id in mediumIds) {
            updateWidget(
                context = context,
                appWidgetManager = manager,
                appWidgetId = id,
                layoutResId = R.layout.talktime_widget_medium,
                size = WidgetSize.MEDIUM,
                options = manager.getAppWidgetOptions(id)
            )
        }

        val largeIds = manager.getAppWidgetIds(
            ComponentName(context, TalkTimeLargeWidgetProvider::class.java)
        )
        for (id in largeIds) {
            updateWidget(
                context = context,
                appWidgetManager = manager,
                appWidgetId = id,
                layoutResId = R.layout.talktime_widget_large,
                size = WidgetSize.LARGE,
                options = manager.getAppWidgetOptions(id)
            )
        }
    }

    fun updateWidget(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        layoutResId: Int,
        size: WidgetSize,
        options: Bundle? = null
    ) {
        val prefs = context.getSharedPreferences(HOME_WIDGET_PREFS, Context.MODE_PRIVATE)
        val faceId = prefs.getString("active_watch_face_id", "classic_dress") ?: "classic_dress"
        val faceName = prefs.getString("active_watch_face_name", "Classic Dress") ?: "Classic Dress"
        val isAnalog = prefs.getBoolean("is_analog_face", true)
        val accentHex = prefs.getString("accent_color_hex", "#38BDF8") ?: "#38BDF8"
        val dialHex = prefs.getString("dial_color_hex", "#111827") ?: "#111827"
        val use24Hour = prefs.getBoolean("use_24_hour", false)
        val showDate = prefs.getBoolean("show_date", true)
        val darkSurface = prefs.getBoolean("dark_surface", true)
        val transparentBg = prefs.getBoolean("transparent_background", true)
        val speakLabel = prefs.getString("speak_button_label", "Speak Time Now") ?: "Speak Time Now"

        val density = context.resources.displayMetrics.density
        val defaultWidthDp = when (size) {
            WidgetSize.SMALL -> 140
            WidgetSize.MEDIUM -> 280
            WidgetSize.LARGE -> 300
        }
        val defaultHeightDp = when (size) {
            WidgetSize.SMALL -> 140
            WidgetSize.MEDIUM -> 140
            WidgetSize.LARGE -> 300
        }

        val minWidthDp = options?.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, defaultWidthDp)
            ?.takeIf { it > 0 } ?: defaultWidthDp
        val minHeightDp = options?.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT, defaultHeightDp)
            ?.takeIf { it > 0 } ?: defaultHeightDp

        // Reserve space for the Speak button in Medium (right) and Large (bottom)
        val effectiveWidthDp = if (size == WidgetSize.MEDIUM) (minWidthDp - 92).coerceAtLeast(110) else minWidthDp
        val effectiveHeightDp = if (size == WidgetSize.LARGE) (minHeightDp - 74).coerceAtLeast(140) else minHeightDp

        val targetW = (effectiveWidthDp * density).toInt().coerceIn(180, 960)
        val targetH = (effectiveHeightDp * density).toInt().coerceIn(180, 960)

        val palette = resolveFacePalette(
            faceId = faceId,
            customAccentHex = accentHex,
            customDialHex = dialHex,
            darkSurface = darkSurface
        )

        val views = RemoteViews(context.packageName, layoutResId)
        val bgRes = when {
            transparentBg -> R.drawable.widget_bg_transparent
            darkSurface -> R.drawable.widget_bg_dark
            else -> R.drawable.widget_bg_light
        }
        views.setInt(R.id.widget_root_container, "setBackgroundResource", bgRes)

        val faceBitmap = if (isAnalog) {
            val dialPx = min(targetW, targetH)
            renderAnalogWatchFaceBitmap(
                sizePx = dialPx,
                faceId = faceId,
                palette = palette
            )
        } else {
            renderDigitalWatchFaceBitmap(
                widthPx = targetW,
                heightPx = targetH,
                faceId = faceId,
                faceName = faceName,
                use24Hour = use24Hour,
                showDate = showDate && size != WidgetSize.LARGE,
                palette = palette
            )
        }
        views.setImageViewBitmap(R.id.widget_face_bitmap, faceBitmap)

        if (size == WidgetSize.LARGE) {
            val formattedDate = SimpleDateFormat("EEEE, MMM d", Locale.getDefault()).format(Calendar.getInstance().time)
            views.setTextViewText(R.id.widget_date_text, formattedDate)
            views.setViewVisibility(R.id.widget_date_text, if (showDate) View.VISIBLE else View.GONE)
            views.setTextViewText(R.id.widget_speak_btn, speakLabel)
        }

        // Direct background speech intent (speaks time WITHOUT opening the app)
        val speakBroadcastIntent = Intent(context, WidgetSpeakReceiver::class.java).apply {
            action = WidgetSpeakReceiver.ACTION_WIDGET_SPEAK
        }

        if (size == WidgetSize.SMALL) {
            val smallSpeakPending = PendingIntent.getBroadcast(
                context,
                appWidgetId + 30000,
                speakBroadcastIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.widget_root_container, smallSpeakPending)
        } else {
            val openAppIntent = Intent(context, MainActivity::class.java).apply {
                action = Intent.ACTION_VIEW
                data = Uri.parse("talktime://open")
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
            val openAppPending = PendingIntent.getActivity(
                context,
                appWidgetId,
                openAppIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.widget_root_container, openAppPending)

            val buttonSpeakPending = PendingIntent.getBroadcast(
                context,
                appWidgetId + 40000,
                speakBroadcastIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.widget_speak_btn, buttonSpeakPending)
        }

        appWidgetManager.updateAppWidget(appWidgetId, views)
    }

    private data class FacePalette(
        val accent: Int,
        val dialStart: Int,
        val dialEnd: Int,
        val primaryText: Int,
        val secondaryText: Int,
        val bezel: Int
    )

    private fun resolveFacePalette(
        faceId: String,
        customAccentHex: String,
        customDialHex: String,
        darkSurface: Boolean
    ): FacePalette {
        return when (faceId) {
            "obsidian_gold_chrono", "imperial_gold", "sovereign_gold_ribbon", "art_deco_sunburst" -> FacePalette(
                accent = Color.parseColor("#D4AF37"),
                dialStart = Color.parseColor("#1C1917"),
                dialEnd = Color.parseColor("#090807"),
                primaryText = Color.parseColor("#FDE68A"),
                secondaryText = Color.parseColor("#D4AF37"),
                bezel = Color.parseColor("#D4AF37")
            )
            "crimson_telemetry_sport", "velocity_sport_slash", "carbon_fiber_racing", "racing_tachymeter" -> FacePalette(
                accent = Color.parseColor("#EF4444"),
                dialStart = Color.parseColor("#1F242D"),
                dialEnd = Color.parseColor("#0B0D11"),
                primaryText = Color.WHITE,
                secondaryText = Color.parseColor("#FCA5A5"),
                bezel = Color.parseColor("#DC2626")
            )
            "cyber_circuit_hud", "cyber_neon", "mecha_armor_core", "tactical_telemetry_grid" -> FacePalette(
                accent = Color.parseColor("#22D3EE"),
                dialStart = Color.parseColor("#081626"),
                dialEnd = Color.parseColor("#030711"),
                primaryText = Color.parseColor("#67E8F9"),
                secondaryText = Color.parseColor("#22D3EE"),
                bezel = Color.parseColor("#06B6D4")
            )
            "seven_segment_led", "diver_submariner" -> FacePalette(
                accent = Color.parseColor("#10B981"),
                dialStart = Color.parseColor("#064E3B"),
                dialEnd = Color.parseColor("#021C16"),
                primaryText = Color.parseColor("#34D399"),
                secondaryText = Color.parseColor("#6EE7B7"),
                bezel = Color.parseColor("#10B981")
            )
            "synthwave_neon_skyline", "prism_neon_halo", "nebula_wave_flow" -> FacePalette(
                accent = Color.parseColor("#E879F9"),
                dialStart = Color.parseColor("#1E1035"),
                dialEnd = Color.parseColor("#080312"),
                primaryText = Color.parseColor("#F5D0FE"),
                secondaryText = Color.parseColor("#38BDF8"),
                bezel = Color.parseColor("#D946EF")
            )
            "sakura_midnight_blossom" -> FacePalette(
                accent = Color.parseColor("#F472B6"),
                dialStart = Color.parseColor("#18101C"),
                dialEnd = Color.parseColor("#07050A"),
                primaryText = Color.parseColor("#FDE68A"),
                secondaryText = Color.parseColor("#F472B6"),
                bezel = Color.parseColor("#EAB308")
            )
            "ivory_heritage_classic", "classic_dress", "bauhaus_modern", "swiss_typographic" -> FacePalette(
                accent = Color.parseColor("#1D4ED8"),
                dialStart = Color.parseColor("#FAF6EE"),
                dialEnd = Color.parseColor("#E8DEC8"),
                primaryText = Color.parseColor("#18181B"),
                secondaryText = Color.parseColor("#52525B"),
                bezel = Color.parseColor("#3F3F46")
            )
            "cobalt_sunburst_minimal", "aurora_glass", "orbital_earth_horizon", "pixel_alpine_night" -> FacePalette(
                accent = Color.parseColor("#38BDF8"),
                dialStart = Color.parseColor("#0F2D6B"),
                dialEnd = Color.parseColor("#040B1A"),
                primaryText = Color.WHITE,
                secondaryText = Color.parseColor("#7DD3FC"),
                bezel = Color.parseColor("#38BDF8")
            )
            "matrix_dot", "aviator_pilot", "celestial_moon", "lunar_eclipse_starfield", "steampunk_tourbillon" -> FacePalette(
                accent = Color.parseColor("#FBBF24"),
                dialStart = Color.parseColor("#1E293B"),
                dialEnd = Color.parseColor("#090D16"),
                primaryText = Color.parseColor("#FEF3C7"),
                secondaryText = Color.parseColor("#FBBF24"),
                bezel = Color.parseColor("#94A3B8")
            )
            else -> {
                val customAcc = parseColorSafe(customAccentHex, Color.parseColor("#38BDF8"))
                val customDial = parseColorSafe(customDialHex, if (darkSurface) Color.parseColor("#111827") else Color.WHITE)
                FacePalette(
                    accent = customAcc,
                    dialStart = customDial,
                    dialEnd = Color.parseColor("#090D16"),
                    primaryText = Color.WHITE,
                    secondaryText = customAcc,
                    bezel = customAcc
                )
            }
        }
    }

    private fun renderAnalogWatchFaceBitmap(
        sizePx: Int,
        faceId: String,
        palette: FacePalette
    ): Bitmap {
        val bitmap = Bitmap.createBitmap(sizePx, sizePx, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        val cx = sizePx / 2f
        val cy = sizePx / 2f
        val radius = sizePx / 2f - 6f

        // Radial dial gradient
        val dialPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            shader = RadialGradient(
                cx,
                cy,
                radius,
                intArrayOf(palette.dialStart, palette.dialEnd),
                floatArrayOf(0.15f, 1.0f),
                Shader.TileMode.CLAMP
            )
        }
        canvas.drawCircle(cx, cy, radius, dialPaint)

        // Outer metallic bezel & inner chapter ring
        canvas.drawCircle(
            cx,
            cy,
            radius,
            Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = palette.bezel
                style = Paint.Style.STROKE
                strokeWidth = sizePx * 0.028f
            }
        )
        canvas.drawCircle(
            cx,
            cy,
            radius * 0.87f,
            Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = palette.accent
                alpha = 95
                style = Paint.Style.STROKE
                strokeWidth = 1.6f
            }
        )

        // Chronograph sub-dials or skeleton gears
        if (faceId.contains("chrono") || faceId.contains("tachymeter") || faceId.contains("tourbillon") || faceId.contains("skeleton")) {
            val subPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = palette.accent
                alpha = 150
                style = Paint.Style.STROKE
                strokeWidth = 2.2f
            }
            val subR = radius * 0.19f
            canvas.drawCircle(cx - radius * 0.36f, cy, subR, subPaint)
            canvas.drawCircle(cx + radius * 0.36f, cy, subR, subPaint)
            canvas.drawCircle(cx, cy + radius * 0.36f, subR, subPaint)
        }

        // 60 minute ticks + numerals
        val useRomans = faceId.contains("roman") ||
            faceId.contains("gold") ||
            faceId.contains("tourbillon") ||
            faceId.contains("lunar")
        val romanLabels = arrayOf("XII", "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI")
        val arabicLabels = arrayOf("12", "1", "2", "3", "4", "5", "6", "7", "8", "9", "10", "11")
        val labels = if (useRomans) romanLabels else arabicLabels

        for (i in 0 until 60) {
            val a = (i / 60.0) * 2.0 * Math.PI - Math.PI / 2.0
            val isHour = i % 5 == 0
            val r1 = radius * (if (isHour) 0.80f else 0.84f)
            val r2 = radius * 0.90f
            canvas.drawLine(
                cx + cos(a).toFloat() * r1,
                cy + sin(a).toFloat() * r1,
                cx + cos(a).toFloat() * r2,
                cy + sin(a).toFloat() * r2,
                Paint(Paint.ANTI_ALIAS_FLAG).apply {
                    color = if (isHour) palette.accent else palette.primaryText
                    alpha = if (isHour) 255 else 110
                    strokeWidth = if (isHour) sizePx * 0.014f else sizePx * 0.006f
                    strokeCap = Paint.Cap.ROUND
                }
            )
        }

        val textPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = palette.primaryText
            textSize = radius * 0.165f
            textAlign = Paint.Align.CENTER
            typeface = Typeface.create(Typeface.DEFAULT, Typeface.BOLD)
        }
        for (h in 0 until 12) {
            val a = (h / 12.0) * 2.0 * Math.PI - Math.PI / 2.0
            val tx = cx + cos(a).toFloat() * radius * 0.67f
            val ty = cy + sin(a).toFloat() * radius * 0.67f + (textPaint.textSize * 0.35f)
            canvas.drawText(labels[h], tx, ty, textPaint)
        }

        val cal = Calendar.getInstance()
        val hour = cal.get(Calendar.HOUR)
        val minute = cal.get(Calendar.MINUTE)
        val hourAngle = ((hour + minute / 60.0) / 12.0) * 2.0 * Math.PI - Math.PI / 2.0
        val minAngle = (minute / 60.0) * 2.0 * Math.PI - Math.PI / 2.0

        // Tapered Hour Hand
        drawTaperedHand(
            canvas = canvas,
            cx = cx,
            cy = cy,
            angle = hourAngle,
            length = radius * 0.52f,
            tail = radius * 0.12f,
            baseWidth = sizePx * 0.042f,
            color = palette.primaryText
        )

        // Tapered Minute Hand
        drawTaperedHand(
            canvas = canvas,
            cx = cx,
            cy = cy,
            angle = minAngle,
            length = radius * 0.76f,
            tail = radius * 0.16f,
            baseWidth = sizePx * 0.030f,
            color = palette.accent
        )

        // Center Cap
        canvas.drawCircle(cx, cy, sizePx * 0.042f, Paint(Paint.ANTI_ALIAS_FLAG).apply { color = palette.accent })
        canvas.drawCircle(cx, cy, sizePx * 0.018f, Paint(Paint.ANTI_ALIAS_FLAG).apply { color = palette.dialEnd })
        return bitmap
    }

    private fun drawTaperedHand(
        canvas: Canvas,
        cx: Float,
        cy: Float,
        angle: Double,
        length: Float,
        tail: Float,
        baseWidth: Float,
        color: Int
    ) {
        val cosA = cos(angle).toFloat()
        val sinA = sin(angle).toFloat()
        val perpX = -sinA * (baseWidth / 2f)
        val perpY = cosA * (baseWidth / 2f)

        val path = Path().apply {
            moveTo(cx - cosA * tail - perpX * 0.6f, cy - sinA * tail - perpY * 0.6f)
            lineTo(cx - perpX, cy - perpY)
            lineTo(cx + cosA * length, cy + sinA * length)
            lineTo(cx + perpX, cy + perpY)
            lineTo(cx - cosA * tail + perpX * 0.6f, cy - sinA * tail + perpY * 0.6f)
            close()
        }
        canvas.drawPath(
            path,
            Paint(Paint.ANTI_ALIAS_FLAG).apply {
                this.color = color
                style = Paint.Style.FILL
            }
        )
    }

    private fun renderDigitalWatchFaceBitmap(
        widthPx: Int,
        heightPx: Int,
        faceId: String,
        faceName: String,
        use24Hour: Boolean,
        showDate: Boolean,
        palette: FacePalette
    ): Bitmap {
        val bitmap = Bitmap.createBitmap(widthPx, heightPx, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        val rect = RectF(6f, 6f, widthPx - 6f, heightPx - 6f)
        val cornerRadius = min(widthPx, heightPx) * 0.18f

        // Card gradient styled specifically to the selected digital face
        val bgPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            shader = LinearGradient(
                0f,
                0f,
                widthPx.toFloat(),
                heightPx.toFloat(),
                intArrayOf(palette.dialStart, palette.dialEnd),
                null,
                Shader.TileMode.CLAMP
            )
        }
        canvas.drawRoundRect(rect, cornerRadius, cornerRadius, bgPaint)

        // Glowing accent frame
        canvas.drawRoundRect(
            rect,
            cornerRadius,
            cornerRadius,
            Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = palette.accent
                style = Paint.Style.STROKE
                strokeWidth = 4f
            }
        )

        // Decorative face-specific accents
        if (faceId == "velocity_sport_slash") {
            val stripe = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = palette.accent
                alpha = 90
            }
            val path = Path().apply {
                moveTo(widthPx * 0.68f, 10f)
                lineTo(widthPx * 0.82f, 10f)
                lineTo(widthPx * 0.56f, heightPx - 10f)
                lineTo(widthPx * 0.42f, heightPx - 10f)
                close()
            }
            canvas.drawPath(path, stripe)
        } else if (faceId == "cyber_circuit_hud" || faceId == "tactical_telemetry_grid" || faceId == "mecha_armor_core") {
            val hudPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = palette.accent
                alpha = 90
                style = Paint.Style.STROKE
                strokeWidth = 2.5f
            }
            canvas.drawRoundRect(
                RectF(18f, 18f, widthPx - 18f, heightPx - 18f),
                cornerRadius * 0.7f,
                cornerRadius * 0.7f,
                hudPaint
            )
        }

        val cal = Calendar.getInstance()
        val timePattern = if (use24Hour) "HH:mm" else "h:mm"
        val periodPattern = if (use24Hour) "24H" else SimpleDateFormat("a", Locale.getDefault()).format(cal.time)
        val timeText = SimpleDateFormat(timePattern, Locale.getDefault()).format(cal.time)
        val dateText = SimpleDateFormat("EEE, MMM d", Locale.getDefault()).format(cal.time)

        val titlePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = palette.secondaryText
            textSize = (heightPx * 0.11f).coerceIn(18f, 34f)
            textAlign = Paint.Align.CENTER
            typeface = Typeface.create(Typeface.DEFAULT, Typeface.BOLD)
        }
        canvas.drawText(faceName, widthPx / 2f, heightPx * 0.24f, titlePaint)

        val isMono = faceId.contains("matrix") || faceId.contains("led") || faceId.contains("pixel") || faceId.contains("halftone")
        val isSerif = faceId.contains("gold") || faceId.contains("sovereign")
        val timeTypeface = when {
            isMono -> Typeface.create(Typeface.MONOSPACE, Typeface.BOLD)
            isSerif -> Typeface.create(Typeface.SERIF, Typeface.BOLD)
            else -> Typeface.create(Typeface.DEFAULT, Typeface.BOLD)
        }

        val timePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = palette.primaryText
            textSize = (min(widthPx * 0.28f, heightPx * 0.42f)).coerceIn(36f, 130f)
            textAlign = Paint.Align.CENTER
            typeface = timeTypeface
        }
        val baselineY = heightPx * 0.62f
        canvas.drawText("$timeText $periodPattern", widthPx / 2f, baselineY, timePaint)

        if (showDate) {
            val datePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = palette.secondaryText
                textSize = (heightPx * 0.115f).coerceIn(18f, 34f)
                textAlign = Paint.Align.CENTER
                typeface = Typeface.create(Typeface.DEFAULT, Typeface.NORMAL)
            }
            canvas.drawText(dateText, widthPx / 2f, heightPx * 0.84f, datePaint)
        }

        return bitmap
    }

    private fun parseColorSafe(hex: String, fallback: Int): Int {
        return try {
            Color.parseColor(hex)
        } catch (_: Exception) {
            fallback
        }
    }
}