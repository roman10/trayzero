package app.cleartray

import android.content.Context
import android.graphics.Color
import android.os.Build
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetPlugin
import org.json.JSONObject

/** Shared by all sizes, including the rows rebuilt after a completion or undo. */
internal class WidgetColors(private val context: Context, private val countWidget: Boolean = false) {
    companion object {
        private const val KEY = "widget_colors"

        fun save(context: Context, value: String) {
            val data = HomeWidgetPlugin.getData(context)
            if (data.getString(KEY, null) == value) return
            check(data.edit().putString(KEY, value).commit())
            CleartrayInboxWidgetProvider.refresh(context)
        }
    }

    private val settings = runCatching {
        JSONObject(HomeWidgetPlugin.getData(context).getString(KEY, null) ?: "{}")
    }.getOrElse { JSONObject() }
    private val opacity = settings.optInt("opacity", 100).coerceIn(0, 100)
    private val background = settings.optString("background", "auto")
    private val foreground = settings.optString("foreground", "auto")

    // Match the Appearance preview. At high opacity the panel determines contrast,
    // even when a previously selected wallpaper color would disappear against it.
    private val automatic = foreground == "auto" || opacity >= 75
    private val themed = !countWidget && background == "auto"
    private val dark = when (background) {
        "light" -> false
        "dark" -> true
        else -> countWidget || Color.luminance(context.getColor(R.color.today_widget_surface)) < 0.5f
    }
    private val surface = when {
        countWidget && background == "auto" -> 0xff923d11.toInt()
        dark -> 0xff1e1e1e.toInt()
        else -> Color.WHITE
    }
    val text = when {
        !automatic -> if (foreground == "light") Color.WHITE else 0xff1f2937.toInt()
        !dark -> 0xff1f2937.toInt()
        countWidget -> Color.WHITE
        else -> 0xfff3f4f6.toInt()
    }
    private val muted = (text and 0xffffff) or 0x80000000.toInt()
    private val accent = if (dark) 0xfff08a4b.toInt() else 0xffc2531b.toInt()

    // Launchers can reapply the same RemoteViews after a theme change without
    // asking the provider to render again. Resolve Auto in the host when possible.
    private fun color(views: RemoteViews, id: Int, method: String, value: Int, resource: Int) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S && themed && resource != 0) {
            views.setColor(id, method, resource)
        } else {
            views.setInt(id, method, value)
        }
    }

    fun label(views: RemoteViews, id: Int, secondary: Boolean = false) {
        val dim = secondary && opacity == 100 && foreground == "auto"
        val resource = when {
            !automatic -> 0
            dim -> R.color.today_widget_text_muted
            else -> R.color.today_widget_text
        }
        color(views, id, "setTextColor", if (dim) muted else text, resource)
    }

    fun highlight(views: RemoteViews, id: Int, icon: Boolean = false) {
        val branded = opacity == 100 && foreground == "auto"
        val resource = when {
            !automatic -> 0
            branded -> R.color.today_widget_accent
            else -> R.color.today_widget_text
        }
        val method = if (icon) "setColorFilter" else "setTextColor"
        color(views, id, method, if (branded) accent else text, resource)
    }

    fun bind(views: RemoteViews) {
        color(views, R.id.widget_surface, "setColorFilter", surface, R.color.today_widget_surface)
        views.setInt(R.id.widget_surface, "setImageAlpha", (opacity * 255 + 50) / 100)
        label(views, R.id.widget_clock)
    }

    fun row(views: RemoteViews, title: Int, check: Int, pending: Boolean = false) {
        label(views, title, secondary = pending)
        highlight(views, check, icon = true)
    }
}
