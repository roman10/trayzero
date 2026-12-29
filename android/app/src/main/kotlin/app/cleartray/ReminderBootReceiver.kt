package app.cleartray

import android.content.Context
import android.content.Intent
import android.util.Log
import com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver
import java.time.Instant
import java.time.LocalDateTime
import java.time.ZoneId
import org.json.JSONArray
import org.json.JSONObject

/**
 * Sets the saved reminders again after a restart or an app update.
 *
 * The plugin posts at once every reminder whose time passed meanwhile, such
 * as while the phone was off or not yet unlocked. Android counts
 * `timeoutAfter`, which takes "Soon" and "Ready" away when "Due" fires, from
 * when a notification posts, so a late one would stay next to its "Due".
 * [LateReminders] corrects the saved reminders before the plugin reads them.
 */
class ReminderBootReceiver : ScheduledNotificationBootReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        try {
            LateReminders.settle(context, Instant.now())
        } catch (e: Exception) {
            // A stale reminder is better than none.
            Log.w(TAG, "Late reminders were left as they are", e)
        }
        super.onReceive(context, intent)
    }

    private companion object {
        const val TAG = "ReminderBootReceiver"
    }
}

internal object LateReminders {
    /** Where flutter_local_notifications 18 saves its schedule: file and key. */
    const val STORE = "scheduled_notifications"

    fun settle(context: Context, now: Instant) {
        val prefs = context.getSharedPreferences(STORE, Context.MODE_PRIVATE)
        val saved = prefs.getString(STORE, null) ?: return
        val settled = settle(saved, now) ?: return
        // The plugin reads the same in-memory preferences right after this.
        prefs.edit().putString(STORE, settled).apply()
    }

    /**
     * [saved] without the reminders that should be gone by [now], and with
     * those posting late ending when they would have; null if none is late.
     *
     * Only a reminder with a timeout ends by itself. "Due" has none and stays.
     */
    fun settle(saved: String, now: Instant): String? {
        val reminders = JSONArray(saved)
        val kept = JSONArray()
        var changed = false
        for (i in 0 until reminders.length()) {
            val reminder = reminders.getJSONObject(i)
            val end = endOfLate(reminder, now)
            if (end != null) {
                changed = true
                if (!end.isAfter(now)) continue
                shorten(reminder, now, end)
            }
            kept.put(reminder)
        }
        return if (changed) kept.toString() else null
    }

    /**
     * The one reminder [saved], about to post at [now], ending when it would
     * have if on time; null if it should be gone by now.
     */
    fun settleOne(saved: String, now: Instant): String? {
        val reminder = JSONObject(saved)
        val end = endOfLate(reminder, now) ?: return saved
        if (!end.isAfter(now)) return null
        shorten(reminder, now, end)
        return reminder.toString()
    }

    /** Takes the reminder [saved] out of the schedule, as posting it does. */
    fun forget(context: Context, saved: String) {
        val id = JSONObject(saved).getInt("id")
        val prefs = context.getSharedPreferences(STORE, Context.MODE_PRIVATE)
        val all = JSONArray(prefs.getString(STORE, null) ?: return)
        val kept = JSONArray()
        for (i in 0 until all.length()) {
            val reminder = all.getJSONObject(i)
            if (reminder.getInt("id") != id) kept.put(reminder)
        }
        prefs.edit().putString(STORE, kept.toString()).apply()
    }

    private fun shorten(reminder: JSONObject, now: Instant, end: Instant) {
        // Both, so that a second pass finds the same end.
        val zone = ZoneId.of(reminder.getString("timeZoneName"))
        reminder.put("scheduledDateTime", LocalDateTime.ofInstant(now, zone).toString())
        reminder.put("timeoutAfter", end.toEpochMilli() - now.toEpochMilli())
    }

    /** When [reminder] should go away, if its time to post is past; else null. */
    private fun endOfLate(reminder: JSONObject, now: Instant): Instant? {
        if (!reminder.has("timeoutAfter")) return null
        val zone = reminder.optString("timeZoneName").ifEmpty { return null }
        val at = LocalDateTime.parse(reminder.getString("scheduledDateTime"))
            .atZone(ZoneId.of(zone)).toInstant()
        return if (at.isAfter(now)) null else at.plusMillis(reminder.getLong("timeoutAfter"))
    }
}
