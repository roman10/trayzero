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
import android.view.View
import android.view.accessibility.AccessibilityManager
import android.widget.RemoteViews
import androidx.core.os.BundleCompat
import es.antonborri.home_widget.HomeWidgetPlugin
import es.antonborri.home_widget.HomeWidgetProvider
import app.cleartray.WidgetTextSize.setSp
import org.json.JSONObject
import java.time.Instant
import java.time.ZoneId

/** Renders today's focused items and overlays completions queued by the widget. */
class TodayWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        render(context, appWidgetManager, appWidgetIds, widgetData)
    }

    override fun onDisabled(context: Context) {
        scheduleExpiry(context, null)
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: Bundle
    ) {
        val data = HomeWidgetPlugin.getData(context)
        val snapshot = readSnapshot(context, data)
        scheduleExpiry(context, snapshot.expiry)
        appWidgetManager.updateAppWidget(
            appWidgetId, resize(context, snapshot, newOptions, WidgetTextSize.compact(data)))
    }

    companion object {
        fun refreshAll(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, TodayWidgetProvider::class.java))
            if (ids.isNotEmpty()) render(context, manager, ids, HomeWidgetPlugin.getData(context))
        }

        private fun render(
            context: Context,
            manager: AppWidgetManager,
            widgetIds: IntArray,
            data: SharedPreferences
        ) {
            val snapshot = readSnapshot(context, data)
            val compact = WidgetTextSize.compact(data)
            scheduleExpiry(context, snapshot.expiry)
            widgetIds.forEach { widgetId ->
                val options = manager.getAppWidgetOptions(widgetId)
                manager.updateAppWidget(widgetId, resize(context, snapshot, options, compact))
            }
        }

        private val handler = Handler(Looper.getMainLooper())
        private var scheduledExpiry: Runnable? = null

        // The handler updates a live widget promptly. The non-wakeup RTC alarm
        // also expires a cold widget when the device is in use.
        private fun scheduleExpiry(context: Context, expiry: Long?) {
            scheduledExpiry?.let(handler::removeCallbacks)
            val app = context.applicationContext
            val alarm = app.getSystemService(AlarmManager::class.java)
            val intent = PendingIntent.getBroadcast(app, 0,
                Intent(app, TodayWidgetActionReceiver::class.java).setAction(TodayWidgetActionReceiver.ACTION_REFRESH),
                PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT)
            if (expiry == null) {
                alarm.cancel(intent)
                scheduledExpiry = null
            } else {
                scheduledExpiry = Runnable { refreshAll(app) }.also {
                    handler.postDelayed(it, (expiry - System.currentTimeMillis()).coerceAtLeast(0))
                }
                if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S || alarm.canScheduleExactAlarms()) {
                    try {
                        alarm.setExact(AlarmManager.RTC, expiry, intent)
                        return
                    } catch (_: SecurityException) {
                        // Exact alarm access can change while scheduling.
                    }
                }
                alarm.set(AlarmManager.RTC, expiry, intent)
            }
        }

        internal fun localDay(now: Long = System.currentTimeMillis()) =
            Instant.ofEpochMilli(now).atZone(ZoneId.systemDefault()).toLocalDate().toString()

        internal fun readSnapshot(
            context: Context, data: SharedPreferences, now: Long = System.currentTimeMillis(),
        ): Snapshot {
            val local = Instant.ofEpochMilli(now).atZone(ZoneId.systemDefault())
            val today = local.toLocalDate().toString()
            val snapshot = data.getString(ExternalQueue.SNAPSHOT_KEY, null)
                ?.let { runCatching { JSONObject(it) }.getOrNull() }
                ?: return Snapshot(emptyList(), 0, 0)
            // Today turned off in settings: checked before the day, so the
            // widget keeps saying so however long the app stays closed.
            if (snapshot.optBoolean("off")) return Snapshot(emptyList(), 0, 0, EmptyAction.TURN_ON)
            val midnight = local.toLocalDate().plusDays(1).atStartOfDay(local.zone).toInstant().toEpochMilli()
            if (snapshot.optString("day") != today) {
                val candidate = try {
                    TodayWidgetPage.nextPlanCandidate(context, data, midnight)
                } catch (error: android.database.sqlite.SQLiteException) {
                    Log.w("TrayzeroWidget", "Could not read morning plan candidates", error)
                    null
                }
                if (candidate == null || candidate <= now) return Snapshot(emptyList(), 0, 0)
                return Snapshot(emptyList(), 0, 0, inboxAction(context, data), expiry = minOf(candidate, midnight))
            }
            val pending = ExternalQueue.pendingCompletionIds(context)
            val items = snapshot.optJSONArray("items")
            val rows = (0 until (items?.length() ?: 0)).mapNotNull { index ->
                val row = items?.optJSONObject(index) ?: return@mapNotNull null
                val id = row.optString("id").takeIf { it.isNotEmpty() } ?: return@mapNotNull null
                Row(id, row.optString("title"), id in pending)
            }
            // The first Inbox capture can arrive while Flutter is closed.
            val emptyAction = if (snapshot.optBoolean("emptyPlan")) {
                inboxAction(context, data)
            } else EmptyAction.PLAN
            val base = Snapshot(rows, snapshot.optInt("more"), snapshot.optInt("done"), emptyAction)
            val feedback = TodayWidgetActions.feedback(data, today, now)
            val page = if (base.more > 0 && feedback.isNotEmpty()) {
                try {
                    TodayWidgetPage.read(context, base, feedback, pending, now, snapshot.optBoolean("priorityFirst"))
                } catch (error: android.database.sqlite.SQLiteException) {
                    Log.w("TrayzeroWidget", "Could not read the next Today page", error)
                    null
                }
            } else null
            val projected = project(page ?: base, feedback, now)
            return projected.copy(expiry = minOf(projected.expiry ?: midnight, midnight))
        }

        private fun inboxAction(context: Context, data: SharedPreferences): EmptyAction {
            val inbox = InboxListWidgetProvider.readSnapshot(context, data)
            return when (inbox.displayedCount(InboxListActions.feedback(data))) {
                null -> EmptyAction.PLAN
                0 -> EmptyAction.CAPTURE
                else -> EmptyAction.PROCESS
            }
        }

        internal fun project(base: Snapshot, feedback: List<TodayWidgetActions.Feedback>, now: Long): Snapshot {
            if (feedback.isEmpty()) return base
            val byId = base.rows.associateBy { it.id }
            val changed = feedback.filterNot { it.undoing }.map { it.id }.toSet()
            val rows = base.rows.filterNot { it.id in changed }.toMutableList()
            var done = base.done
            for (entry in feedback.sortedBy { it.position }) {
                val original = byId[entry.id]
                if (entry.undoing) {
                    if (original == null) {
                        done--
                        rows.add(entry.position.coerceIn(0, rows.size), Row(entry.id, entry.title))
                    }
                } else {
                    if (original != null) done++
                    if (now < entry.expires) {
                        rows.add(entry.position.coerceIn(0, rows.size),
                            Row(entry.id, entry.title, undoToken = entry.token))
                    }
                }
            }
            val expiry = feedback.filter { !it.undoing && it.expires > now }.minOfOrNull { it.expires }
            val latestUndo = feedback.lastOrNull { !it.undoing && now < it.expires }
            return base.copy(rows = rows, done = done.coerceAtLeast(0), expiry = expiry, latestUndoToken = latestUndo?.token)
        }

        private fun resize(context: Context, snapshot: Snapshot, options: Bundle, compact: Boolean): RemoteViews {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                val sizes = BundleCompat.getParcelableArrayList(
                    options, AppWidgetManager.OPTION_APPWIDGET_SIZES, SizeF::class.java
                )
                if (!sizes.isNullOrEmpty()) {
                    return RemoteViews(sizes.associateWith { viewsAtHeight(context, snapshot, it.height, compact) })
                }
            }
            // Older hosts report a range. The shorter height is for landscape,
            // and the taller height is for portrait.
            val minHeight = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT)
            val maxHeight = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT)
            val landscape = viewsAtHeight(context, snapshot, minHeight.toFloat(), compact)
            return if (maxHeight > minHeight) {
                RemoteViews(landscape, viewsAtHeight(context, snapshot, maxHeight.toFloat(), compact))
            } else {
                landscape
            }
        }

        internal fun viewsAtHeight(
            context: Context, snapshot: Snapshot, height: Float, compact: Boolean = false,
        ): RemoteViews {
            val res = context.resources
            val heightPx = if (height > 0) {
                (height * res.displayMetrics.density).toInt()
            } else {
                res.getDimensionPixelSize(R.dimen.today_widget_min_height)
            }
            val padding = res.getDimensionPixelSize(R.dimen.today_widget_vertical_padding)
            // The header grows with the font scale (wrap_content, 26dp minimum).
            val header = (res.getDimensionPixelSize(R.dimen.today_widget_header_height) *
                maxOf(1f, res.configuration.fontScale)).toInt()
            // Undo and the plan button keep a 48dp target in both text sizes.
            val target = res.getDimensionPixelSize(R.dimen.today_widget_row_height)
            val row = if (compact) {
                res.getDimensionPixelSize(R.dimen.today_widget_row_height_compact)
            } else target
            val overflow = res.getDimensionPixelSize(R.dimen.today_widget_overflow_height)
            val tasks = snapshot.rows.filter { it.undoToken == null }
            val total = tasks.size + snapshot.more
            val latest = snapshot.latestUndoToken?.let { token -> snapshot.rows.find { it.undoToken == token } }
            // Keep the header tall enough for Undo even after it expires. Its timer
            // must never move a checkbox onto the location of a different task.
            val headerHeight = if (total > 0 || snapshot.done > 0) target else header
            val available = heightPx - 2 * padding
            val capacity = ((available - headerHeight) / row).coerceAtLeast(0)
            val slots = if (total > capacity) {
                ((available - maxOf(headerHeight, header + overflow)) / row).coerceAtLeast(0)
            } else capacity
            val displayRows = tasks.take(slots)
            val pending = snapshot.rows.count { it.pending }
            val status = when {
                pending > 0 -> context.getString(R.string.today_widget_pending, pending)
                snapshot.done > 0 -> context.getString(R.string.today_widget_done, snapshot.done)
                else -> ""
            }
            val more = total - displayRows.size
            val openToday = LaunchLinks.pendingIntent(context, "cleartray://today")

            return RemoteViews(context.packageName, R.layout.trayzero_today_widget).apply {
                setOnClickPendingIntent(R.id.today_header, openToday)
                if (compact) setSp(R.id.today_title, WidgetTextSize.TODAY_HEADER_SP)
                setTextViewText(R.id.today_status, status)

                removeAllViews(R.id.today_rows)
                for (item in displayRows) {
                    addView(R.id.today_rows, rowViews(context, item, compact))
                }

                val moreLabel = context.getString(R.string.today_widget_more, more)
                setInt(R.id.today_header_controls, "setMinimumHeight", headerHeight)
                setViewVisibility(R.id.today_header_undo, if (latest != null) View.VISIBLE else View.GONE)
                latest?.let { bindUndo(context, R.id.today_header_undo, it) }
                setViewVisibility(R.id.today_more, if (more > 0) View.VISIBLE else View.GONE)
                setTextViewText(R.id.today_more, moreLabel)
                setOnClickPendingIntent(R.id.today_more, openToday)

                setViewVisibility(R.id.today_empty, if (total == 0) View.VISIBLE else View.GONE)
                // A compact, finished widget already shows the done count in its
                // header. Give its remaining height to the next action.
                val compactDone = snapshot.done > 0 && available - headerHeight < target + header
                setViewVisibility(R.id.today_empty_title, if (compactDone) View.GONE else View.VISIBLE)
                val action = snapshot.emptyAction
                setTextViewText(
                    R.id.today_empty_title,
                    context.getString(
                        when {
                            action == EmptyAction.TURN_ON -> R.string.today_widget_off
                            snapshot.done > 0 -> R.string.today_widget_all_done
                            else -> R.string.today_widget_empty
                        }
                    )
                )
                setTextViewText(R.id.today_plan_button, context.getString(action.label))
                setOnClickPendingIntent(R.id.today_plan_button, when (action) {
                    EmptyAction.PLAN -> LaunchLinks.pendingIntent(context, "cleartray://plan")
                    EmptyAction.PROCESS -> LaunchLinks.pendingIntent(context, "cleartray://process")
                    EmptyAction.CAPTURE -> WidgetCaptureActivity.pendingIntent(context)
                    EmptyAction.TURN_ON -> LaunchLinks.pendingIntent(context, "cleartray://settings")
                })
            }
        }

        private fun rowViews(context: Context, row: Row, compact: Boolean): RemoteViews =
            (if (compact) RemoteViews(context.packageName, R.layout.trayzero_today_widget_row_compact)
            else RemoteViews(context.packageName, R.layout.trayzero_today_widget_row)).apply {
                setTextViewText(R.id.today_row_title, row.title)
                setOnClickPendingIntent(
                    R.id.today_row_title,
                    LaunchLinks.pendingIntent(context, "cleartray://item?id=${Uri.encode(row.id)}")
                )
                setContentDescription(
                    R.id.today_row_check,
                    context.getString(
                        if (row.pending) R.string.today_widget_completion_pending
                        else R.string.today_widget_complete,
                        row.title
                    )
                )
                if (row.pending) {
                    setTextColor(R.id.today_row_title, context.getColor(R.color.today_widget_text_muted))
                    setImageViewResource(R.id.today_row_check, R.drawable.ic_widget_check_done)
                } else {
                    setOnClickPendingIntent(R.id.today_row_check, completeIntent(context, row.id))
                }
            }

        private fun RemoteViews.bindUndo(context: Context, viewId: Int, row: Row) {
            setContentDescription(viewId, context.getString(R.string.inbox_list_widget_undo_item, row.title))
            val intent = Intent(context, TodayWidgetActionReceiver::class.java)
                .setAction(TodayWidgetActionReceiver.ACTION_UNDO)
                .setData(Uri.Builder().scheme("cleartray").authority("today-undo")
                    .appendQueryParameter("id", row.id).appendQueryParameter("token", row.undoToken).build())
            setOnClickPendingIntent(viewId, PendingIntent.getBroadcast(context, 0, intent,
                PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT))
        }

        private fun completeIntent(context: Context, id: String): PendingIntent {
            val intent = Intent(context, TodayWidgetActionReceiver::class.java)
                .setAction(TodayWidgetActionReceiver.ACTION_COMPLETE)
                // Distinct data keeps one PendingIntent per Item.
                .setData(Uri.parse("cleartray://complete?id=${Uri.encode(id)}"))
                .putExtra(TodayWidgetActionReceiver.EXTRA_ID, id)
            return PendingIntent.getBroadcast(
                context,
                0,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
        }
    }

    internal data class Row(val id: String, val title: String, val pending: Boolean = false, val undoToken: String? = null)
    internal enum class EmptyAction(val label: Int) {
        PLAN(R.string.today_widget_plan),
        PROCESS(R.string.shortcut_process_long),
        CAPTURE(R.string.shortcut_capture_short),
        TURN_ON(R.string.today_widget_turn_on)
    }

    internal data class Snapshot(val rows: List<Row>, val more: Int, val done: Int,
        val emptyAction: EmptyAction = EmptyAction.PLAN, val expiry: Long? = null, val latestUndoToken: String? = null)
}

/**
 * Not exported: only this app's widget PendingIntents can complete Items.
 * Queues the tap for the app, re-renders optimistically, and pokes a live app.
 */
class TodayWidgetActionReceiver : BroadcastReceiver() {
    companion object {
        const val ACTION_COMPLETE = "app.cleartray.action.COMPLETE_TODAY_ITEM"
        const val ACTION_UNDO = "app.cleartray.action.UNDO_TODAY_ITEM"
        const val ACTION_REFRESH = "app.cleartray.action.REFRESH_TODAY"
        const val EXTRA_ID = "id"
    }

    override fun onReceive(context: Context, intent: Intent) {
        val prefs = HomeWidgetPlugin.getData(context)
        val now = System.currentTimeMillis()
        runCatching {
            when (intent.action) {
                ACTION_REFRESH, Intent.ACTION_TIME_CHANGED, Intent.ACTION_TIMEZONE_CHANGED, Intent.ACTION_BOOT_COMPLETED -> {
                    TodayWidgetProvider.refreshAll(context)
                    return
                }
                ACTION_COMPLETE -> {
                    val id = intent.getStringExtra(EXTRA_ID) ?: return
                    val snapshot = TodayWidgetProvider.readSnapshot(context, prefs, now)
                    val position = snapshot.rows.indexOfFirst { it.id == id && !it.pending && it.undoToken == null }
                    if (position < 0) {
                        // The launcher can deliver a tap on a row from yesterday's cached views.
                        TodayWidgetProvider.refreshAll(context)
                        return
                    }
                    val window = TodayWidgetActions.UNDO_WINDOW_MS
                    val undoWindow = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                        context.getSystemService(AccessibilityManager::class.java).getRecommendedTimeoutMillis(
                            window.toInt(), AccessibilityManager.FLAG_CONTENT_TEXT or AccessibilityManager.FLAG_CONTENT_CONTROLS
                        ).toLong()
                    } else window
                    TodayWidgetActions.complete(prefs, snapshot.rows[position], position,
                        TodayWidgetProvider.localDay(now), now, undoWindow)
                }
                ACTION_UNDO -> {
                    val id = intent.data?.getQueryParameter("id") ?: return
                    val token = intent.data?.getQueryParameter("token") ?: return
                    TodayWidgetActions.undo(prefs, id, token, now)
                }
                else -> return
            }
            LaunchLinks.notifyQueueChanged()
            TodayWidgetProvider.refreshAll(context)
        }.onFailure { Log.e("TrayzeroWidget", "Could not apply Today widget tap", it) }
    }
}
