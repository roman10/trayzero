package app.cleartray

import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.os.Build
import android.os.Bundle
import android.util.Log
import android.util.SizeF
import android.view.View
import android.widget.RemoteViews
import androidx.core.os.BundleCompat
import es.antonborri.home_widget.HomeWidgetPlugin
import es.antonborri.home_widget.HomeWidgetProvider
import app.cleartray.WidgetTextSize.setSp
import java.text.NumberFormat

class CleartrayInboxWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        val snapshot = InboxListWidgetProvider.readSnapshot(context, widgetData)
        val count = snapshot.displayedCount(InboxListActions.feedback(widgetData)) ?: 0
        val compactText = WidgetTextSize.compact(widgetData)
        val clock = WidgetClock.enabled(widgetData)
        val compact = views(context, count, wide = false, compactText)
        val wide = views(context, count, wide = true, compactText)
        // At larger font sizes give the localized two-line button more room.
        val wideWidth = 280 * context.resources.configuration.fontScale.coerceIn(1f, 1.25f)
        if (!clock && Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            val responsive = RemoteViews(mapOf(SizeF(0f, 0f) to compact, SizeF(wideWidth, 110f) to wide))
            appWidgetIds.forEach { appWidgetManager.updateAppWidget(it, responsive) }
        } else {
            appWidgetIds.forEach { widgetId ->
                val options = appWidgetManager.getAppWidgetOptions(widgetId)
                fun atSize(size: SizeF): RemoteViews {
                    val fits = size.width >= wideWidth && size.height >= 110
                    return if (clock) views(context, count, fits, compactText, size.width)
                    else if (fits) wide else compact
                }
                val sizes = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                    BundleCompat.getParcelableArrayList(
                        options, AppWidgetManager.OPTION_APPWIDGET_SIZES, SizeF::class.java,
                    )
                } else null
                val minSize = SizeF(
                    options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, 180).toFloat(),
                    options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT).toFloat(),
                )
                val responsive = if (sizes != null && sizes.size in 1..16) {
                    RemoteViews(sizes.associateWith(::atSize))
                } else if (clock) {
                    val portrait = SizeF(minSize.width, options.getInt(
                        AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT, minSize.height.toInt(),
                    ).toFloat())
                    val landscape = SizeF(options.getInt(
                        AppWidgetManager.OPTION_APPWIDGET_MAX_WIDTH, minSize.width.toInt(),
                    ).toFloat(), minSize.height)
                    if (landscape == portrait) atSize(portrait)
                    else RemoteViews(atSize(landscape), atSize(portrait))
                } else atSize(minSize)
                appWidgetManager.updateAppWidget(widgetId, responsive)
            }
        }
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: Bundle
    ) {
        val data = HomeWidgetPlugin.getData(context)
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S || WidgetClock.enabled(data)) {
            onUpdate(context, appWidgetManager, intArrayOf(appWidgetId), data)
        }
    }

    internal fun views(
        context: Context, count: Int, wide: Boolean, compactText: Boolean = false, clockWidth: Float? = null,
    ) =
        RemoteViews(context.packageName, R.layout.cleartray_inbox_widget).apply {
            val colors = WidgetColors(context, countWidget = true)
            colors.bind(this)
            setTextColor(R.id.widget_count, colors.text)
            setTextColor(R.id.widget_label, colors.text)
            setTextColor(R.id.widget_process_button, colors.text)
            setInt(R.id.widget_process_button, "setBackgroundResource",
                if (colors.text == android.graphics.Color.WHITE) R.drawable.widget_secondary_button_background
                else R.drawable.widget_secondary_button_dark)
            if (compactText) {
                setSp(R.id.widget_count, WidgetTextSize.COUNT_SP)
                setSp(R.id.widget_label, WidgetTextSize.COUNT_LABEL_SP)
                setSp(R.id.widget_capture_button, WidgetTextSize.COUNT_BUTTON_SP)
                setSp(R.id.widget_process_button, WidgetTextSize.COUNT_BUTTON_SP)
            }
            val countText = NumberFormat.getIntegerInstance().format(count)
            setTextViewText(R.id.widget_count, countText)
            if (clockWidth != null) {
                val countSp = if (compactText) WidgetTextSize.COUNT_SP else 20f
                val labelSp = if (compactText) WidgetTextSize.COUNT_LABEL_SP else 14f
                val reserved = WidgetClock.labelWidth(context, countText, countSp, bold = true) +
                    WidgetClock.labelWidth(context, context.getString(R.string.inbox_widget_inbox), labelSp)
                val available = ((clockWidth - 30) * context.resources.displayMetrics.density).toInt() - reserved
                WidgetClock.bind(context, this, available)
            } else {
                setViewVisibility(R.id.widget_clock, View.GONE)
            }
            setContentDescription(R.id.widget_root, context.getString(R.string.inbox_widget_open, count))

            setOnClickPendingIntent(R.id.widget_capture_button, WidgetCaptureActivity.pendingIntent(context))
            setViewVisibility(R.id.widget_process_button, if (wide && count > 0) View.VISIBLE else View.GONE)
            setOnClickPendingIntent(
                R.id.widget_process_button,
                LaunchLinks.pendingIntent(context, "cleartray://process")
            )
            setOnClickPendingIntent(R.id.widget_root, LaunchLinks.pendingIntent(context, "cleartray://inbox"))
        }

    companion object {
        fun requestPin(context: Context): Boolean {
            if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return false
            val manager = AppWidgetManager.getInstance(context)
            if (!manager.isRequestPinAppWidgetSupported) return false
            val provider = ComponentName(context, CleartrayInboxWidgetProvider::class.java)
            return manager.requestPinAppWidget(provider, null, null)
        }

        fun refresh(context: Context) {
            InboxListWidgetProvider.refreshAll(context)
            runCatching { TodayWidgetProvider.refreshAll(context) }
                .onFailure { Log.w("TrayzeroWidget", "Could not refresh the Today widget", it) }
            runCatching {
                val provider = ComponentName(context, CleartrayInboxWidgetProvider::class.java)
                val ids = AppWidgetManager.getInstance(context).getAppWidgetIds(provider)
                if (ids.isNotEmpty()) {
                    context.sendBroadcast(Intent(AppWidgetManager.ACTION_APPWIDGET_UPDATE)
                        .setComponent(provider)
                        .putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, ids))
                }
            }.onFailure { Log.w("TrayzeroWidget", "Could not refresh the Inbox widget", it) }
        }
    }
}
