package com.talktime.talktime

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.net.Uri
import android.util.TypedValue
import android.view.View
import android.widget.RemoteViews
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Locale
import kotlin.math.cos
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

        val smallIds = manager.getAppWidgetIds(ComponentName(context, TalkTimeSmallWidgetProvider::class.java))
        for (id in smallIds) {
            updateWidget(context, manager, id, R.layout.talktime_widget_small, WidgetSize.SMALL)
        }

        val mediumIds = manager.getAppWidgetIds(ComponentName(context, TalkTimeMediumWidgetProvider::class.java))
        for (id in mediumIds) {
            updateWidget(context, manager, id, R.layout.talktime_widget_medium, WidgetSize.MEDIUM)
        }

        val largeIds = manager.getAppWidgetIds(ComponentName(context, TalkTimeLargeWidgetProvider::class.java))
        for (id in largeIds) {
            updateWidget(context, manager, id, R.layout.talktime_widget_large, WidgetSize.LARGE)
        }
    }

    fun updateWidget(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        layoutResId: Int,
        size: WidgetSize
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
        val nextAnnouncement = prefs.getString("next_announcement_text", "Active") ?: "Active"
        val speakLabel = prefs.getString("speak_button_label", "Speak Time Now") ?: "Speak Time Now"

        val palette = resolveFacePalette(
            faceId = faceId,
            customAccentHex = accentHex,
            customDialHex = dialHex,
            darkSurface = darkSurface
        )

        val views = RemoteViews(context.packageName, layoutResId)
        views.setInt(
            R.id.widget_root_container,
            "setBackgroundResource",
            if (darkSurface) R.drawable.widget_bg_dark else R.drawable.widget_bg_light
        )

        views.setTextViewText(R.id.widget_face_title, faceName)
        views.setTextColor(R.id.widget_face_title, palette.accentColor)

        val timePattern = if (use24Hour) "HH:mm" else "h:mm a"
        views.setCharSequence(R.id.widget_text_clock, "setFormat12Hour", timePattern)
        views.setCharSequence(R.id.widget_text_clock, "setFormat24Hour", timePattern)
        views.setTextColor(R.id.widget_text_clock, palette.digitColor)

        val formattedDate = SimpleDateFormat("EEE, MMM d", Locale.getDefault()).format(Calendar.getInstance().time)
        views.setTextViewText(R.id.widget_date_text, formattedDate)
        views.setTextColor(R.id.widget_date_text, palette.secondaryTextColor)

        if (isAnalog) {
            val dialSizePx = when (size) {
                WidgetSize.SMALL -> 240
                WidgetSize.MEDIUM -> 240
                WidgetSize.LARGE -> 380
            }
            val dialBitmap = renderAnalogDialBitmap(
                sizePx = dialSizePx,
                faceId = faceId,
                accentColor = palette.accentColor,
                dialColor = palette.dialColor
            )
            views.setImageViewBitmap(R.id.widget_analog_dial_image, dialBitmap)
            views.setViewVisibility(R.id.widget_analog_dial_image, View.VISIBLE)

            when (size) {
                WidgetSize.SMALL -> {
                    views.setViewVisibility(R.id.widget_face_title, View.GONE)
                    views.setViewVisibility(R.id.widget_text_clock, View.GONE)
                    views.setViewVisibility(R.id.widget_date_text, View.GONE)
                }
                WidgetSize.MEDIUM -> {
                    views.setViewVisibility(R.id.widget_face_title, View.VISIBLE)
                    views.setViewVisibility(R.id.widget_text_clock, View.GONE)
                    views.setViewVisibility(R.id.widget_date_text, if (showDate) View.VISIBLE else View.GONE)
                }
                WidgetSize.LARGE -> {
                    views.setViewVisibility(R.id.widget_face_title, View.VISIBLE)
                    views.setViewVisibility(R.id.widget_text_clock, View.GONE)
                    views.setViewVisibility(R.id.widget_date_text, if (showDate) View.VISIBLE else View.GONE)
                }
            }
        } else {
            views.setViewVisibility(R.id.widget_analog_dial_image, View.GONE)
            views.setViewVisibility(R.id.widget_face_title, View.VISIBLE)
            views.setViewVisibility(R.id.widget_text_clock, View.VISIBLE)
            views.setViewVisibility(R.id.widget_date_text, if (showDate) View.VISIBLE else View.GONE)

            if (size == WidgetSize.LARGE) {
                views.setTextViewTextSize(R.id.widget_text_clock, TypedValue.COMPLEX_UNIT_SP, 48f)
            }
        }

        if (size == WidgetSize.LARGE) {
            views.setTextViewText(R.id.widget_next_announcement, nextAnnouncement)
            views.setTextColor(R.id.widget_next_announcement, palette.secondaryTextColor)
            views.setTextViewText(R.id.widget_speak_btn, speakLabel)
        }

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

    private data class WidgetFacePalette(
        val accentColor: Int,
        val dialColor: Int,
        val digitColor: Int,
        val secondaryTextColor: Int
    )

    private fun resolveFacePalette(
        faceId: String,
        customAccentHex: String,
        customDialHex: String,
        darkSurface: Boolean
    ): WidgetFacePalette {
        val defaultPrimary = if (darkSurface) Color.parseColor("#F8FAFC") else Color.parseColor("#0F172A")
        val defaultSecondary = if (darkSurface) Color.parseColor("#94A3B8") else Color.parseColor("#475569")

        return when (faceId) {
            "obsidian_gold_chrono", "imperial_gold", "sovereign_gold_ribbon" -> WidgetFacePalette(
                accentColor = Color.parseColor("#D4AF37"),
                dialColor = Color.parseColor("#0A0A0C"),
                digitColor = Color.parseColor("#F3E5AB"),
                secondaryTextColor = Color.parseColor("#D4AF37")
            )
            "crimson_telemetry_sport", "velocity_sport_slash", "carbon_fiber_racing" -> WidgetFacePalette(
                accentColor = Color.parseColor("#EF4444"),
                dialColor = Color.parseColor("#111317"),
                digitColor = defaultPrimary,
                secondaryTextColor = defaultSecondary
            )
            "cyber_circuit_hud", "cyber_neon", "mecha_armor_core", "tactical_telemetry_grid" -> WidgetFacePalette(
                accentColor = Color.parseColor("#22D3EE"),
                dialColor = Color.parseColor("#050B14"),
                digitColor = Color.parseColor("#67E8F9"),
                secondaryTextColor = Color.parseColor("#22D3EE")
            )
            "seven_segment_led", "diver_submariner" -> WidgetFacePalette(
                accentColor = Color.parseColor("#10B981"),
                dialColor = Color.parseColor("#042F2E"),
                digitColor = Color.parseColor("#34D399"),
                secondaryTextColor = defaultSecondary
            )
            "synthwave_neon_skyline", "prism_neon_halo", "nebula_wave_flow" -> WidgetFacePalette(
                accentColor = Color.parseColor("#E879F9"),
                dialColor = Color.parseColor("#0D041C"),
                digitColor = Color.parseColor("#F5D0FE"),
                secondaryTextColor = Color.parseColor("#38BDF8")
            )
            "sakura_midnight_blossom" -> WidgetFacePalette(
                accentColor = Color.parseColor("#F472B6"),
                dialColor = Color.parseColor("#09070C"),
                digitColor = Color.parseColor("#FDE68A"),
                secondaryTextColor = Color.parseColor("#F472B6")
            )
            "ivory_heritage_classic" -> WidgetFacePalette(
                accentColor = Color.parseColor("#B45309"),
                dialColor = Color.parseColor("#F3EBDD"),
                digitColor = Color.parseColor("#18181B"),
                secondaryTextColor = Color.parseColor("#52525B")
            )
            "cobalt_sunburst_minimal" -> WidgetFacePalette(
                accentColor = Color.parseColor("#38BDF8"),
                dialColor = Color.parseColor("#0A2558"),
                digitColor = Color.WHITE,
                secondaryTextColor = Color.parseColor("#7DD3FC")
            )
            else -> WidgetFacePalette(
                accentColor = parseColorSafe(customAccentHex, Color.parseColor("#38BDF8")),
                dialColor = parseColorSafe(customDialHex, Color.parseColor("#111827")),
                digitColor = defaultPrimary,
                secondaryTextColor = defaultSecondary
            )
        }
    }

    private fun renderAnalogDialBitmap(
        sizePx: Int,
        faceId: String,
        accentColor: Int,
        dialColor: Int
    ): Bitmap {
        val bitmap = Bitmap.createBitmap(sizePx, sizePx, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        val cx = sizePx / 2f
        val cy = sizePx / 2f
        val radius = sizePx / 2f - 8f
        val isLightDial = faceId == "ivory_heritage_classic"
        val markerTextColor = if (isLightDial) Color.parseColor("#18181B") else Color.WHITE

        // Dial background
        canvas.drawCircle(
            cx,
            cy,
            radius,
            Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = dialColor
                style = Paint.Style.FILL
            }
        )

        // Outer bezel
        canvas.drawCircle(
            cx,
            cy,
            radius,
            Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = accentColor
                style = Paint.Style.STROKE
                strokeWidth = sizePx * 0.025f
            }
        )

        // Face-specific sub-dial rings for chronograph / skeleton faces
        if (faceId.contains("chrono") || faceId.contains("tachymeter") || faceId.contains("tourbillon") || faceId.contains("skeleton")) {
            val subPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = accentColor
                alpha = 140
                style = Paint.Style.STROKE
                strokeWidth = 2.5f
            }
            val subR = radius * 0.18f
            canvas.drawCircle(cx - radius * 0.36f, cy, subR, subPaint)
            canvas.drawCircle(cx + radius * 0.36f, cy, subR, subPaint)
            canvas.drawCircle(cx, cy + radius * 0.36f, subR, subPaint)
        }

        val useRomans = faceId.contains("roman") ||
            faceId.contains("gold") ||
            faceId.contains("tourbillon") ||
            faceId.contains("lunar")

        val romanLabels = arrayOf("XII", "", "", "III", "", "", "VI", "", "", "IX", "", "")
        val arabicLabels = arrayOf("12", "", "", "3", "", "", "6", "", "", "9", "", "")
        val labels = if (useRomans) romanLabels else arabicLabels

        val textPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = markerTextColor
            textSize = radius * 0.22f
            textAlign = Paint.Align.CENTER
            isFakeBoldText = true
        }

        for (i in 0 until 12) {
            val angle = (i / 12.0) * 2.0 * Math.PI - Math.PI / 2.0
            val label = labels[i]
            if (label.isNotEmpty()) {
                val tx = cx + cos(angle).toFloat() * radius * 0.70f
                val ty = cy + sin(angle).toFloat() * radius * 0.70f + (textPaint.textSize * 0.35f)
                canvas.drawText(label, tx, ty, textPaint)
            } else {
                val tickPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                    color = accentColor
                    strokeWidth = sizePx * 0.015f
                    strokeCap = Paint.Cap.ROUND
                }
                canvas.drawLine(
                    cx + cos(angle).toFloat() * radius * 0.78f,
                    cy + sin(angle).toFloat() * radius * 0.78f,
                    cx + cos(angle).toFloat() * radius * 0.90f,
                    cy + sin(angle).toFloat() * radius * 0.90f,
                    tickPaint
                )
            }
        }

        val cal = Calendar.getInstance()
        val hour = cal.get(Calendar.HOUR)
        val minute = cal.get(Calendar.MINUTE)

        val hourAngle = ((hour + minute / 60.0) / 12.0) * 2.0 * Math.PI - Math.PI / 2.0
        val minAngle = (minute / 60.0) * 2.0 * Math.PI - Math.PI / 2.0

        // Hour hand
        canvas.drawLine(
            cx,
            cy,
            cx + cos(hourAngle).toFloat() * radius * 0.52f,
            cy + sin(hourAngle).toFloat() * radius * 0.52f,
            Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = markerTextColor
                strokeWidth = sizePx * 0.036f
                strokeCap = Paint.Cap.ROUND
            }
        )

        // Minute hand
        canvas.drawLine(
            cx,
            cy,
            cx + cos(minAngle).toFloat() * radius * 0.76f,
            cy + sin(minAngle).toFloat() * radius * 0.76f,
            Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = accentColor
                strokeWidth = sizePx * 0.025f
                strokeCap = Paint.Cap.ROUND
            }
        )

        // Center pinion
        canvas.drawCircle(
            cx,
            cy,
            sizePx * 0.038f,
            Paint(Paint.ANTI_ALIAS_FLAG).apply { color = accentColor }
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