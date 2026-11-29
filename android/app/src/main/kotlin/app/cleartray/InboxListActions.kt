package app.cleartray

import android.content.Context
import android.content.SharedPreferences
import android.os.Build
import android.view.accessibility.AccessibilityManager
import es.antonborri.home_widget.HomeWidgetPlugin
import org.json.JSONArray
import org.json.JSONObject
import java.util.UUID

/** The app acknowledges individual receipts. A completion keeps its own Undo
 * token and row position after acknowledgement so the user can still undo it. */
internal object InboxListActions {
    const val KEY = "inbox_actions"
    private const val FEEDBACK_KEY = "inbox_list_feedback"
    private const val UNDO_WINDOW_MS = 30_000L

    data class Feedback(
        val id: String,
        val title: String,
        val position: Int,
        val token: String,
        val undoing: Boolean,
        val expires: Long,
    )

    private fun entries(prefs: SharedPreferences, key: String): MutableList<JSONObject> {
        val array = JSONArray(prefs.getString(key, "[]"))
        return (0 until array.length()).mapNotNull { array.optJSONObject(it) }.toMutableList()
    }

    private fun save(
        prefs: SharedPreferences,
        actions: List<JSONObject>,
        feedback: List<JSONObject>,
    ) {
        check(prefs.edit()
            .putString(KEY, JSONArray(actions).toString())
            .putString(FEEDBACK_KEY, JSONArray(feedback).toString()).commit()) {
            "Could not save Inbox widget action"
        }
    }

    // Older versions started the timeout on acknowledgement. Give any pending
    // legacy completion its original tap time, including after a process restart.
    private fun loadFeedback(prefs: SharedPreferences, actions: List<JSONObject>, now: Long): MutableList<JSONObject> {
        val feedback = entries(prefs, FEEDBACK_KEY)
        val completions = actions.filter { it.optString("action") == "complete" }.associateBy { it.optString("token") }
        val pruned = feedback.removeAll { row ->
            if (row.optBoolean("undoing")) return@removeAll false
            val pending = completions[row.getString("token")]
            if (!row.has("expires")) row.put("expires", (pending?.optLong("at") ?: 0) + UNDO_WINDOW_MS)
            pending == null && row.getLong("expires") <= now
        }
        if (pruned) prefs.edit().putString(FEEDBACK_KEY, JSONArray(feedback).toString()).apply()
        return feedback
    }

    private fun undoWindow(context: Context): Long {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) return UNDO_WINDOW_MS
        return context.getSystemService(AccessibilityManager::class.java).getRecommendedTimeoutMillis(
            UNDO_WINDOW_MS.toInt(), AccessibilityManager.FLAG_CONTENT_TEXT or AccessibilityManager.FLAG_CONTENT_CONTROLS
        ).toLong()
    }

    @Synchronized
    fun enqueue(context: Context, id: String, undoToken: String?, now: Long = System.currentTimeMillis()): Boolean {
        val prefs = HomeWidgetPlugin.getData(context)
        val actions = entries(prefs, KEY)
        val feedback = loadFeedback(prefs, actions, now)
        val previous = feedback.firstOrNull { it.getString("id") == id }
        val token: String
        val action: String
        if (undoToken == null) {
            if (previous != null && !previous.optBoolean("undoing")) return false
            val rows = InboxListWidgetProvider.readSnapshot(context, prefs).rows
            val ordered = InboxListWidgetProvider.orderedRows(rows, feedback.map(::toFeedback))
            val position = ordered.indexOfFirst { it.id == id }
            if (position < 0) return false
            val item = ordered[position]
            // A restored row may exist only in the overlay until Flutter replays
            // its Undo. Keep the earlier commands, but replace their presentation.
            if (previous != null) feedback.remove(previous)
            action = "complete"
            token = UUID.randomUUID().toString()
            feedback.add(JSONObject().put("id", id).put("title", item.title)
                .put("position", position).put("token", token).put("expires", now + undoWindow(context)))
        } else {
            if (previous == null || previous.getString("token") != undoToken ||
                previous.optBoolean("undoing") || previous.getLong("expires") <= now) return false
            action = "undo"
            token = undoToken
            previous.put("undoing", true).remove("expires")
        }
        actions.add(JSONObject().put("id", id).put("action", action).put("token", token)
            .put("receipt", UUID.randomUUID().toString()).put("at", now))
        save(prefs, actions, feedback)
        return true
    }

    @Synchronized
    fun read(context: Context): String =
        HomeWidgetPlugin.getData(context).getString(KEY, "[]") ?: "[]"

    @Synchronized
    fun acknowledge(context: Context, receipts: Set<String>, rejectedTokens: Set<String>) {
        val prefs = HomeWidgetPlugin.getData(context)
        val actions = entries(prefs, KEY)
        val feedback = loadFeedback(prefs, actions, System.currentTimeMillis())
        val received = actions.filter { it.optString("receipt") in receipts }
        if (received.isEmpty()) return
        for (entry in received) {
            val token = entry.optString("token").takeIf { it.isNotEmpty() } ?: continue
            val row = feedback.firstOrNull { it.getString("token") == token }
                ?: continue
            if (row.getString("token") in rejectedTokens || entry.optString("action") == "undo") feedback.remove(row)
        }
        save(prefs, actions - received.toSet(), feedback)
    }

    @Synchronized
    fun feedback(prefs: SharedPreferences, now: Long = System.currentTimeMillis()): List<Feedback> {
        val actions = entries(prefs, KEY)
        return loadFeedback(prefs, actions, now).map(::toFeedback)
    }

    private fun toFeedback(entry: JSONObject) = Feedback(
        id = entry.getString("id"),
        title = entry.getString("title"),
        position = entry.getInt("position"),
        token = entry.getString("token"),
        undoing = entry.optBoolean("undoing"),
        expires = entry.optLong("expires"),
    )
}
