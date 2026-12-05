package app.cleartray

import android.content.SharedPreferences
import android.util.TypedValue
import android.widget.RemoteViews

/**
 * Appearance › Widget text, published by Flutter through home_widget
 * (`HomeWidgetBridgeImpl.widgetTextKey`). Standard keeps the original layouts
 * untouched. Compact uses smaller sp text, so the system font scale still
 * applies, and shorter row layouts, so more tasks fit.
 */
internal object WidgetTextSize {
    const val KEY = "widget_text"

    fun compact(data: SharedPreferences): Boolean =
        runCatching { data.getString(KEY, null) == "compact" }.getOrDefault(false)

    /** Header titles: Today 16sp and Inbox list 15sp in Standard. */
    const val TODAY_HEADER_SP = 15f
    const val INBOX_HEADER_SP = 14f

    /** Count widget: 20sp count and 14sp label in Standard; buttons use the host default. */
    const val COUNT_SP = 17f
    const val COUNT_LABEL_SP = 12.5f
    const val COUNT_BUTTON_SP = 12.5f

    fun RemoteViews.setSp(viewId: Int, sp: Float) =
        setTextViewTextSize(viewId, TypedValue.COMPLEX_UNIT_SP, sp)
}
