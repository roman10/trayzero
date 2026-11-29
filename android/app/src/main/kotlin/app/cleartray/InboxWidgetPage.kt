package app.cleartray

import android.content.Context
import android.database.DatabaseUtils
import android.database.sqlite.SQLiteDatabase
import android.util.Log
import org.json.JSONArray
import java.io.File

/** Read-only continuation of ItemRepository's Inbox widget query. All writes
 * still go through the widget queue and Flutter's normal item use cases. */
internal object InboxWidgetPage {
    private const val ORDER = "sort_order ASC, created_at DESC, " +
        "CASE WHEN id GLOB 'widget-capture-*' THEN rowid END DESC, rowid ASC"

    fun read(
        context: Context, feedback: List<InboxListActions.Feedback>, pending: JSONArray?,
        appliedReceipts: Set<String>,
    ): InboxListWidgetProvider.Snapshot? {
        val file = File(context.getDir("flutter", Context.MODE_PRIVATE), "cleartray.sqlite")
        if (!file.isFile) return null
        val captures = mutableMapOf<String, String>()
        if (pending != null) for (index in 0 until pending.length()) {
            val receipt = pending.optJSONObject(index)?.optString("receipt").orEmpty()
            if (receipt.isNotEmpty()) captures["widget-capture-$receipt"] = receipt
        }
        val tracked = feedback.map { it.id } + captures.keys
        val completed = feedback.filterNot { it.undoing }.map { it.id }
        // These lists are already in the durable queue. Quote each ID individually
        // so long cold batches also work on SQLite versions with a 999-bind limit.
        fun literals(ids: Collection<String>) = ids.joinToString(",") { DatabaseUtils.sqlEscapeString(it) }
        // Keep at most eight additional open rows. The other selected IDs are
        // needed for count adjustments and to distinguish saved captures from
        // still-queued ones. One statement sees one committed database version.
        val query = """
            SELECT id, title, status, (SELECT COUNT(*) FROM items WHERE status = 'inbox')
            FROM items
            WHERE id IN (SELECT id FROM items WHERE status = 'inbox' AND id NOT IN (${literals(completed)})
                         ORDER BY $ORDER LIMIT 8)
               OR id IN (${literals(tracked)})
            ORDER BY $ORDER
        """.trimIndent()
        val rows = mutableListOf<InboxListWidgetProvider.Row>()
        val applied = appliedReceipts.toMutableSet()
        var count = 0
        // Android's default corruption handler can delete files. This reader
        // never repairs, creates or migrates the app-owned Drift database.
        SQLiteDatabase.openDatabase(file.path, null,
            SQLiteDatabase.OPEN_READONLY or SQLiteDatabase.NO_LOCALIZED_COLLATORS,
            { Log.w("TrayzeroWidget", "Inbox refill database is unreadable") }).use { db ->
            db.rawQuery(query, null).use { cursor ->
                while (cursor.moveToNext()) {
                    val id = cursor.getString(0)
                    count = cursor.getInt(3)
                    captures[id]?.let(applied::add)
                    if (cursor.getString(2) == "inbox") {
                        rows.add(InboxListWidgetProvider.Row(id, cursor.getString(1)))
                    }
                }
            }
        }
        return InboxListWidgetProvider.Snapshot(count, rows, applied)
    }
}
