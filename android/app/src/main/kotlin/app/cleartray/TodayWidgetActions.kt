package app.cleartray

import android.content.SharedPreferences
import org.json.JSONArray
import org.json.JSONObject
import java.util.UUID

/** Each tap survives process death until Flutter commits it. Acknowledgment
 * and the short launcher Undo window can finish in either order. */
internal object TodayWidgetActions {
    const val KEY = "today_actions"
    const val UNDO_WINDOW_MS = 6_000L

    data class Feedback(
        val id: String, val title: String, val position: Int,
        val token: String, val expires: Long, val undoing: Boolean,
    )

    private fun entries(prefs: SharedPreferences) = JSONArray(prefs.getString(KEY, "[]")).let { array ->
        (0 until array.length()).map { array.getJSONObject(it) }.toMutableList()
    }

    private fun save(prefs: SharedPreferences, entries: List<JSONObject>) {
        check(prefs.edit().putString(KEY, JSONArray(entries).toString()).commit())
    }

    @Synchronized
    fun complete(prefs: SharedPreferences, row: TodayWidgetProvider.Row, position: Int, day: String, now: Long,
        undoWindow: Long = UNDO_WINDOW_MS) {
        val entries = entries(prefs)
        val token = UUID.randomUUID().toString()
        entries.add(JSONObject().put("id", row.id).put("title", row.title)
            .put("position", position).put("day", day).put("token", token)
            .put("at", now).put("expires", now + undoWindow))
        save(prefs, entries)
    }

    @Synchronized
    fun undo(prefs: SharedPreferences, id: String, token: String, now: Long): Boolean {
        val entries = entries(prefs)
        val entry = entries.lastOrNull { it.getString("id") == id } ?: return false
        if (entry.getString("token") != token || entry.has("undoAt") || now >= entry.getLong("expires")) return false
        entry.put("undoAt", now)
        save(prefs, entries)
        return true
    }

    @Synchronized
    fun feedback(prefs: SharedPreferences, day: String, now: Long): List<Feedback> {
        val entries = entries(prefs)
        // Keep unacknowledged rows even after the Undo button expires: their
        // completion is still the latest durable state while the app is closed.
        if (entries.removeAll { it.optBoolean("ack") && !it.has("undoAt") && it.getLong("expires") <= now }) {
            save(prefs, entries)
        }
        // Keep the latest action per item in tap order, including a second completion after Undo.
        return entries.filter { it.getString("day") == day }.asReversed()
            .distinctBy { it.getString("id") }.asReversed().map {
            Feedback(it.getString("id"), it.getString("title"), it.getInt("position"),
                it.getString("token"), it.getLong("expires"), it.has("undoAt"))
        }
    }

    @Synchronized
    fun read(prefs: SharedPreferences): String {
        val actions = JSONArray()
        for (entry in entries(prefs)) {
            val token = entry.getString("token")
            fun action(kind: String, timestamp: String) = JSONObject().put("id", entry.getString("id"))
                .put("action", kind).put("token", token).put("receipt", "$token-$kind").put("at", entry.getLong(timestamp))
            if (!entry.optBoolean("ack")) actions.put(action("complete", "at"))
            if (entry.has("undoAt")) actions.put(action("undo", "undoAt"))
        }
        return actions.toString()
    }

    @Synchronized
    fun acknowledge(prefs: SharedPreferences, receipts: Set<String>, rejected: Set<String>) {
        val entries = entries(prefs)
        val now = System.currentTimeMillis()
        entries.removeAll {
            val token = it.getString("token")
            if ("$token-complete" in receipts) it.put("ack", true)
            token in rejected || "$token-undo" in receipts ||
                (it.optBoolean("ack") && !it.has("undoAt") && it.getLong("expires") <= now)
        }
        save(prefs, entries)
    }
}
