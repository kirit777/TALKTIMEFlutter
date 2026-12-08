package com.talktime.talktime

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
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
import android.util.TypedValue
import android.view.View
import android.widget.RemoteViews
import java.io.File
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

        WidgetMinuteTickReceiver.scheduleNextMinuteTick(context)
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
        val exportedPngPath = prefs.getString("widget_face_png_path", "") ?: ""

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

        val exportedTemplate: Bitmap? = loadExportedTemplateBitmap(exportedPngPath)
        val formattedDate = SimpleDateFormat("EEE, MMM d", Locale.getDefault()).format(Calendar.getInstance().time)

        if (isAnalog) {
            // Analog Face: use exact Flutter-rendered dial PNG + live moving hands
            views.setViewVisibility(R.id.widget_digital_overlay, View.GONE)
            val dialPx = min(targetW, targetH)
            val dialBitmap = renderAnalogWithLiveHands(
                sizePx = dialPx,
                faceId = faceId,
                palette = palette,
                flutterDialTemplate = exportedTemplate
            )
            views.setImageViewBitmap(R.id.widget_face_bitmap, dialBitmap)

            if (size == WidgetSize.LARGE) {
                views.setTextViewText(R.id.widget_date_text, formattedDate)
                views.setViewVisibility(R.id.widget_date_text, if (showDate) View.VISIBLE else View.GONE)
                views.setTextViewText(R.id.widget_speak_btn, speakLabel)
            }
        } else {
            // Digital Face: exact Flutter-rendered digital face card + live OS TextClock overlay
            views.setViewVisibility(R.id.widget_digital_overlay, View.VISIBLE)
            val cardBitmap = exportedTemplate ?: renderDigitalBackdropFallback(
                widthPx = targetW,
                heightPx = targetH,
                faceId = faceId,
                palette = palette
            )
            views.setImageViewBitmap(R.id.widget_face_bitmap, cardBitmap)

            val clockPattern = when {
                use24Hour -> "HH:mm"
                size == WidgetSize.SMALL -> "h:mm"
                else -> "h:mm a"
            }
            views.setCharSequence(R.id.widget_text_clock, "setFormat12Hour", clockPattern)
            views.setCharSequence(R.id.widget_text_clock, "setFormat24Hour", clockPattern)
            views.setTextColor(R.id.widget_text_clock, palette.primaryText)

            val clockSp = when (size) {
                WidgetSize.SMALL -> (min(effectiveWidthDp, effectiveHeightDp) * 0.21f).coerceIn(22f, 40f)
                WidgetSize.MEDIUM -> (min(effectiveWidthDp, effectiveHeightDp) * 0.22f).coerceIn(24f, 42f)
                WidgetSize.LARGE -> (min(effectiveWidthDp, effectiveHeightDp) * 0.20f).coerceIn(32f, 54f)
            }
            views.setTextViewTextSize(R.id.widget_text_clock, TypedValue.COMPLEX_UNIT_SP, clockSp)

            if (size != WidgetSize.SMALL) {
                views.setTextViewText(R.id.widget_face_title, faceName)
                views.setTextColor(R.id.widget_face_title, palette.secondaryText)
            }

            views.setTextViewText(R.id.widget_date_text, formattedDate)
            views.setTextColor(R.id.widget_date_text, palette.secondaryText)
            views.setViewVisibility(R.id.widget_date_text, if (showDate) View.VISIBLE else View.GONE)

            if (size == WidgetSize.LARGE) {
                views.setTextViewText(R.id.widget_speak_btn, speakLabel)
            }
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

    private fun loadExportedTemplateBitmap(path: String): Bitmap? {
        if (path.isEmpty()) return null
        return try {
            val file = File(path)
            if (file.exists() && file.length() > 0L) {
                BitmapFactory.decodeFile(file.absolutePath)
            } else {
                null
            }
        } catch (_: Exception) {
            null
        }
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
            "ivory_heritage_classic" -> FacePalette(
                accent = Color.parseColor("#B45309"),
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

    private fun renderAnalogWithLiveHands(
        sizePx: Int,
        faceId: String,
        palette: FacePalette,
        flutterDialTemplate: Bitmap?
    ): Bitmap {
        val bitmap = Bitmap.createBitmap(sizePx, sizePx, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        val cx = sizePx / 2f
        val cy = sizePx / 2f
        val radius = sizePx / 2f - 6f

        if (flutterDialTemplate != null) {
            val destRect = RectF(0f, 0f, sizePx.toFloat(), sizePx.toFloat())
            canvas.drawBitmap(
                flutterDialTemplate,
                null,
                destRect,
                Paint(Paint.ANTI_ALIAS_FLAG or Paint.FILTER_BITMAP_FLAG)
            )
        } else {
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
        }

        val cal = Calendar.getInstance()
        val hour = cal.get(Calendar.HOUR)
        val minute = cal.get(Calendar.MINUTE)
        val hourAngle = ((hour + minute / 60.0) / 12.0) * 2.0 * Math.PI - Math.PI / 2.0
        val minAngle = (minute / 60.0) * 2.0 * Math.PI - Math.PI / 2.0

        val isNordicRegulator = faceId == "nordic_regulator"
        if (isNordicRegulator) {
            val hourCenterY = cy - radius * 0.36f
            val hourSubR = radius * 0.25f
            drawTaperedHand(
                canvas = canvas,
                cx = cx,
                cy = hourCenterY,
                angle = hourAngle,
                length = hourSubR * 0.78f,
                tail = hourSubR * 0.15f,
                baseWidth = sizePx * 0.028f,
                color = palette.primaryText
            )
        } else {
            drawTaperedHand(
                canvas = canvas,
                cx = cx,
                cy = cy,
                angle = hourAngle,
                length = radius * 0.50f,
                tail = radius * 0.12f,
                baseWidth = sizePx * 0.042f,
                color = palette.primaryText
            )
        }

        drawTaperedHand(
            canvas = canvas,
            cx = cx,
            cy = cy,
            angle = minAngle,
            length = radius * 0.74f,
            tail = radius * 0.15f,
            baseWidth = sizePx * 0.030f,
            color = palette.accent
        )

        canvas.drawCircle(cx, cy, sizePx * 0.040f, Paint(Paint.ANTI_ALIAS_FLAG).apply { color = palette.accent })
        canvas.drawCircle(cx, cy, sizePx * 0.016f, Paint(Paint.ANTI_ALIAS_FLAG).apply { color = palette.dialEnd })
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

    private fun renderDigitalBackdropFallback(
        widthPx: Int,
        heightPx: Int,
        faceId: String,
        palette: FacePalette
    ): Bitmap {
        val bitmap = Bitmap.createBitmap(widthPx, heightPx, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        val rect = RectF(6f, 6f, widthPx - 6f, heightPx - 6f)
        val cornerRadius = min(widthPx, heightPx) * 0.18f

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