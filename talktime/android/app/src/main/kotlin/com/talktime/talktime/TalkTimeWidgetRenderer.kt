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
import org.json.JSONArray
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Locale
import java.util.TimeZone
import kotlin.math.abs
import kotlin.math.cos
import kotlin.math.min
import kotlin.math.sin

object TalkTimeWidgetRenderer {
    private const val HOME_WIDGET_PREFS = "HomeWidgetPreferences"
    private const val MAX_WIDGET_BITMAP_PX = 240

    enum class WidgetSize {
        SMALL,
        MEDIUM,
        LARGE
    }

    fun updateAllWidgets(context: Context) {
        try {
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

            val worldIds = manager.getAppWidgetIds(
                ComponentName(context, TalkTimeWorldClockWidgetProvider::class.java)
            )
            for (id in worldIds) {
                updateWorldClockWidget(
                    context = context,
                    appWidgetManager = manager,
                    appWidgetId = id,
                    options = manager.getAppWidgetOptions(id)
                )
            }

            WidgetMinuteTickReceiver.scheduleNextMinuteTick(context)
        } catch (_: Throwable) {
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
        try {
            val prefs = context.getSharedPreferences(HOME_WIDGET_PREFS, Context.MODE_PRIVATE)
            val faceId = prefs.getString("active_watch_face_id", "classic_dress") ?: "classic_dress"
            val isAnalog = prefs.getBoolean("is_analog_face", true)
            val customAccentHex = prefs.getString("accent_color_hex", "") ?: ""
            val customDialHex = prefs.getString("dial_color_hex", "") ?: ""
            val use24Hour = prefs.getBoolean("use_24_hour", false)
            val showDate = prefs.getBoolean("show_date", true)
            val appIsDark = prefs.getBoolean("app_is_dark_theme", true)
            val transparentBg = prefs.getBoolean("transparent_background", true)
            val speakLabel = prefs.getString("speak_button_label", "Speak Time Now") ?: "Speak Time Now"

            val density = context.resources.displayMetrics.density
            val defaultWidthDp = when (size) {
                WidgetSize.SMALL -> 130
                WidgetSize.MEDIUM -> 240
                WidgetSize.LARGE -> 240
            }
            val defaultHeightDp = when (size) {
                WidgetSize.SMALL -> 130
                WidgetSize.MEDIUM -> 130
                WidgetSize.LARGE -> 240
            }

            val minWidthDp = options?.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, defaultWidthDp)
                ?.takeIf { it > 0 } ?: defaultWidthDp
            val minHeightDp = options?.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT, defaultHeightDp)
                ?.takeIf { it > 0 } ?: defaultHeightDp

            val effectiveWidthDp = if (size == WidgetSize.MEDIUM) (minWidthDp - 88).coerceAtLeast(100) else minWidthDp
            val effectiveHeightDp = if (size == WidgetSize.LARGE) (minHeightDp - 72).coerceAtLeast(120) else minHeightDp

            val targetW = (effectiveWidthDp * density).toInt().coerceIn(140, MAX_WIDGET_BITMAP_PX)
            val targetH = (effectiveHeightDp * density).toInt().coerceIn(140, MAX_WIDGET_BITMAP_PX)
            val canvasPx = min(targetW, targetH)

            val views = RemoteViews(context.packageName, layoutResId)
            val bgRes = when {
                transparentBg -> R.drawable.widget_bg_transparent
                appIsDark -> R.drawable.widget_bg_dark
                else -> R.drawable.widget_bg_light
            }
            views.setInt(R.id.widget_root_container, "setBackgroundResource", bgRes)

            val finalBitmap: Bitmap = if (isAnalog) {
                renderAnalogFace(
                    sizePx = canvasPx,
                    faceId = faceId,
                    customAccentHex = customAccentHex,
                    customDialHex = customDialHex
                )
            } else {
                renderDigitalFace(
                    sizePx = canvasPx,
                    faceId = faceId,
                    use24Hour = use24Hour,
                    customAccentHex = customAccentHex,
                    customDialHex = customDialHex
                )
            }

            views.setImageViewBitmap(R.id.widget_face_bitmap, finalBitmap)

            if (size == WidgetSize.LARGE) {
                val formattedDate = SimpleDateFormat("EEEE, MMM d", Locale.getDefault()).format(Calendar.getInstance().time)
                views.setTextViewText(R.id.widget_date_text, formattedDate)
                views.setTextColor(
                    R.id.widget_date_text,
                    if (appIsDark || transparentBg) Color.parseColor("#F8FAFC") else Color.parseColor("#0F172A")
                )
                views.setViewVisibility(R.id.widget_date_text, if (showDate) View.VISIBLE else View.GONE)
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
        } catch (_: Throwable) {
        }
    }

    // ==================== 40 ANALOG WATCH FACES RENDERER ====================

    private data class AnalogSpec(
        val dialFill: Int,
        val bezelColor: Int,
        val tickColor: Int,
        val hourColor: Int,
        val minuteColor: Int,
        val secondColor: Int,
        val isSquircle: Boolean = false,
        val useRomans: Boolean = false,
        val showNumbers: Boolean = false,
        val hasChronoSubDials: Boolean = false,
        val hasGears: Boolean = false,
        val hasSakura: Boolean = false,
        val hasMoon: Boolean = false,
        val hasSunset: Boolean = false,
        val hasPetals: Boolean = false,
        val hasStars: Boolean = false,
        val bezelWidthFactor: Float = 0.028f
    )

    private fun analogSpecFor(faceId: String): AnalogSpec {
        return when (faceId) {
            "bauhaus_modern" -> AnalogSpec(
                dialFill = Color.parseColor("#0F172A"),
                bezelColor = Color.parseColor("#38BDF8"),
                tickColor = Color.WHITE,
                hourColor = Color.WHITE,
                minuteColor = Color.parseColor("#38BDF8"),
                secondColor = Color.parseColor("#F43F5E")
            )
            "roman_heritage" -> AnalogSpec(
                dialFill = Color.parseColor("#1E293B"),
                bezelColor = Color.parseColor("#CBD5E1"),
                tickColor = Color.parseColor("#F8FAFC"),
                hourColor = Color.WHITE,
                minuteColor = Color.parseColor("#38BDF8"),
                secondColor = Color.parseColor("#F59E0B"),
                useRomans = true,
                showNumbers = true
            )
            "aviator_pilot" -> AnalogSpec(
                dialFill = Color.parseColor("#0B1120"),
                bezelColor = Color.parseColor("#94A3B8"),
                tickColor = Color.parseColor("#FBBF24"),
                hourColor = Color.WHITE,
                minuteColor = Color.parseColor("#38BDF8"),
                secondColor = Color.parseColor("#FBBF24"),
                showNumbers = true
            )
            "diver_submariner" -> AnalogSpec(
                dialFill = Color.parseColor("#042F2E"),
                bezelColor = Color.parseColor("#14B8A6"),
                tickColor = Color.parseColor("#5EEAD4"),
                hourColor = Color.WHITE,
                minuteColor = Color.parseColor("#5EEAD4"),
                secondColor = Color.parseColor("#F97316"),
                bezelWidthFactor = 0.048f
            )
            "skeleton_gear" -> AnalogSpec(
                dialFill = Color.parseColor("#111827"),
                bezelColor = Color.parseColor("#60A5FA"),
                tickColor = Color.parseColor("#93C5FD"),
                hourColor = Color.WHITE,
                minuteColor = Color.parseColor("#38BDF8"),
                secondColor = Color.parseColor("#F43F5E"),
                hasGears = true
            )
            "celestial_moon" -> AnalogSpec(
                dialFill = Color.parseColor("#090D16"),
                bezelColor = Color.parseColor("#FBBF24"),
                tickColor = Color.parseColor("#FDE68A"),
                hourColor = Color.parseColor("#FDE68A"),
                minuteColor = Color.WHITE,
                secondColor = Color.parseColor("#60A5FA"),
                hasStars = true
            )
            "racing_tachymeter" -> AnalogSpec(
                dialFill = Color.parseColor("#18181B"),
                bezelColor = Color.parseColor("#EF4444"),
                tickColor = Color.WHITE,
                hourColor = Color.WHITE,
                minuteColor = Color.parseColor("#EF4444"),
                secondColor = Color.parseColor("#FBBF24"),
                hasChronoSubDials = true,
                bezelWidthFactor = 0.042f
            )
            "art_deco_sunburst" -> AnalogSpec(
                dialFill = Color.parseColor("#1C1917"),
                bezelColor = Color.parseColor("#D4AF37"),
                tickColor = Color.parseColor("#FDE68A"),
                hourColor = Color.parseColor("#FDE68A"),
                minuteColor = Color.parseColor("#D4AF37"),
                secondColor = Color.WHITE,
                showNumbers = true
            )
            "nordic_regulator" -> AnalogSpec(
                dialFill = Color.parseColor("#0F172A"),
                bezelColor = Color.parseColor("#38BDF8"),
                tickColor = Color.parseColor("#E2E8F0"),
                hourColor = Color.WHITE,
                minuteColor = Color.parseColor("#38BDF8"),
                secondColor = Color.parseColor("#F43F5E")
            )
            "obsidian_gold_chrono" -> AnalogSpec(
                dialFill = Color.parseColor("#0A0A0C"),
                bezelColor = Color.parseColor("#D4AF37"),
                tickColor = Color.parseColor("#D4AF37"),
                hourColor = Color.parseColor("#FDE68A"),
                minuteColor = Color.parseColor("#D4AF37"),
                secondColor = Color.WHITE,
                useRomans = true,
                showNumbers = true,
                hasChronoSubDials = true
            )
            "crimson_telemetry_sport" -> AnalogSpec(
                dialFill = Color.parseColor("#111317"),
                bezelColor = Color.parseColor("#DC2626"),
                tickColor = Color.WHITE,
                hourColor = Color.WHITE,
                minuteColor = Color.WHITE,
                secondColor = Color.parseColor("#DC2626"),
                showNumbers = true,
                hasChronoSubDials = true,
                bezelWidthFactor = 0.044f
            )
            "sakura_midnight_blossom" -> AnalogSpec(
                dialFill = Color.parseColor("#09070C"),
                bezelColor = Color.parseColor("#EAB308"),
                tickColor = Color.parseColor("#EAB308"),
                hourColor = Color.parseColor("#FDE68A"),
                minuteColor = Color.parseColor("#EAB308"),
                secondColor = Color.parseColor("#F472B6"),
                hasSakura = true
            )
            "steampunk_tourbillon" -> AnalogSpec(
                dialFill = Color.parseColor("#0C0A09"),
                bezelColor = Color.parseColor("#D97706"),
                tickColor = Color.parseColor("#FDE68A"),
                hourColor = Color.parseColor("#FBBF24"),
                minuteColor = Color.WHITE,
                secondColor = Color.parseColor("#EF4444"),
                useRomans = true,
                showNumbers = true,
                hasGears = true
            )
            "cobalt_sunburst_minimal" -> AnalogSpec(
                dialFill = Color.parseColor("#0A2558"),
                bezelColor = Color.parseColor("#38BDF8"),
                tickColor = Color.parseColor("#38BDF8"),
                hourColor = Color.WHITE,
                minuteColor = Color.WHITE,
                secondColor = Color.parseColor("#38BDF8")
            )
            "lunar_eclipse_starfield" -> AnalogSpec(
                dialFill = Color.parseColor("#070B19"),
                bezelColor = Color.parseColor("#475569"),
                tickColor = Color.parseColor("#E2E8F0"),
                hourColor = Color.parseColor("#FDE68A"),
                minuteColor = Color.WHITE,
                secondColor = Color.parseColor("#E2E8F0"),
                useRomans = true,
                showNumbers = true,
                hasMoon = true,
                hasStars = true
            )
            "sunset_peak_silhouette" -> AnalogSpec(
                dialFill = Color.parseColor("#7C2D12"),
                bezelColor = Color.parseColor("#FBBF24"),
                tickColor = Color.WHITE,
                hourColor = Color.parseColor("#FBBF24"),
                minuteColor = Color.WHITE,
                secondColor = Color.parseColor("#F97316"),
                showNumbers = true,
                hasSunset = true
            )
            "ivory_heritage_classic" -> AnalogSpec(
                dialFill = Color.parseColor("#F3EBDD"),
                bezelColor = Color.parseColor("#27272A"),
                tickColor = Color.parseColor("#18181B"),
                hourColor = Color.parseColor("#18181B"),
                minuteColor = Color.parseColor("#18181B"),
                secondColor = Color.parseColor("#B45309"),
                showNumbers = true
            )
            "prism_neon_halo" -> AnalogSpec(
                dialFill = Color.parseColor("#06060A"),
                bezelColor = Color.parseColor("#D946EF"),
                tickColor = Color.parseColor("#22D3EE"),
                hourColor = Color.WHITE,
                minuteColor = Color.WHITE,
                secondColor = Color.parseColor("#EC4899"),
                showNumbers = true,
                bezelWidthFactor = 0.045f
            )
            "carbon_fiber_racing" -> AnalogSpec(
                dialFill = Color.parseColor("#171717"),
                bezelColor = Color.parseColor("#EF4444"),
                tickColor = Color.WHITE,
                hourColor = Color.WHITE,
                minuteColor = Color.WHITE,
                secondColor = Color.parseColor("#EF4444"),
                showNumbers = true,
                bezelWidthFactor = 0.044f
            )
            // Studio Collection 20 Analog Faces
            "coral_chrono_ring" -> AnalogSpec(
                dialFill = Color.parseColor("#0A0B0F"),
                bezelColor = Color.parseColor("#F43F5E"),
                tickColor = Color.parseColor("#FB7185"),
                hourColor = Color.WHITE,
                minuteColor = Color.WHITE,
                secondColor = Color.parseColor("#F43F5E"),
                hasChronoSubDials = true
            )
            "midnight_silver_dial" -> AnalogSpec(
                dialFill = Color.parseColor("#0B152C"),
                bezelColor = Color.parseColor("#64748B"),
                tickColor = Color.parseColor("#E2E8F0"),
                hourColor = Color.WHITE,
                minuteColor = Color.parseColor("#CBD5E1"),
                secondColor = Color.parseColor("#38BDF8")
            )
            "cobalt_squircle_classic" -> AnalogSpec(
                dialFill = Color.parseColor("#1E3A8A"),
                bezelColor = Color.parseColor("#60A5FA"),
                tickColor = Color.WHITE,
                hourColor = Color.WHITE,
                minuteColor = Color.WHITE,
                secondColor = Color.parseColor("#FBBF24"),
                isSquircle = true
            )
            "copper_ivory_dress" -> AnalogSpec(
                dialFill = Color.parseColor("#FDF6EC"),
                bezelColor = Color.parseColor("#D97706"),
                tickColor = Color.parseColor("#B45309"),
                hourColor = Color.parseColor("#78350F"),
                minuteColor = Color.parseColor("#B45309"),
                secondColor = Color.parseColor("#DC2626")
            )
            "teal_constellation" -> AnalogSpec(
                dialFill = Color.parseColor("#06242C"),
                bezelColor = Color.parseColor("#14B8A6"),
                tickColor = Color.parseColor("#5EEAD4"),
                hourColor = Color.WHITE,
                minuteColor = Color.parseColor("#2DD4BF"),
                secondColor = Color.parseColor("#FBBF24"),
                hasStars = true
            )
            "obsidian_gold_squircle" -> AnalogSpec(
                dialFill = Color.parseColor("#0C0C0E"),
                bezelColor = Color.parseColor("#D4AF37"),
                tickColor = Color.parseColor("#FDE68A"),
                hourColor = Color.parseColor("#FDE68A"),
                minuteColor = Color.parseColor("#D4AF37"),
                secondColor = Color.WHITE,
                isSquircle = true
            )
            "pure_alabaster_minimal" -> AnalogSpec(
                dialFill = Color.parseColor("#FAFAFA"),
                bezelColor = Color.parseColor("#D4D4D8"),
                tickColor = Color.parseColor("#27272A"),
                hourColor = Color.parseColor("#18181B"),
                minuteColor = Color.parseColor("#3F3F46"),
                secondColor = Color.parseColor("#EF4444")
            )
            "monochrome_petal_art" -> AnalogSpec(
                dialFill = Color.WHITE,
                bezelColor = Color.parseColor("#18181B"),
                tickColor = Color.parseColor("#18181B"),
                hourColor = Color.parseColor("#09090B"),
                minuteColor = Color.parseColor("#09090B"),
                secondColor = Color.parseColor("#EF4444"),
                hasPetals = true
            )
            "deep_ocean_gold" -> AnalogSpec(
                dialFill = Color.parseColor("#0A1D42"),
                bezelColor = Color.parseColor("#D4AF37"),
                tickColor = Color.parseColor("#FDE68A"),
                hourColor = Color.parseColor("#FDE68A"),
                minuteColor = Color.WHITE,
                secondColor = Color.parseColor("#F59E0B")
            )
            "emerald_forest_squircle" -> AnalogSpec(
                dialFill = Color.parseColor("#052E16"),
                bezelColor = Color.parseColor("#10B981"),
                tickColor = Color.parseColor("#6EE7B7"),
                hourColor = Color.WHITE,
                minuteColor = Color.parseColor("#34D399"),
                secondColor = Color.parseColor("#FBBF24"),
                isSquircle = true
            )
            "champagne_peach_dial" -> AnalogSpec(
                dialFill = Color.parseColor("#FDE8D7"),
                bezelColor = Color.parseColor("#EA580C"),
                tickColor = Color.parseColor("#7C2D12"),
                hourColor = Color.parseColor("#1C1917"),
                minuteColor = Color.parseColor("#44403C"),
                secondColor = Color.parseColor("#EA580C")
            )
            "arctic_white_squircle" -> AnalogSpec(
                dialFill = Color.parseColor("#F8FAFC"),
                bezelColor = Color.parseColor("#94A3B8"),
                tickColor = Color.parseColor("#334155"),
                hourColor = Color.parseColor("#0F172A"),
                minuteColor = Color.parseColor("#475569"),
                secondColor = Color.parseColor("#2563EB"),
                isSquircle = true
            )
            "rose_pearl_elegance" -> AnalogSpec(
                dialFill = Color.parseColor("#FFF7F8"),
                bezelColor = Color.parseColor("#F43F5E"),
                tickColor = Color.parseColor("#BE123C"),
                hourColor = Color.parseColor("#881337"),
                minuteColor = Color.parseColor("#E11D48"),
                secondColor = Color.parseColor("#D97706")
            )
            "indigo_starfield_dial" -> AnalogSpec(
                dialFill = Color.parseColor("#13112C"),
                bezelColor = Color.parseColor("#6366F1"),
                tickColor = Color.parseColor("#C7D2FE"),
                hourColor = Color.WHITE,
                minuteColor = Color.parseColor("#A5B4FC"),
                secondColor = Color.parseColor("#38BDF8"),
                hasStars = true
            )
            "amber_charcoal_dial" -> AnalogSpec(
                dialFill = Color.parseColor("#171614"),
                bezelColor = Color.parseColor("#F59E0B"),
                tickColor = Color.parseColor("#FBBF24"),
                hourColor = Color.parseColor("#FEF3C7"),
                minuteColor = Color.parseColor("#F59E0B"),
                secondColor = Color.WHITE
            )
            "burgundy_wine_squircle" -> AnalogSpec(
                dialFill = Color.parseColor("#2A0813"),
                bezelColor = Color.parseColor("#FB7185"),
                tickColor = Color.parseColor("#FECDD3"),
                hourColor = Color.WHITE,
                minuteColor = Color.parseColor("#FDA4AF"),
                secondColor = Color.parseColor("#FBBF24"),
                isSquircle = true
            )
            "apricot_sunset_dial" -> AnalogSpec(
                dialFill = Color.parseColor("#FED7AA"),
                bezelColor = Color.parseColor("#C2410C"),
                tickColor = Color.parseColor("#431407"),
                hourColor = Color.parseColor("#1C1917"),
                minuteColor = Color.parseColor("#7C2D12"),
                secondColor = Color.parseColor("#DC2626")
            )
            "stealth_graphite_round" -> AnalogSpec(
                dialFill = Color.parseColor("#141416"),
                bezelColor = Color.parseColor("#3F3F46"),
                tickColor = Color.parseColor("#71717A"),
                hourColor = Color.parseColor("#E4E4E7"),
                minuteColor = Color.parseColor("#A1A1AA"),
                secondColor = Color.parseColor("#38BDF8")
            )
            "aqua_mint_pastel" -> AnalogSpec(
                dialFill = Color.parseColor("#99F6E4"),
                bezelColor = Color.parseColor("#0D9488"),
                tickColor = Color.parseColor("#042F2E"),
                hourColor = Color.parseColor("#042F2E"),
                minuteColor = Color.parseColor("#115E59"),
                secondColor = Color.parseColor("#DC2626")
            )
            "crimson_cobalt_bezel" -> AnalogSpec(
                dialFill = Color.parseColor("#0F2557"),
                bezelColor = Color.parseColor("#EF4444"),
                tickColor = Color.WHITE,
                hourColor = Color.WHITE,
                minuteColor = Color.parseColor("#93C5FD"),
                secondColor = Color.parseColor("#EF4444"),
                bezelWidthFactor = 0.044f
            )
            else -> AnalogSpec(
                dialFill = Color.parseColor("#1E293B"),
                bezelColor = Color.parseColor("#64748B"),
                tickColor = Color.WHITE,
                hourColor = Color.WHITE,
                minuteColor = Color.parseColor("#38BDF8"),
                secondColor = Color.parseColor("#F43F5E"),
                showNumbers = true
            )
        }
    }

    private fun renderAnalogFace(
        sizePx: Int,
        faceId: String,
        customAccentHex: String,
        customDialHex: String
    ): Bitmap {
        val spec = analogSpecFor(faceId)
        val fill = parseOptionalColor(customDialHex) ?: spec.dialFill
        val bezel = parseOptionalColor(customAccentHex) ?: spec.bezelColor
        val tick = parseOptionalColor(customAccentHex) ?: spec.tickColor
        val minuteHand = parseOptionalColor(customAccentHex) ?: spec.minuteColor

        val bitmap = Bitmap.createBitmap(sizePx, sizePx, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        val cx = sizePx / 2f
        val cy = sizePx / 2f
        val radius = sizePx / 2f - 5f
        val bezelStroke = sizePx * spec.bezelWidthFactor

        if (spec.isSquircle) {
            val rect = RectF(5f, 5f, sizePx - 5f, sizePx - 5f)
            val corner = radius * 0.42f
            canvas.drawRoundRect(rect, corner, corner, Paint(Paint.ANTI_ALIAS_FLAG).apply { color = fill })
            canvas.drawRoundRect(
                rect,
                corner,
                corner,
                Paint(Paint.ANTI_ALIAS_FLAG).apply {
                    color = bezel
                    style = Paint.Style.STROKE
                    strokeWidth = bezelStroke
                }
            )
        } else {
            canvas.drawCircle(
                cx,
                cy,
                radius,
                Paint(Paint.ANTI_ALIAS_FLAG).apply {
                    shader = RadialGradient(
                        cx,
                        cy,
                        radius,
                        intArrayOf(fill, darkenColor(fill, 0.22f)),
                        floatArrayOf(0.2f, 1.0f),
                        Shader.TileMode.CLAMP
                    )
                }
            )
            if (spec.hasSunset) {
                canvas.save()
                canvas.clipPath(Path().apply { addCircle(cx, cy, radius, Path.Direction.CW) })
                canvas.drawCircle(cx, cy - radius * 0.08f, radius * 0.22f, Paint(Paint.ANTI_ALIAS_FLAG).apply { color = Color.parseColor("#FEF08A") })
                val mtns = Path().apply {
                    moveTo(cx - radius, cy + radius)
                    lineTo(cx - radius, cy + radius * 0.25f)
                    lineTo(cx - radius * 0.40f, cy - radius * 0.18f)
                    lineTo(cx, cy + radius * 0.12f)
                    lineTo(cx + radius * 0.36f, cy - radius * 0.25f)
                    lineTo(cx + radius, cy + radius * 0.22f)
                    lineTo(cx + radius, cy + radius)
                    close()
                }
                canvas.drawPath(mtns, Paint(Paint.ANTI_ALIAS_FLAG).apply { color = Color.parseColor("#090D16") })
                canvas.restore()
            }
            canvas.drawCircle(
                cx,
                cy,
                radius,
                Paint(Paint.ANTI_ALIAS_FLAG).apply {
                    color = bezel
                    style = Paint.Style.STROKE
                    strokeWidth = bezelStroke
                }
            )
        }

        if (spec.hasChronoSubDials) {
            val subR = radius * 0.18f
            val subPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = bezel
                alpha = 190
                style = Paint.Style.STROKE
                strokeWidth = 1.8f
            }
            canvas.drawCircle(cx - radius * 0.35f, cy, subR, subPaint)
            canvas.drawCircle(cx + radius * 0.35f, cy, subR, subPaint)
            canvas.drawCircle(cx, cy + radius * 0.35f, subR, subPaint)
        }

        if (spec.hasGears) {
            val gearPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = tick
                alpha = 140
                style = Paint.Style.STROKE
                strokeWidth = 2.0f
            }
            canvas.drawCircle(cx - radius * 0.20f, cy - radius * 0.18f, radius * 0.22f, gearPaint)
            canvas.drawCircle(cx + radius * 0.22f, cy + radius * 0.20f, radius * 0.18f, gearPaint)
        }

        if (spec.hasSakura) {
            val petalPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = Color.parseColor("#F472B6") }
            canvas.drawCircle(cx + radius * 0.28f, cy - radius * 0.38f, radius * 0.10f, petalPaint)
            canvas.drawCircle(cx - radius * 0.30f, cy + radius * 0.28f, radius * 0.10f, petalPaint)
        }

        if (spec.hasMoon) {
            canvas.drawCircle(
                cx,
                cy + radius * 0.34f,
                radius * 0.20f,
                Paint(Paint.ANTI_ALIAS_FLAG).apply { color = Color.parseColor("#CBD5E1") }
            )
        }

        if (spec.hasStars) {
            val starPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = Color.WHITE; alpha = 190 }
            canvas.drawCircle(cx - radius * 0.35f, cy - radius * 0.32f, 2.2f, starPaint)
            canvas.drawCircle(cx + radius * 0.34f, cy - radius * 0.36f, 2.2f, starPaint)
            canvas.drawCircle(cx + radius * 0.38f, cy + radius * 0.24f, 2.0f, starPaint)
        }

        if (spec.hasPetals) {
            val petalPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = Color.parseColor("#18181B") }
            for (p in 0 until 4) {
                val a = (p / 4.0) * 2.0 * Math.PI + Math.PI / 4.0
                val px = cx + cos(a).toFloat() * radius * 0.24f
                val py = cy + sin(a).toFloat() * radius * 0.24f
                canvas.drawCircle(px, py, radius * 0.14f, petalPaint)
            }
        }

        // Hour & minute ticks
        val rInner = radius * (if (spec.isSquircle) 0.72f else 0.78f)
        val rOuter = radius * (if (spec.isSquircle) 0.84f else 0.90f)
        for (i in 0 until 60) {
            val isHour = i % 5 == 0
            val a = (i / 60.0) * 2.0 * Math.PI - Math.PI / 2.0
            val r1 = if (isHour) rInner else (rInner + rOuter) / 2f
            canvas.drawLine(
                cx + cos(a).toFloat() * r1,
                cy + sin(a).toFloat() * r1,
                cx + cos(a).toFloat() * rOuter,
                cy + sin(a).toFloat() * rOuter,
                Paint(Paint.ANTI_ALIAS_FLAG).apply {
                    color = tick
                    alpha = if (isHour) 255 else 110
                    strokeWidth = if (isHour) sizePx * 0.014f else sizePx * 0.006f
                    strokeCap = Paint.Cap.ROUND
                }
            )
        }

        if (spec.showNumbers) {
            val romans = arrayOf("XII", "", "", "III", "", "", "VI", "", "", "IX", "", "")
            val arabics = arrayOf("12", "", "", "3", "", "", "6", "", "", "9", "", "")
            val labels = if (spec.useRomans) romans else arabics
            val numPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = tick
                textSize = radius * 0.18f
                textAlign = Paint.Align.CENTER
                typeface = Typeface.create(Typeface.DEFAULT, Typeface.BOLD)
            }
            for (h in 0 until 12) {
                val label = labels[h]
                if (label.isEmpty()) continue
                val a = (h / 12.0) * 2.0 * Math.PI - Math.PI / 2.0
                val tx = cx + cos(a).toFloat() * radius * 0.65f
                val ty = cy + sin(a).toFloat() * radius * 0.65f + numPaint.textSize * 0.35f
                canvas.drawText(label, tx, ty, numPaint)
            }
        }

        val cal = Calendar.getInstance()
        val hour = cal.get(Calendar.HOUR)
        val minute = cal.get(Calendar.MINUTE)
        val hourAngle = ((hour + minute / 60.0) / 12.0) * 2.0 * Math.PI - Math.PI / 2.0
        val minAngle = (minute / 60.0) * 2.0 * Math.PI - Math.PI / 2.0

        if (faceId == "nordic_regulator") {
            val hourCy = cy - radius * 0.36f
            val subR = radius * 0.25f
            canvas.drawCircle(
                cx,
                hourCy,
                subR,
                Paint(Paint.ANTI_ALIAS_FLAG).apply {
                    color = minuteHand
                    style = Paint.Style.STROKE
                    strokeWidth = 2.0f
                }
            )
            drawTaperedHand(canvas, cx, hourCy, hourAngle, subR * 0.78f, subR * 0.15f, sizePx * 0.026f, spec.hourColor)
        } else {
            drawTaperedHand(canvas, cx, cy, hourAngle, radius * 0.50f, radius * 0.12f, sizePx * 0.042f, spec.hourColor)
        }

        drawTaperedHand(canvas, cx, cy, minAngle, radius * 0.74f, radius * 0.15f, sizePx * 0.030f, minuteHand)
        canvas.drawCircle(cx, cy, sizePx * 0.038f, Paint(Paint.ANTI_ALIAS_FLAG).apply { color = minuteHand })
        canvas.drawCircle(cx, cy, sizePx * 0.015f, Paint(Paint.ANTI_ALIAS_FLAG).apply { color = fill })
        return bitmap
    }

    // ==================== 40 DIGITAL WATCH FACES RENDERER ====================

    private data class DigitalSpec(
        val bgStart: Int,
        val bgEnd: Int,
        val borderColor: Int,
        val hourColor: Int,
        val minuteColor: Int,
        val badgeColor: Int,
        val isRound: Boolean = false,
        val isStacked: Boolean = false,
        val hasRing: Boolean = false,
        val hasSplitHalf: Boolean = false,
        val hasLeftBar: Boolean = false,
        val hasGrid: Boolean = false,
        val hasEqualizer: Boolean = false,
        val hasBauhaus: Boolean = false,
        val hasMoon: Boolean = false,
        val hasSlash: Boolean = false,
        val isFlipCards: Boolean = false,
        val isMono: Boolean = false
    )

    private fun digitalSpecFor(faceId: String): DigitalSpec {
        return when (faceId) {
            "retro_flip" -> DigitalSpec(
                bgStart = Color.parseColor("#18181B"),
                bgEnd = Color.parseColor("#09090B"),
                borderColor = Color.parseColor("#52525B"),
                hourColor = Color.WHITE,
                minuteColor = Color.WHITE,
                badgeColor = Color.parseColor("#FBBF24"),
                isFlipCards = true
            )
            "seven_segment_led" -> DigitalSpec(
                bgStart = Color.parseColor("#060B09"),
                bgEnd = Color.parseColor("#020504"),
                borderColor = Color.parseColor("#10B981"),
                hourColor = Color.parseColor("#10B981"),
                minuteColor = Color.parseColor("#34D399"),
                badgeColor = Color.parseColor("#10B981"),
                isMono = true
            )
            "cyber_neon" -> DigitalSpec(
                bgStart = Color.parseColor("#090514"),
                bgEnd = Color.parseColor("#05020A"),
                borderColor = Color.parseColor("#22D3EE"),
                hourColor = Color.parseColor("#22D3EE"),
                minuteColor = Color.parseColor("#E879F9"),
                badgeColor = Color.parseColor("#22D3EE")
            )
            "stacked_editorial" -> DigitalSpec(
                bgStart = Color.parseColor("#0F172A"),
                bgEnd = Color.parseColor("#090D16"),
                borderColor = Color.parseColor("#38BDF8"),
                hourColor = Color.parseColor("#38BDF8"),
                minuteColor = Color.WHITE,
                badgeColor = Color.parseColor("#38BDF8"),
                isStacked = true
            )
            "matrix_dot" -> DigitalSpec(
                bgStart = Color.parseColor("#111827"),
                bgEnd = Color.parseColor("#090D16"),
                borderColor = Color.parseColor("#F59E0B"),
                hourColor = Color.parseColor("#F59E0B"),
                minuteColor = Color.parseColor("#FBBF24"),
                badgeColor = Color.parseColor("#F59E0B"),
                isMono = true
            )
            "binary_bcd" -> DigitalSpec(
                bgStart = Color.parseColor("#0B1120"),
                bgEnd = Color.parseColor("#050811"),
                borderColor = Color.parseColor("#38BDF8"),
                hourColor = Color.WHITE,
                minuteColor = Color.parseColor("#38BDF8"),
                badgeColor = Color.parseColor("#38BDF8"),
                hasGrid = true,
                isMono = true
            )
            "swiss_typographic" -> DigitalSpec(
                bgStart = Color.parseColor("#0F172A"),
                bgEnd = Color.parseColor("#090D16"),
                borderColor = Color.parseColor("#EF4444"),
                hourColor = Color.WHITE,
                minuteColor = Color.WHITE,
                badgeColor = Color.parseColor("#EF4444"),
                hasLeftBar = true
            )
            "aurora_glass" -> DigitalSpec(
                bgStart = Color.parseColor("#1E3A8A"),
                bgEnd = Color.parseColor("#0F766E"),
                borderColor = Color.parseColor("#34D399"),
                hourColor = Color.WHITE,
                minuteColor = Color.parseColor("#A7F3D0"),
                badgeColor = Color.WHITE
            )
            "imperial_gold" -> DigitalSpec(
                bgStart = Color.parseColor("#14110B"),
                bgEnd = Color.parseColor("#090704"),
                borderColor = Color.parseColor("#D4AF37"),
                hourColor = Color.parseColor("#F3E5AB"),
                minuteColor = Color.parseColor("#D4AF37"),
                badgeColor = Color.parseColor("#D4AF37")
            )
            "cyber_circuit_hud" -> DigitalSpec(
                bgStart = Color.parseColor("#040911"),
                bgEnd = Color.parseColor("#02050A"),
                borderColor = Color.parseColor("#00E5FF"),
                hourColor = Color.parseColor("#00E5FF"),
                minuteColor = Color.parseColor("#00E5FF"),
                badgeColor = Color.parseColor("#00E5FF"),
                isRound = true,
                hasRing = true
            )
            "velocity_sport_slash" -> DigitalSpec(
                bgStart = Color.parseColor("#0A0A0D"),
                bgEnd = Color.parseColor("#050507"),
                borderColor = Color.parseColor("#EF4444"),
                hourColor = Color.WHITE,
                minuteColor = Color.parseColor("#EF4444"),
                badgeColor = Color.WHITE,
                isRound = true,
                isStacked = true,
                hasSlash = true
            )
            "nebula_wave_flow" -> DigitalSpec(
                bgStart = Color.parseColor("#1E1B4B"),
                bgEnd = Color.parseColor("#060514"),
                borderColor = Color.parseColor("#818CF8"),
                hourColor = Color.WHITE,
                minuteColor = Color.parseColor("#C7D2FE"),
                badgeColor = Color.parseColor("#818CF8"),
                isRound = true,
                isStacked = true
            )
            "pixel_alpine_night" -> DigitalSpec(
                bgStart = Color.parseColor("#071324"),
                bgEnd = Color.parseColor("#040A14"),
                borderColor = Color.parseColor("#38BDF8"),
                hourColor = Color.WHITE,
                minuteColor = Color.parseColor("#7DD3FC"),
                badgeColor = Color.parseColor("#38BDF8"),
                isRound = true,
                isMono = true
            )
            "synthwave_neon_skyline" -> DigitalSpec(
                bgStart = Color.parseColor("#2E1065"),
                bgEnd = Color.parseColor("#0D041C"),
                borderColor = Color.parseColor("#E879F9"),
                hourColor = Color.parseColor("#F5D0FE"),
                minuteColor = Color.parseColor("#22D3EE"),
                badgeColor = Color.parseColor("#E879F9"),
                isRound = true
            )
            "tactical_telemetry_grid" -> DigitalSpec(
                bgStart = Color.parseColor("#070B10"),
                bgEnd = Color.parseColor("#030608"),
                borderColor = Color.parseColor("#22D3EE"),
                hourColor = Color.WHITE,
                minuteColor = Color.parseColor("#22D3EE"),
                badgeColor = Color.parseColor("#22D3EE"),
                isRound = true,
                hasGrid = true
            )
            "orbital_earth_horizon" -> DigitalSpec(
                bgStart = Color.parseColor("#0C4A6E"),
                bgEnd = Color.parseColor("#02040A"),
                borderColor = Color.parseColor("#38BDF8"),
                hourColor = Color.WHITE,
                minuteColor = Color.parseColor("#BAE6FD"),
                badgeColor = Color.parseColor("#38BDF8"),
                isRound = true
            )
            "mecha_armor_core" -> DigitalSpec(
                bgStart = Color.parseColor("#050B0E"),
                bgEnd = Color.parseColor("#020507"),
                borderColor = Color.parseColor("#06B6D4"),
                hourColor = Color.parseColor("#22D3EE"),
                minuteColor = Color.parseColor("#22D3EE"),
                badgeColor = Color.parseColor("#06B6D4"),
                isRound = true,
                hasGrid = true
            )
            "sovereign_gold_ribbon" -> DigitalSpec(
                bgStart = Color.parseColor("#1C1917"),
                bgEnd = Color.parseColor("#0A0805"),
                borderColor = Color.parseColor("#D4AF37"),
                hourColor = Color.parseColor("#F3E5AB"),
                minuteColor = Color.parseColor("#D4AF37"),
                badgeColor = Color.parseColor("#D4AF37"),
                isRound = true
            )
            "halftone_dot_matrix" -> DigitalSpec(
                bgStart = Color.parseColor("#050507"),
                bgEnd = Color.parseColor("#020203"),
                borderColor = Color.parseColor("#71717A"),
                hourColor = Color.WHITE,
                minuteColor = Color.parseColor("#E4E4E7"),
                badgeColor = Color.WHITE,
                isRound = true,
                isStacked = true,
                isMono = true
            )
            // Studio Collection 20 Digital Faces
            "crimson_stack_round" -> DigitalSpec(
                bgStart = Color.parseColor("#14151A"),
                bgEnd = Color.parseColor("#090A0D"),
                borderColor = Color.parseColor("#3F3F46"),
                hourColor = Color.WHITE,
                minuteColor = Color.parseColor("#F43F5E"),
                badgeColor = Color.parseColor("#FB7185"),
                isRound = true,
                isStacked = true
            )
            "cream_coral_bar" -> DigitalSpec(
                bgStart = Color.parseColor("#FAF5EC"),
                bgEnd = Color.parseColor("#F3E8D6"),
                borderColor = Color.parseColor("#E7D5B8"),
                hourColor = Color.parseColor("#18181B"),
                minuteColor = Color.parseColor("#18181B"),
                badgeColor = Color.parseColor("#F43F5E"),
                hasLeftBar = true
            )
            "emerald_neon_ring" -> DigitalSpec(
                bgStart = Color.parseColor("#06130E"),
                bgEnd = Color.parseColor("#030806"),
                borderColor = Color.parseColor("#10B981"),
                hourColor = Color.WHITE,
                minuteColor = Color.parseColor("#34D399"),
                badgeColor = Color.parseColor("#10B981"),
                isRound = true,
                hasRing = true
            )
            "espresso_amber_stack" -> DigitalSpec(
                bgStart = Color.parseColor("#1E140C"),
                bgEnd = Color.parseColor("#0D0805"),
                borderColor = Color.parseColor("#D97706"),
                hourColor = Color.parseColor("#FDE68A"),
                minuteColor = Color.parseColor("#F59E0B"),
                badgeColor = Color.parseColor("#FBBF24"),
                isStacked = true
            )
            "cobalt_split_panel" -> DigitalSpec(
                bgStart = Color.parseColor("#172554"),
                bgEnd = Color.parseColor("#0F172A"),
                borderColor = Color.parseColor("#3B82F6"),
                hourColor = Color.WHITE,
                minuteColor = Color.parseColor("#93C5FD"),
                badgeColor = Color.parseColor("#60A5FA"),
                hasSplitHalf = true
            )
            "crimson_eclipse_focus" -> DigitalSpec(
                bgStart = Color.parseColor("#18080D"),
                bgEnd = Color.parseColor("#090305"),
                borderColor = Color.parseColor("#E11D48"),
                hourColor = Color.WHITE,
                minuteColor = Color.parseColor("#FB7185"),
                badgeColor = Color.parseColor("#F43F5E"),
                isRound = true
            )
            "icy_mint_card" -> DigitalSpec(
                bgStart = Color.parseColor("#CCFBF1"),
                bgEnd = Color.parseColor("#99F6E4"),
                borderColor = Color.parseColor("#14B8A6"),
                hourColor = Color.parseColor("#042F2E"),
                minuteColor = Color.parseColor("#0F766E"),
                badgeColor = Color.parseColor("#0D9488")
            )
            "crimson_noir_split" -> DigitalSpec(
                bgStart = Color.parseColor("#09090B"),
                bgEnd = Color.parseColor("#18181B"),
                borderColor = Color.parseColor("#EF4444"),
                hourColor = Color.WHITE,
                minuteColor = Color.WHITE,
                badgeColor = Color.parseColor("#EF4444"),
                hasSplitHalf = true
            )
            "amber_arc_chronograph" -> DigitalSpec(
                bgStart = Color.parseColor("#171411"),
                bgEnd = Color.parseColor("#0A0908"),
                borderColor = Color.parseColor("#F59E0B"),
                hourColor = Color.WHITE,
                minuteColor = Color.parseColor("#FBBF24"),
                badgeColor = Color.parseColor("#F59E0B"),
                isRound = true,
                hasRing = true
            )
            "teal_hud_brackets" -> DigitalSpec(
                bgStart = Color.parseColor("#051C21"),
                bgEnd = Color.parseColor("#030D10"),
                borderColor = Color.parseColor("#06B6D4"),
                hourColor = Color.parseColor("#67E8F9"),
                minuteColor = Color.WHITE,
                badgeColor = Color.parseColor("#22D3EE"),
                hasGrid = true
            )
            "emerald_segmented_ring" -> DigitalSpec(
                bgStart = Color.parseColor("#071A14"),
                bgEnd = Color.parseColor("#030B08"),
                borderColor = Color.parseColor("#22C55E"),
                hourColor = Color.WHITE,
                minuteColor = Color.parseColor("#86EFAC"),
                badgeColor = Color.parseColor("#4ADE80"),
                isRound = true,
                hasRing = true
            )
            "violet_neon_stack" -> DigitalSpec(
                bgStart = Color.parseColor("#1E1035"),
                bgEnd = Color.parseColor("#0B0616"),
                borderColor = Color.parseColor("#A855F7"),
                hourColor = Color.WHITE,
                minuteColor = Color.parseColor("#D8B4FE"),
                badgeColor = Color.parseColor("#C084FC"),
                isStacked = true
            )
            "lime_matrix_frame" -> DigitalSpec(
                bgStart = Color.parseColor("#111809"),
                bgEnd = Color.parseColor("#070A04"),
                borderColor = Color.parseColor("#84CC16"),
                hourColor = Color.parseColor("#BEF264"),
                minuteColor = Color.WHITE,
                badgeColor = Color.parseColor("#A3E635")
            )
            "navy_blueprint_grid" -> DigitalSpec(
                bgStart = Color.parseColor("#0F2347"),
                bgEnd = Color.parseColor("#081226"),
                borderColor = Color.parseColor("#38BDF8"),
                hourColor = Color.WHITE,
                minuteColor = Color.parseColor("#7DD3FC"),
                badgeColor = Color.parseColor("#38BDF8"),
                hasGrid = true
            )
            "sage_retro_lcd" -> DigitalSpec(
                bgStart = Color.parseColor("#CBD5C0"),
                bgEnd = Color.parseColor("#B5C4A8"),
                borderColor = Color.parseColor("#4D5D42"),
                hourColor = Color.parseColor("#1C2418"),
                minuteColor = Color.parseColor("#1C2418"),
                badgeColor = Color.parseColor("#36452E"),
                isMono = true
            )
            "magenta_neon_box" -> DigitalSpec(
                bgStart = Color.parseColor("#160718"),
                bgEnd = Color.parseColor("#09030B"),
                borderColor = Color.parseColor("#EC4899"),
                hourColor = Color.WHITE,
                minuteColor = Color.parseColor("#F9A8D4"),
                badgeColor = Color.parseColor("#F472B6")
            )
            "indigo_equalizer_bars" -> DigitalSpec(
                bgStart = Color.parseColor("#131638"),
                bgEnd = Color.parseColor("#090B1E"),
                borderColor = Color.parseColor("#6366F1"),
                hourColor = Color.WHITE,
                minuteColor = Color.parseColor("#A5B4FC"),
                badgeColor = Color.parseColor("#818CF8"),
                hasEqualizer = true
            )
            "solar_flame_ring" -> DigitalSpec(
                bgStart = Color.parseColor("#120C08"),
                bgEnd = Color.parseColor("#070504"),
                borderColor = Color.parseColor("#F97316"),
                hourColor = Color.WHITE,
                minuteColor = Color.parseColor("#FDBA74"),
                badgeColor = Color.parseColor("#FB923C"),
                isRound = true,
                hasRing = true
            )
            "bauhaus_geometric_card" -> DigitalSpec(
                bgStart = Color.WHITE,
                bgEnd = Color.parseColor("#F4F4F5"),
                borderColor = Color.parseColor("#D4D4D8"),
                hourColor = Color.parseColor("#18181B"),
                minuteColor = Color.parseColor("#18181B"),
                badgeColor = Color.parseColor("#EF4444"),
                hasBauhaus = true
            )
            "golden_crescent_moon" -> DigitalSpec(
                bgStart = Color.parseColor("#0D0B07"),
                bgEnd = Color.parseColor("#050403"),
                borderColor = Color.parseColor("#D4AF37"),
                hourColor = Color.parseColor("#FDE68A"),
                minuteColor = Color.WHITE,
                badgeColor = Color.parseColor("#D4AF37"),
                isRound = true,
                hasMoon = true
            )
            else -> DigitalSpec(
                bgStart = Color.parseColor("#0F172A"),
                bgEnd = Color.parseColor("#1E293B"),
                borderColor = Color.parseColor("#38BDF8"),
                hourColor = Color.WHITE,
                minuteColor = Color.parseColor("#38BDF8"),
                badgeColor = Color.parseColor("#38BDF8")
            )
        }
    }

    private fun renderDigitalFace(
        sizePx: Int,
        faceId: String,
        use24Hour: Boolean,
        customAccentHex: String,
        customDialHex: String
    ): Bitmap {
        val spec = digitalSpecFor(faceId)
        val border = parseOptionalColor(customAccentHex) ?: spec.borderColor
        val bgStart = parseOptionalColor(customDialHex) ?: spec.bgStart
        val bgEnd = parseOptionalColor(customDialHex) ?: spec.bgEnd
        val minColor = parseOptionalColor(customAccentHex) ?: spec.minuteColor

        val bitmap = Bitmap.createBitmap(sizePx, sizePx, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        val cx = sizePx / 2f
        val cy = sizePx / 2f

        if (spec.isRound) {
            val r = sizePx / 2f - 5f
            canvas.drawCircle(
                cx,
                cy,
                r,
                Paint(Paint.ANTI_ALIAS_FLAG).apply {
                    shader = RadialGradient(
                        cx,
                        cy,
                        r,
                        intArrayOf(bgStart, bgEnd),
                        null,
                        Shader.TileMode.CLAMP
                    )
                }
            )
            canvas.drawCircle(
                cx,
                cy,
                r,
                Paint(Paint.ANTI_ALIAS_FLAG).apply {
                    color = border
                    style = Paint.Style.STROKE
                    strokeWidth = 4f
                }
            )
            if (spec.hasRing) {
                canvas.drawCircle(
                    cx,
                    cy,
                    r - 11f,
                    Paint(Paint.ANTI_ALIAS_FLAG).apply {
                        color = border
                        alpha = 180
                        style = Paint.Style.STROKE
                        strokeWidth = 5f
                    }
                )
            }
            if (spec.hasSlash) {
                val slash = Path().apply {
                    moveTo(sizePx * 0.64f, sizePx * 0.12f)
                    lineTo(sizePx * 0.78f, sizePx * 0.12f)
                    lineTo(sizePx * 0.54f, sizePx * 0.88f)
                    lineTo(sizePx * 0.40f, sizePx * 0.88f)
                    close()
                }
                canvas.drawPath(slash, Paint(Paint.ANTI_ALIAS_FLAG).apply { color = border; alpha = 120 })
            }
            if (spec.hasMoon) {
                canvas.drawCircle(
                    cx - r * 0.30f,
                    cy,
                    r * 0.25f,
                    Paint(Paint.ANTI_ALIAS_FLAG).apply { color = border; alpha = 110 }
                )
            }
        } else {
            val rect = RectF(5f, 5f, sizePx - 5f, sizePx - 5f)
            val corner = sizePx * 0.22f
            canvas.drawRoundRect(
                rect,
                corner,
                corner,
                Paint(Paint.ANTI_ALIAS_FLAG).apply {
                    shader = LinearGradient(
                        0f,
                        0f,
                        sizePx.toFloat(),
                        sizePx.toFloat(),
                        intArrayOf(bgStart, bgEnd),
                        null,
                        Shader.TileMode.CLAMP
                    )
                }
            )
            if (spec.hasSplitHalf) {
                canvas.save()
                canvas.clipPath(Path().apply { addRoundRect(rect, corner, corner, Path.Direction.CW) })
                canvas.drawRect(
                    sizePx * 0.52f,
                    5f,
                    sizePx - 5f,
                    sizePx - 5f,
                    Paint(Paint.ANTI_ALIAS_FLAG).apply { color = border; alpha = 210 }
                )
                canvas.restore()
            }
            if (spec.hasLeftBar) {
                canvas.drawRoundRect(
                    RectF(16f, sizePx * 0.22f, 23f, sizePx * 0.78f),
                    3.5f,
                    3.5f,
                    Paint(Paint.ANTI_ALIAS_FLAG).apply { color = spec.badgeColor }
                )
            }
            if (spec.hasEqualizer) {
                val barPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = border; alpha = 110 }
                val heights = floatArrayOf(0.20f, 0.34f, 0.26f, 0.38f, 0.24f)
                val bw = sizePx / 12f
                for (i in heights.indices) {
                    val bh = sizePx * heights[i]
                    val bx = sizePx * 0.18f + i * bw * 1.6f
                    canvas.drawRect(bx, sizePx - bh - 12f, bx + bw, sizePx - 12f, barPaint)
                }
            }
            canvas.drawRoundRect(
                rect,
                corner,
                corner,
                Paint(Paint.ANTI_ALIAS_FLAG).apply {
                    color = border
                    style = Paint.Style.STROKE
                    strokeWidth = 4f
                }
            )
        }

        if (spec.hasGrid) {
            val gridPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = border
                alpha = 55
                strokeWidth = 1.2f
            }
            val step = sizePx / 6f
            for (g in 1..5) {
                canvas.drawLine(step * g, 14f, step * g, sizePx - 14f, gridPaint)
                canvas.drawLine(14f, step * g, sizePx - 14f, step * g, gridPaint)
            }
        }

        val cal = Calendar.getInstance()
        val hourStr = if (use24Hour) {
            String.format(Locale.US, "%02d", cal.get(Calendar.HOUR_OF_DAY))
        } else {
            val h12 = cal.get(Calendar.HOUR).let { if (it == 0) 12 else it }
            String.format(Locale.US, "%02d", h12)
        }
        val minStr = String.format(Locale.US, "%02d", cal.get(Calendar.MINUTE))
        val dayStr = SimpleDateFormat("EEE", Locale.getDefault()).format(cal.time).uppercase(Locale.getDefault())
        val periodStr = if (use24Hour) "24H" else SimpleDateFormat("a", Locale.US).format(cal.time)

        val tf = if (spec.isMono) Typeface.MONOSPACE else Typeface.DEFAULT

        if (spec.hasBauhaus) {
            canvas.drawCircle(
                cx - sizePx * 0.11f,
                sizePx * 0.24f,
                sizePx * 0.065f,
                Paint(Paint.ANTI_ALIAS_FLAG).apply { color = Color.parseColor("#EF4444") }
            )
            val tri = Path().apply {
                moveTo(cx + sizePx * 0.11f, sizePx * 0.175f)
                lineTo(cx + sizePx * 0.18f, sizePx * 0.305f)
                lineTo(cx + sizePx * 0.04f, sizePx * 0.305f)
                close()
            }
            canvas.drawPath(tri, Paint(Paint.ANTI_ALIAS_FLAG).apply { color = Color.parseColor("#2563EB") })
        } else {
            val dayPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = spec.badgeColor
                textSize = (sizePx * 0.085f).coerceIn(13f, 22f)
                textAlign = Paint.Align.CENTER
                typeface = Typeface.create(tf, Typeface.BOLD)
            }
            canvas.drawText(dayStr, cx, sizePx * 0.25f, dayPaint)
        }

        if (spec.isStacked) {
            val stackSize = (sizePx * 0.26f).coerceIn(28f, 64f)
            val hPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = spec.hourColor
                textSize = stackSize
                textAlign = Paint.Align.CENTER
                typeface = Typeface.create(tf, Typeface.BOLD)
            }
            val mPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = minColor
                textSize = stackSize
                textAlign = Paint.Align.CENTER
                typeface = Typeface.create(tf, Typeface.BOLD)
            }
            canvas.drawText(hourStr, cx, sizePx * 0.52f, hPaint)
            canvas.drawText(minStr, cx, sizePx * 0.77f, mPaint)
        } else if (spec.isFlipCards) {
            val cardW = sizePx * 0.36f
            val cardH = sizePx * 0.40f
            val cardPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = Color.parseColor("#27272A") }
            val leftRect = RectF(cx - cardW - 4f, cy - cardH / 2f, cx - 4f, cy + cardH / 2f)
            val rightRect = RectF(cx + 4f, cy - cardH / 2f, cx + cardW + 4f, cy + cardH / 2f)
            canvas.drawRoundRect(leftRect, 12f, 12f, cardPaint)
            canvas.drawRoundRect(rightRect, 12f, 12f, cardPaint)

            val numPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = Color.WHITE
                textSize = (sizePx * 0.22f).coerceIn(24f, 54f)
                textAlign = Paint.Align.CENTER
                typeface = Typeface.create(Typeface.DEFAULT, Typeface.BOLD)
            }
            canvas.drawText(hourStr, leftRect.centerX(), cy + numPaint.textSize * 0.35f, numPaint)
            canvas.drawText(minStr, rightRect.centerX(), cy + numPaint.textSize * 0.35f, numPaint)
        } else {
            val timePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = spec.hourColor
                textSize = (sizePx * 0.24f).coerceIn(26f, 60f)
                textAlign = Paint.Align.CENTER
                typeface = Typeface.create(tf, Typeface.BOLD)
            }
            canvas.drawText("$hourStr:$minStr", cx, cy + timePaint.textSize * 0.34f, timePaint)
        }

        val periodPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = spec.badgeColor
            textSize = (sizePx * 0.08f).coerceIn(12f, 20f)
            textAlign = Paint.Align.CENTER
            typeface = Typeface.create(tf, Typeface.BOLD)
        }
        canvas.drawText(periodStr, cx, sizePx * 0.88f, periodPaint)

        return bitmap
    }

    // ==================== WORLD CLOCK LARGE WIDGET RENDERER ====================

    fun updateWorldClockWidget(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        options: Bundle? = null
    ) {
        try {
            val prefs = context.getSharedPreferences(HOME_WIDGET_PREFS, Context.MODE_PRIVATE)
            val citiesJson = prefs.getString("world_clock_cities_json", "[]") ?: "[]"
            val use24Hour = prefs.getBoolean("use_24_hour", false)
            val appIsDark = prefs.getBoolean("app_is_dark_theme", true)
            val transparentBg = prefs.getBoolean("transparent_background", true)

            val views = RemoteViews(context.packageName, R.layout.talktime_widget_world_clock)
            val bgRes = when {
                transparentBg -> R.drawable.widget_bg_transparent
                appIsDark -> R.drawable.widget_bg_dark
                else -> R.drawable.widget_bg_light
            }
            views.setInt(R.id.widget_world_root, "setBackgroundResource", bgRes)

            val worldBitmap = renderWorldClockBitmap(
                widthPx = 280,
                heightPx = 260,
                citiesJson = citiesJson,
                use24Hour = use24Hour,
                appIsDark = appIsDark,
                transparentBg = transparentBg
            )
            views.setImageViewBitmap(R.id.widget_world_clock_bitmap, worldBitmap)

            val openAppIntent = Intent(context, MainActivity::class.java).apply {
                action = Intent.ACTION_VIEW
                data = Uri.parse("talktime://open")
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
            views.setOnClickPendingIntent(
                R.id.widget_world_root,
                PendingIntent.getActivity(
                    context,
                    appWidgetId + 50000,
                    openAppIntent,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                )
            )

            val speakWorldIntent = Intent(context, WidgetSpeakReceiver::class.java).apply {
                action = WidgetSpeakReceiver.ACTION_SPEAK_WORLD_CLOCK
            }
            views.setOnClickPendingIntent(
                R.id.widget_speak_world_btn,
                PendingIntent.getBroadcast(
                    context,
                    appWidgetId + 60000,
                    speakWorldIntent,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                )
            )

            appWidgetManager.updateAppWidget(appWidgetId, views)
        } catch (_: Throwable) {
        }
    }

    private fun renderWorldClockBitmap(
        widthPx: Int,
        heightPx: Int,
        citiesJson: String,
        use24Hour: Boolean,
        appIsDark: Boolean,
        transparentBg: Boolean
    ): Bitmap {
        val bitmap = Bitmap.createBitmap(widthPx, heightPx, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)

        val cardFill = when {
            transparentBg && appIsDark -> Color.argb(195, 14, 17, 23)
            transparentBg && !appIsDark -> Color.argb(220, 255, 255, 255)
            appIsDark -> Color.parseColor("#151922")
            else -> Color.parseColor("#FFFFFF")
        }
        val rowFill = if (appIsDark) Color.argb(210, 28, 34, 48) else Color.argb(220, 244, 246, 250)
        val primaryAccent = if (appIsDark) Color.parseColor("#7DD3FC") else Color.parseColor("#0284C7")
        val primaryText = if (appIsDark) Color.parseColor("#F8FAFC") else Color.parseColor("#0F172A")
        val secondaryText = if (appIsDark) Color.parseColor("#94A3B8") else Color.parseColor("#475569")
        val borderColor = if (appIsDark) Color.parseColor("#283040") else Color.parseColor("#D5DCE8")

        val outerRect = RectF(2f, 2f, widthPx - 2f, heightPx - 2f)
        canvas.drawRoundRect(outerRect, 18f, 18f, Paint(Paint.ANTI_ALIAS_FLAG).apply { color = cardFill })
        canvas.drawRoundRect(
            outerRect,
            18f,
            18f,
            Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = borderColor
                style = Paint.Style.STROKE
                strokeWidth = 2f
            }
        )

        val headerSize = (heightPx * 0.072f).coerceIn(14f, 22f)
        val headerPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = primaryAccent
            textSize = headerSize
            typeface = Typeface.create(Typeface.DEFAULT, Typeface.BOLD)
        }
        canvas.drawText("World Clock", 14f, 14f + headerSize, headerPaint)

        data class CityItem(val name: String, val region: String, val offsetMin: Int)
        val cities = mutableListOf<CityItem>()
        try {
            val arr = JSONArray(citiesJson)
            for (i in 0 until arr.length()) {
                val obj = arr.getJSONObject(i)
                cities.add(
                    CityItem(
                        name = obj.optString("cityName", "City"),
                        region = obj.optString("regionCode", "UTC"),
                        offsetMin = obj.optInt("utcOffsetMinutes", 0)
                    )
                )
            }
        } catch (_: Exception) {
        }
        if (cities.isEmpty()) {
            cities.add(CityItem("New Delhi", "IST", 330))
            cities.add(CityItem("London", "GMT", 0))
            cities.add(CityItem("New York", "EST", -300))
            cities.add(CityItem("Tokyo", "JST", 540))
        }

        val maxRows = cities.size.coerceAtMost(4)
        val topOffset = 22f + headerSize
        val availableH = heightPx - topOffset - 10f
        val rowGap = 6f
        val rowH = ((availableH - rowGap * (maxRows - 1)) / maxRows).coerceAtLeast(32f)

        val utcCal = Calendar.getInstance(TimeZone.getTimeZone("UTC"))
        val localOffsetMin = TimeZone.getDefault().getOffset(utcCal.timeInMillis) / 60000
        val timeFormat = SimpleDateFormat(if (use24Hour) "HH:mm" else "h:mm a", Locale.getDefault()).apply {
            timeZone = TimeZone.getTimeZone("UTC")
        }

        val cityPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = primaryText
            textSize = (rowH * 0.36f).coerceIn(13f, 19f)
            typeface = Typeface.create(Typeface.DEFAULT, Typeface.BOLD)
        }
        val subPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = secondaryText
            textSize = (rowH * 0.26f).coerceIn(10f, 14f)
        }
        val timePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = primaryAccent
            textSize = (rowH * 0.38f).coerceIn(14f, 20f)
            textAlign = Paint.Align.RIGHT
            typeface = Typeface.create(Typeface.DEFAULT, Typeface.BOLD)
        }

        for (i in 0 until maxRows) {
            val city = cities[i]
            val y0 = topOffset + i * (rowH + rowGap)
            val rowRect = RectF(10f, y0, widthPx - 10f, y0 + rowH)
            canvas.drawRoundRect(rowRect, 12f, 12f, Paint(Paint.ANTI_ALIAS_FLAG).apply { color = rowFill })

            val cityCal = Calendar.getInstance(TimeZone.getTimeZone("UTC")).apply {
                add(Calendar.MINUTE, city.offsetMin)
            }
            val timeStr = timeFormat.format(cityCal.time)

            val diffMin = city.offsetMin - localOffsetMin
            val diffLabel = if (diffMin == 0) {
                "Same time"
            } else {
                val sign = if (diffMin > 0) "+" else "-"
                val h = abs(diffMin) / 60
                val m = abs(diffMin) % 60
                if (m == 0) "$sign${h}h" else "$sign${h}h ${m}m"
            }

            canvas.drawText(city.name, 18f, y0 + rowH * 0.45f, cityPaint)
            canvas.drawText("${city.region} • $diffLabel", 18f, y0 + rowH * 0.82f, subPaint)
            canvas.drawText(timeStr, widthPx - 18f, y0 + rowH * 0.62f, timePaint)
        }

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

    private fun parseOptionalColor(hex: String): Int? {
        if (hex.isBlank()) return null
        return try {
            Color.parseColor(hex)
        } catch (_: Exception) {
            null
        }
    }

    private fun darkenColor(color: Int, factor: Float): Int {
        val r = (Color.red(color) * (1f - factor)).toInt().coerceIn(0, 255)
        val g = (Color.green(color) * (1f - factor)).toInt().coerceIn(0, 255)
        val b = (Color.blue(color) * (1f - factor)).toInt().coerceIn(0, 255)
        return Color.rgb(r, g, b)
    }
}