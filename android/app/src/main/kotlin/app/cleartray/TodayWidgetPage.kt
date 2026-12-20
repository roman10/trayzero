package app.cleartray

import android.content.Context
import android.content.SharedPreferences
import android.database.DatabaseUtils
import android.database.sqlite.SQLiteDatabase
import android.util.Log
import org.json.JSONArray
import java.io.File
import java.util.Calendar

/** Read-only continuation of the focused rows published by Flutter. */
internal object TodayWidgetPage {
    private fun open(context: Context): SQLiteDatabase? {
        val file = File(context.getDir("flutter", Context.MODE_PRIVATE), "cleartray.sqlite")
        if (!file.isFile) return null
        // A widget must never let Android's default corruption handler delete the app database.
        return SQLiteDatabase.openDatabase(file.path, null,
            SQLiteDatabase.OPEN_READONLY or SQLiteDatabase.NO_LOCALIZED_COLLATORS,
            { Log.w("TrayzeroWidget", "Today widget database is unreadable") })
    }

    // Earliest time a candidate is available, using the same criteria as DailyPlanSuggestions.
    // Recheck calendar and waiting dates at local midnight, and deferred actions at their due instant.
    fun nextPlanCandidate(context: Context, data: SharedPreferences, midnight: Long, today: String): Long? {
        val completed = ExternalQueue.pendingCompletionIds(context).toMutableSet()
        val restored = mutableSetOf<String>()
        val queue = JSONArray(TodayWidgetActions.read(data))
        for (i in 0 until queue.length()) {
            val entry = queue.getJSONObject(i)
            val id = entry.getString("id")
            if (entry.getString("action") == "undo") {
                completed.remove(id)
                restored.add(id)
            } else {
                completed.add(id)
                restored.remove(id)
            }
        }
        fun ids(values: Set<String>) = values.joinToString(",") { DatabaseUtils.sqlEscapeString(it) }
        // A date-only value is its day (due_date/defer_date, YYYY-MM-DD, ADR 0032):
        // its instant is midnight where it was saved, maybe in another zone. The
        // day is available today when it is not after today's date, else at the
        // next midnight at the earliest. Empty or null: the instant decides.
        val dated = """
            WHEN status = 'nextAction' AND defer_date > '' THEN CASE WHEN defer_date <= :today THEN 0 ELSE :end END
            WHEN status = 'nextAction' THEN COALESCE(defer_until, 0)
            WHEN status = 'waiting' AND CASE
                WHEN defer_until IS NOT NULL AND defer_date > '' THEN defer_date <= :today
                WHEN defer_until IS NOT NULL THEN defer_until < :end
                WHEN due_date > '' THEN due_date <= :today
                ELSE due_at < :end END THEN 0
            WHEN status = 'calendar' AND CASE
                WHEN due_date > '' THEN due_date <= :today ELSE due_at < :end END THEN 0
        """
        // A database from before schema v37 (the app not opened since the update).
        val instants = """
            WHEN status = 'nextAction' THEN COALESCE(defer_until, 0)
            WHEN status = 'waiting' AND COALESCE(defer_until, due_at) < :end THEN 0
            WHEN status = 'calendar' AND due_at < :end THEN 0
        """
        fun query(cases: String) = """
            SELECT MIN(CASE
                WHEN id IN (${ids(restored)}) THEN 0
                WHEN focused_at IS NOT NULL THEN 0
                $cases
            END) FROM items
            WHERE (completed_at IS NULL AND status IN ('nextAction','waiting','calendar')
                   AND (id NOT IN (${ids(completed)}) OR recurrence IS NOT NULL))
               OR (id IN (${ids(restored)}) AND status = 'done')
        """.trimIndent()
            .replace(":end", "CAST(${midnight / 1000} AS INTEGER)")
            .replace(":today", DatabaseUtils.sqlEscapeString(today))
        return open(context)?.use { db ->
            val cursor = try {
                db.rawQuery(query(dated), null)
            } catch (error: android.database.sqlite.SQLiteException) {
                db.rawQuery(query(instants), null)
            }
            cursor.use { result ->
                result.moveToFirst()
                if (result.isNull(0)) midnight else result.getLong(0) * 1000
            }
        }
    }

    fun read(
        context: Context, base: TodayWidgetProvider.Snapshot, feedback: List<TodayWidgetActions.Feedback>,
        pending: Set<String>, now: Long, priorityFirst: Boolean,
    ): TodayWidgetProvider.Snapshot? {
        val midnight = Calendar.getInstance().apply {
            timeInMillis = now
            set(Calendar.HOUR_OF_DAY, 0)
            set(Calendar.MINUTE, 0)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
        }
        val start = midnight.timeInMillis / 1000
        midnight.add(Calendar.DAY_OF_MONTH, 1)
        val end = midnight.timeInMillis / 1000
        val tracked = feedback.joinToString(",") { DatabaseUtils.sqlEscapeString(it.id) }
        val restoring = feedback.filter { it.undoing }.joinToString(",") { DatabaseUtils.sqlEscapeString(it.id) }
        // Include a saved completion that is being undone at its original focus
        // position, even if other completed rows have disappeared since the tap.
        val restored = "status = 'done' AND completed_at >= $start AND completed_at < $end AND id IN ($restoring)"
        // Read totals and rows at the same database version. Include tracked
        // open rows so project() can reconcile taps Flutter has already saved.
        // Today order (ADR 0021): the user's manual places first, then the
        // rest as starred, matching ItemRepository.watchFocused.
        val focusOrder = "focus_rank IS NULL, focus_rank, focused_at, created_at, tie"
        val order = if (priorityFirst) "priority_rank, $focusOrder" else focusOrder
        val rank = if (priorityFirst) {
            "CASE priority WHEN 'high' THEN 0 WHEN 'medium' THEN 1 WHEN 'low' THEN 2 ELSE 3 END"
        } else "0"
        val query = """
            WITH open AS (
                SELECT id, title, focus_rank, focused_at, created_at, completed_at, rowid AS tie, $rank AS priority_rank FROM items
                WHERE focused_at >= $start AND focused_at < $end
                  AND ((status IN ('nextAction', 'waiting', 'calendar') AND completed_at IS NULL) OR ($restored))
            ), page AS (
                SELECT * FROM open WHERE id IN ($tracked) OR id IN (
                    SELECT id FROM open WHERE id NOT IN ($tracked)
                    ORDER BY $order LIMIT 8
                )
            ), totals AS (
                SELECT (SELECT COUNT(*) FROM open) AS num_open,
                       COUNT(*) - (SELECT COUNT(completed_at) FROM page) AS done FROM items
                WHERE focused_at IS NOT NULL AND status IN ('done', 'nextAction', 'waiting', 'calendar')
                  AND completed_at >= $start AND completed_at < $end
            )
            SELECT num_open, done, id, title FROM totals LEFT JOIN page ON 1
            ORDER BY $order
        """.trimIndent()
        val rows = mutableListOf<TodayWidgetProvider.Row>()
        var count = 0
        var done = 0
        val db = open(context) ?: return null
        db.use {
            db.rawQuery(query, null).use { cursor ->
                while (cursor.moveToNext()) {
                    count = cursor.getInt(0)
                    done = cursor.getInt(1)
                    val id = cursor.getString(2) ?: continue
                    rows.add(TodayWidgetProvider.Row(id, cursor.getString(3), id in pending))
                }
            }
        }
        return base.copy(rows = rows, more = count - rows.size, done = done)
    }
}
