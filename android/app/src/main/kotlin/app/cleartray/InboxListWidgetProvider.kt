package app.cleartray

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.BroadcastReceiver
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.util.Log
import android.util.SizeF
import android.util.TypedValue
import android.view.LayoutInflater
import android.view.View
import android.widget.RemoteViews
import android.widget.TextView
import kotlin.math.roundToInt
import androidx.core.os.BundleCompat
import es.antonborri.home_widget.HomeWidgetPlugin
import es.antonborri.home_widget.HomeWidgetProvider
import app.cleartray.WidgetTextSize.setSp
import org.json.JSONArray
import org.json.JSONObject
import java.text.NumberFormat

/** A separate widget provider keeps existing count-only installations private. */
class InboxListWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) = tryRefresh {
        render(context, appWidgetManager, appWidgetIds, widgetData)
    }

    override fun onDisabled(context: Context) {
        InboxFontScaleJob.cancel(context)
    }

    override fun onAppWidgetOptionsChanged(
        context: Context, appWidgetManager: AppWidgetManager, appWidgetId: Int, newOptions: Bundle,
    ) = tryRefresh {
        render(context, appWidgetManager, intArrayOf(appWidgetId), HomeWidgetPlugin.getData(context))
    }

    internal data class Row(
        val id: String,
        val title: String,
        val queuedCapture: Boolean = false,
    )
    internal data class Snapshot(
        val count: Int?,
        val rows: List<Row>,
        val appliedCaptureReceipts: Set<String> = emptySet(),
    ) {
        fun displayedCount(feedback: List<InboxListActions.Feedback>): Int? {
            if (feedback.isEmpty()) return count
            val rowIds = rows.mapTo(mutableSetOf()) { it.id }
            val pending = feedback.count { !it.undoing && it.id in rowIds }
            val restoring = feedback.count { it.undoing && it.id !in rowIds }
            return count?.let { (it - pending + restoring).coerceAtLeast(0) }
        }
    }

    companion object {
        private val handler = Handler(Looper.getMainLooper())
        private var expiryRefresh: Runnable? = null

        // A host or persisted queue can fail after a tap is already durable.
        // Rendering must not prevent acknowledgment or notifying a live app.
        private inline fun tryRefresh(block: () -> Unit) {
            try {
                block()
            } catch (error: Exception) {
                Log.w("TrayzeroWidget", "Could not refresh the Inbox list widget", error)
            }
        }

        fun refreshAll(context: Context) = tryRefresh {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, InboxListWidgetProvider::class.java))
            if (ids.isNotEmpty()) render(context, manager, ids, HomeWidgetPlugin.getData(context))
        }

        // A reactive database snapshot may already include part of a capture batch.
        // Keep showing the durable queue over the last confirmed base until the
        // drain publishes a snapshot that identifies the receipts it incorporates.
        fun publishSnapshot(context: Context, raw: String): Boolean {
            val snapshot = JSONObject(raw)
            val pending = ExternalQueue.pendingCaptures(context)
            if (pending.length() > 0 && !snapshot.has("appliedCaptureReceipts")) return false
            check(HomeWidgetPlugin.getData(context).edit()
                .putString("inbox_snapshot", raw)
                .putInt("inbox_count", snapshot.getInt("count"))
                .commit()) { "Could not save the Inbox widget snapshot" }
            refill = null
            CleartrayInboxWidgetProvider.refresh(context)
            return true
        }

        private data class Refill(val data: SharedPreferences, val published: String?, val snapshot: Snapshot)
        private var refill: Refill? = null

        internal fun readSnapshot(context: Context, data: SharedPreferences): Snapshot {
            val pending = runCatching { ExternalQueue.pendingCaptures(context) }.onFailure {
                Log.w("TrayzeroWidget", "Could not read pending Inbox captures", it)
            }.getOrNull()
            val published = data.getString("inbox_snapshot", null)
            val cached = refill?.takeIf { it.data === data && it.published == published }
            val base = cached?.snapshot ?: storedSnapshot(data)
            if ((base.count ?: 0) <= base.rows.size || published == null) return projectCaptures(base, pending)
            val feedback = InboxListActions.feedback(data)
            val completed = feedback.filterNot { it.undoing }.mapTo(mutableSetOf()) { it.id }
            // Keep a few actionable rows ahead, including after a process restart:
            // a queued completion can refer to an item beyond Flutter's first page.
            val needsPage = feedback.isNotEmpty() && (base.rows.count { it.id !in completed } < 4 ||
                (cached == null && feedback.any { entry -> base.rows.none { it.id == entry.id } }))
            if (!needsPage) return projectCaptures(base, pending)
            val next = try {
                InboxWidgetPage.read(context, feedback, pending, base.appliedCaptureReceipts)
            } catch (error: android.database.sqlite.SQLiteException) {
                Log.w("TrayzeroWidget", "Could not read the next Inbox page", error)
                null
            } ?: return projectCaptures(base, pending)
            refill = Refill(data, published, next)
            return projectCaptures(next, pending)
        }

        internal fun projectCaptures(data: SharedPreferences, pending: JSONArray?) =
            projectCaptures(storedSnapshot(data), pending)

        private fun projectCaptures(base: Snapshot, pending: JSONArray?): Snapshot {
            val applied = base.appliedCaptureReceipts
            val existingIds = base.rows.mapTo(mutableSetOf()) { it.id }
            val incoming = mutableListOf<Row>()
            if (pending != null) for (i in pending.length() - 1 downTo 0) {
                val entry = pending.optJSONObject(i) ?: continue
                val receipt = entry.optString("receipt")
                val text = entry.optString("text").trim()
                if (receipt.isEmpty() || text.isEmpty() || receipt in applied) continue
                val id = "widget-capture-$receipt"
                if (existingIds.add(id)) incoming.add(Row(id, captureTitle(text), queuedCapture = true))
            }
            val count = when {
                pending == null && base.count == 0 -> null
                base.count != null -> base.count + incoming.size
                incoming.isNotEmpty() -> incoming.size
                else -> null
            }
            return Snapshot(count, incoming + base.rows)
        }

        // Match the eventual item title from DrainExternalQueue._capture.
        private fun captureTitle(text: String): String {
            if (text.length <= 120) return text
            val end = if (text[116].isHighSurrogate()) 116 else 117
            return text.substring(0, end) + "…"
        }

        private fun storedSnapshot(data: SharedPreferences): Snapshot {
            val raw = data.getString("inbox_snapshot", null)
            if (raw != null) {
                val snapshot = runCatching { JSONObject(raw) }.getOrNull()
                if (snapshot != null && snapshot.optInt("v") == 1) {
                    val items = snapshot.optJSONArray("items")
                    val rows = (0 until (items?.length() ?: 0)).mapNotNull { i ->
                        val item = items?.optJSONObject(i) ?: return@mapNotNull null
                        val id = item.optString("id").takeIf { it.isNotEmpty() } ?: return@mapNotNull null
                        Row(id, item.optString("title"))
                    }
                    val applied = snapshot.optJSONArray("appliedCaptureReceipts")?.let { receipts ->
                        (0 until receipts.length()).mapTo(mutableSetOf(), receipts::getString)
                    }.orEmpty()
                    return Snapshot(snapshot.optInt("count").coerceAtLeast(rows.size), rows, applied)
                }
            }
            return Snapshot(if (data.contains("inbox_count")) data.getInt("inbox_count", 0) else null,
                emptyList())
        }

        internal fun displayRows(rows: List<Row>, feedback: List<InboxListActions.Feedback>): List<Row> {
            val completed = feedback.filterNot { it.undoing }.mapTo(mutableSetOf()) { it.id }
            return orderedRows(rows, feedback).filterNot { it.id in completed }
        }

        // Save positions in the complete Inbox order so successive Undos can
        // restore it even after Flutter has published a snapshot without those items.
        internal fun orderedRows(rows: List<Row>, feedback: List<InboxListActions.Feedback>): List<Row> {
            val present = rows.mapTo(mutableSetOf()) { it.id }
            val result = rows.toMutableList()
            val newCaptures = rows.takeWhile { it.queuedCapture }.size
            feedback.filterNot { it.id in present }.sortedBy { it.position }.forEach { entry ->
                result.add(entry.position.coerceIn(newCaptures, result.size), Row(entry.id, entry.title))
            }
            return result
        }

        private fun render(context: Context, manager: AppWidgetManager, ids: IntArray, data: SharedPreferences) {
            // Recover the non-persisted watch on the first widget update after
            // a reboot or force-stop, including updates published by the app.
            InboxFontScaleJob.watch(context)
            val snapshot = readSnapshot(context, data)
            val now = System.currentTimeMillis()
            val feedback = InboxListActions.feedback(data, now)
            val rows = displayRows(snapshot.rows, feedback)
            val count = snapshot.displayedCount(feedback)
            // Feedback is persisted in tap order, independent of Inbox sort order and timeout length.
            val lastUndo = feedback.lastOrNull { !it.undoing && it.expires > now }
            val compact = WidgetTextSize.compact(data)
            val clock = WidgetClock.enabled(data)
            ids.forEach { id ->
                val options = manager.getAppWidgetOptions(id)
                fun atSize(size: SizeF) = views(context, rows, count, size, lastUndo, compact, clock)
                val remoteViews = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                    val sizes = BundleCompat.getParcelableArrayList(
                        options, AppWidgetManager.OPTION_APPWIDGET_SIZES, SizeF::class.java)
                    // RemoteViews accepts at most 16 layouts in its size map.
                    if (sizes != null && sizes.size in 1..16) {
                        RemoteViews(sizes.associateWith(::atSize))
                    } else legacySizes(options, ::atSize)
                } else legacySizes(options, ::atSize)
                manager.updateAppWidget(id, remoteViews)
            }
            expiryRefresh?.let(handler::removeCallbacks)
            val nextExpiry = feedback.map { it.expires }.filter { it > now }.minOrNull()
            val app = context.applicationContext
            val alarm = app.getSystemService(AlarmManager::class.java)
            val refresh = PendingIntent.getBroadcast(app, 0, Intent(app, InboxListActionReceiver::class.java)
                .setAction(InboxListActionReceiver.ACTION_REFRESH), PendingIntent.FLAG_IMMUTABLE)
            if (nextExpiry == null) {
                alarm.cancel(refresh)
                expiryRefresh = null
            } else {
                // The launcher can outlive our process and its in-process timer.
                expiryRefresh = Runnable { refreshAll(app) }.also { callback ->
                    handler.postDelayed(callback, (nextExpiry - System.currentTimeMillis()).coerceAtLeast(1L))
                }
                // A cached process can be frozen before the 30s timer runs.
                // Use Trayzero's existing reminder permission when available.
                if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S || alarm.canScheduleExactAlarms()) {
                    try {
                        alarm.setExact(AlarmManager.RTC, nextExpiry, refresh)
                        return
                    } catch (_: SecurityException) {
                        // Exact alarm access can be revoked between the check and scheduling.
                    }
                }
                alarm.set(AlarmManager.RTC, nextExpiry, refresh)
            }
        }

        private fun legacySizes(options: Bundle, views: (SizeF) -> RemoteViews): RemoteViews {
            val min = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT, 180)
            val max = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT, min)
            val minWidth = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, 250)
            val maxWidth = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_WIDTH, minWidth)
            val portrait = views(SizeF(minWidth.toFloat(), max.toFloat()))
            return if (max > min || maxWidth > minWidth) {
                RemoteViews(views(SizeF(maxWidth.toFloat(), min.toFloat())), portrait)
            } else portrait
        }

        internal fun views(
            context: Context, rows: List<Row>, count: Int?, size: SizeF,
            lastUndo: InboxListActions.Feedback? = null, compact: Boolean = false, clock: Boolean = false,
        ): RemoteViews {
            val inbox = LaunchLinks.pendingIntent(context, "cleartray://inbox")
            val header = buildString {
                append(context.getString(R.string.inbox_widget_inbox))
                if (count != null) append(" · ").append(NumberFormat.getIntegerInstance().format(count))
            }
            // Header and footer have 48dp touch targets. Rows are 48dp tall, or
            // 36dp with compact widget text.
            val fontScale = context.resources.configuration.fontScale
            val rowHeight = if (compact) 36 else 48
            val available = size.height - 8 - 48
            val slots = (available / rowHeight).toInt().coerceAtLeast(0)
            val showProcess = ((count ?: 0) > 0) &&
                available >= 48 + (if (rows.isEmpty()) 0 else rowHeight)
            val compactCapture = size.width < 230 * fontScale
            val processInHeader = compactCapture && showProcess && rows.size >= slots &&
                compactHeaderFits(context, header, size.width, compact = compact)
            val processInFooter = showProcess && !processInHeader
            val capacity = if (processInFooter) {
                ((available - 48) / rowHeight).toInt().coerceAtLeast(0)
            } else slots
            val colors = WidgetColors(context)
            return RemoteViews(context.packageName, R.layout.trayzero_inbox_list_widget).apply {
                colors.bind(this)
                colors.highlight(this, R.id.inbox_list_header)
                colors.highlight(this, R.id.inbox_list_header_process)
                colors.highlight(this, R.id.inbox_list_process)
                colors.label(this, R.id.inbox_list_clear, secondary = true)
                colors.highlight(this, R.id.inbox_list_header_undo, icon = true)
                // Keep Process and the checkboxes in place when Undo expires. Use
                // the count alone if the compact header needs room for Undo.
                val countOnly = processInHeader && lastUndo != null && count != null &&
                    !compactHeaderFits(context, header, size.width, withUndo = true, compact = compact)
                setTextViewText(R.id.inbox_list_header,
                    if (countOnly) NumberFormat.getIntegerInstance().format(count) else header)
                val density = context.resources.displayMetrics.density
                val start = (6 * density).roundToInt()
                val end = ((if (lastUndo == null) 4 else 52) * density).roundToInt()
                val rtl = context.resources.configuration.layoutDirection == View.LAYOUT_DIRECTION_RTL
                setViewPadding(R.id.inbox_list_header, if (rtl) end else start, 0, if (rtl) start else end, 0)
                if (compact) setSp(R.id.inbox_list_header, WidgetTextSize.INBOX_HEADER_SP)
                setContentDescription(R.id.inbox_list_open, header)
                setOnClickPendingIntent(R.id.inbox_list_open, inbox)
                val captureLabel = context.getString(R.string.inbox_widget_capture)
                val visibleCaptureLabel = if (compactCapture) "+" else captureLabel
                setTextViewText(R.id.inbox_list_capture, visibleCaptureLabel)
                if (clock) {
                    val available = headerSpace(
                        context, header, size.width, visibleCaptureLabel, processInHeader,
                        withUndo = true, compact = compact,
                    )
                    WidgetClock.bind(context, this, available)
                } else {
                    setViewVisibility(R.id.widget_clock, View.GONE)
                }
                setViewVisibility(R.id.inbox_list_header_undo, if (lastUndo != null) View.VISIBLE else View.INVISIBLE)
                if (lastUndo != null) {
                    setContentDescription(R.id.inbox_list_header_undo,
                        context.getString(R.string.inbox_list_widget_undo_item, lastUndo.title))
                    setOnClickPendingIntent(R.id.inbox_list_header_undo,
                        InboxListActionReceiver.intent(context, lastUndo.id, lastUndo.token))
                }
                setContentDescription(R.id.inbox_list_capture, captureLabel)
                setOnClickPendingIntent(R.id.inbox_list_capture, WidgetCaptureActivity.pendingIntent(context))
                removeAllViews(R.id.inbox_list_rows)
                rows.take(capacity).forEach { addView(R.id.inbox_list_rows, rowViews(context, it, compact, colors)) }
                val process = LaunchLinks.pendingIntent(context, "cleartray://process")
                setViewVisibility(R.id.inbox_list_header_process, if (processInHeader) View.VISIBLE else View.GONE)
                setOnClickPendingIntent(R.id.inbox_list_header_process, process)
                setViewVisibility(R.id.inbox_list_process, if (processInFooter) View.VISIBLE else View.GONE)
                setOnClickPendingIntent(R.id.inbox_list_process, process)
                val clear = available >= 48 && rows.isEmpty() && count == 0
                setViewVisibility(R.id.inbox_list_clear, if (clear) View.VISIBLE else View.GONE)
                setOnClickPendingIntent(R.id.inbox_list_clear, inbox)
            }
        }

        // Measure the actual localized labels with the configured fonts, including the
        // Inbox count. Controls must retain a full label and 48dp tap target.
        private fun compactHeaderFits(
            context: Context, title: String, widthDp: Float, withUndo: Boolean = false, compact: Boolean = false,
        ): Boolean = headerSpace(context, title, widthDp, "+", true, withUndo, compact) >= 0

        private fun headerSpace(
            context: Context, title: String, widthDp: Float, capture: String, showProcess: Boolean,
            withUndo: Boolean, compact: Boolean,
        ): Int {
            val header = LayoutInflater.from(context).inflate(R.layout.trayzero_inbox_list_header, null)
            val titleView = header.findViewById<TextView>(R.id.inbox_list_header)
            if (compact) titleView.setTextSize(TypedValue.COMPLEX_UNIT_SP, WidgetTextSize.INBOX_HEADER_SP)
            val processView = header.findViewById<TextView>(R.id.inbox_list_header_process)
            val captureView = header.findViewById<TextView>(R.id.inbox_list_capture)
            titleView.text = title
            captureView.text = capture
            if (showProcess) processView.visibility = View.VISIBLE
            val labels = if (showProcess) listOf(titleView, processView, captureView) else listOf(titleView, captureView)

            val density = context.resources.displayMetrics.density
            val target = (48 * density).roundToInt()
            val unspecified = View.MeasureSpec.makeMeasureSpec(0, View.MeasureSpec.UNSPECIFIED)
            var required = 2 * context.resources.getDimensionPixelSize(R.dimen.inbox_list_horizontal_padding)
            for (label in labels) {
                label.measure(unspecified, unspecified)
                if (label.measuredHeight > target) return -1
                required += if (label == titleView) {
                    (label.measuredWidth + if (withUndo) target else 0).coerceAtLeast(2 * target)
                } else label.measuredWidth.coerceAtLeast(target)
            }
            return (widthDp * density).roundToInt() - required
        }

        private fun rowViews(context: Context, row: Row, compact: Boolean, colors: WidgetColors): RemoteViews =
            (if (compact) RemoteViews(context.packageName, R.layout.trayzero_inbox_list_row_compact)
            else RemoteViews(context.packageName, R.layout.trayzero_inbox_list_row)).apply {
                colors.row(this, R.id.inbox_row_title, R.id.inbox_row_check)
                setTextViewText(R.id.inbox_row_title, row.title)
                setOnClickPendingIntent(R.id.inbox_row_title, LaunchLinks.pendingIntent(context,
                    "cleartray://item?id=${Uri.encode(row.id)}&source=inbox"))
                setContentDescription(R.id.inbox_row_check, context.getString(R.string.today_widget_complete, row.title))
                setOnClickPendingIntent(R.id.inbox_row_check, InboxListActionReceiver.intent(context, row.id))
            }
    }
}

class InboxListActionReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == ACTION_REFRESH) {
            InboxListWidgetProvider.refreshAll(context)
            return
        }
        val uri = intent.data ?: return
        val id = uri.getQueryParameter("id")?.takeIf { it.isNotEmpty() } ?: return
        runCatching {
            val token = uri.getQueryParameter("token")
            val now = System.currentTimeMillis()
            if (InboxListActions.enqueue(context, id, token, now)) {
                if (token == null) {
                    WidgetTapReminders.completed(this, context, id, now)
                } else {
                    WidgetTapReminders.undone(this, context, id, now)
                }
                CleartrayInboxWidgetProvider.refresh(context)
                LaunchLinks.notifyQueueChanged()
            }
        }.onFailure { Log.e("TrayzeroWidget", "Could not apply Inbox widget tap", it) }
    }

    companion object {
        const val ACTION_REFRESH = "app.cleartray.action.REFRESH_INBOX_LIST"

        fun intent(context: Context, id: String, undoToken: String? = null): PendingIntent {
            val uri = Uri.Builder().scheme("cleartray").authority("inbox-action").appendQueryParameter("id", id)
            if (undoToken != null) uri.appendQueryParameter("token", undoToken)
            return PendingIntent.getBroadcast(context, 0,
                Intent(context, InboxListActionReceiver::class.java).setData(uri.build()),
                PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT)
        }
    }
}
