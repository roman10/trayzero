package app.cleartray

import android.content.Context
import android.content.SharedPreferences
import android.text.format.DateFormat
import android.view.View
import android.widget.RemoteViews
import android.widget.TextView
import es.antonborri.home_widget.HomeWidgetPlugin
import java.util.Calendar
import kotlin.math.ceil

/** A launcher-hosted TextClock keeps time without waking Trayzero. */
internal object WidgetClock {
    const val KEY = "widget_clock_enabled"
    private const val TEXT_SP = 12f
    private const val MARGINS_DP = 8
    private const val SEPARATOR = " · "

    fun enabled(data: SharedPreferences): Boolean = data.getBoolean(KEY, false)

    fun setEnabled(context: Context, showClock: Boolean) {
        val data = HomeWidgetPlugin.getData(context)
        if (enabled(data) == showClock) return
        check(data.edit().putBoolean(KEY, showClock).commit()) { "Could not save widget clock setting" }
        CleartrayInboxWidgetProvider.refresh(context)
    }

    /** Width of the existing header text at the user's current text scale. */
    fun labelWidth(context: Context, text: String, sizeSp: Float, bold: Boolean = false): Int {
        val label = TextView(context)
        label.textSize = sizeSp
        if (bold) label.setTypeface(label.typeface, android.graphics.Typeface.BOLD)
        return ceil(label.paint.measureText(text)).toInt()
    }

    fun bind(context: Context, views: RemoteViews, availablePx: Int) {
        val format = formatsThatFit(context, availablePx)
        views.setViewVisibility(R.id.widget_clock, if (format == null) View.GONE else View.VISIBLE)
        if (format != null) {
            views.setCharSequence(R.id.widget_clock, "setFormat12Hour", format.first)
            views.setCharSequence(R.id.widget_clock, "setFormat24Hour", format.second)
        }
    }

    private fun formatsThatFit(context: Context, availablePx: Int): Pair<String, String>? {
        val density = context.resources.displayMetrics.density
        val width = availablePx - ceil(MARGINS_DP * density).toInt()
        if (width <= 0) return null
        val locale = context.resources.configuration.locales[0]
        val time12 = DateFormat.getBestDateTimePattern(locale, "hm")
        val time24 = DateFormat.getBestDateTimePattern(locale, "Hm")
        val date = DateFormat.getBestDateTimePattern(locale, "MMMd")
        val sample = Calendar.getInstance().apply { set(2024, Calendar.JANUARY, 28, 11, 58) }
        val samples = listOf(
            DateFormat.format(time12, sample),
            DateFormat.format(time12, sample.apply { set(Calendar.HOUR_OF_DAY, 23) }),
            DateFormat.format(time24, sample),
        )
        val paint = TextView(context).apply { textSize = TEXT_SP }.paint
        val timeWidth = samples.maxOf { paint.measureText(it.toString()) }
        if (timeWidth > width) return null
        val dateWidth = (Calendar.JANUARY..Calendar.DECEMBER).maxOf { month ->
            sample.set(Calendar.MONTH, month)
            paint.measureText(DateFormat.format(date, sample).toString())
        }
        return if (timeWidth + paint.measureText(SEPARATOR) + dateWidth <= width) {
            "$time12'$SEPARATOR'$date" to "$time24'$SEPARATOR'$date"
        } else {
            time12 to time24
        }
    }
}
