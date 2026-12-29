package app.cleartray

import android.content.Context
import android.content.Intent
import android.os.Build
import androidx.test.platform.app.InstrumentationRegistry
import java.time.Instant
import org.json.JSONArray
import org.json.JSONObject
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Assume.assumeTrue
import org.junit.Test

/** What a restart does to reminders whose time passed meanwhile. */
class LateRemindersTest {
    private val now = Instant.parse("2026-12-28T23:28:37Z") // 07:28:37 in Singapore
    private val hour = 3_600_000L

    private fun reminder(id: Int, at: String, timeoutAfter: Long? = null) = JSONObject()
        .put("id", id)
        .put("title", "Run")
        .put("scheduledDateTime", at)
        .put("timeZoneName", "Asia/Singapore")
        .apply { if (timeoutAfter != null) put("timeoutAfter", timeoutAfter) }

    private fun settle(vararg reminders: JSONObject) =
        LateReminders.settle(JSONArray(reminders.toList()).toString(), now)?.let(::JSONArray)

    @Test
    fun soonIsDroppedOnceItsDueTimePassed() {
        val settled = settle(
            reminder(1, "2026-12-29T07:00:00"),
            reminder(3, "2026-12-29T06:00:00", hour),
        )!!
        assertEquals(1, settled.length())
        val due = settled.getJSONObject(0)
        assertEquals(1, due.getInt("id"))
        assertEquals("2026-12-29T07:00:00", due.getString("scheduledDateTime"))
        assertFalse(due.has("timeoutAfter"))
    }

    @Test
    fun lateSoonStillEndsWhenDueFires() {
        val settled = settle(
            reminder(1, "2026-12-29T08:00:00"),
            reminder(3, "2026-12-29T07:00:00", hour),
        )!!
        assertEquals(2, settled.length())
        val soon = settled.getJSONObject(1)
        assertEquals("Run", soon.getString("title"))
        // 07:28:37 to 08:00.
        assertEquals(1_883_000L, soon.getLong("timeoutAfter"))
        // A second pass moments later keeps the same end.
        val again = JSONArray(LateReminders.settle(settled.toString(), now.plusSeconds(3))!!)
        assertEquals(1_880_000L, again.getJSONObject(1).getLong("timeoutAfter"))
    }

    @Test
    fun oneThatALateAlarmPostsEndsWhenDueFires() {
        val soon = reminder(3, "2026-12-29T07:00:00", hour).toString()
        val settled = JSONObject(LateReminders.settleOne(soon, now)!!)
        assertEquals("Run", settled.getString("title"))
        assertEquals(1_883_000L, settled.getLong("timeoutAfter"))
        val over = reminder(3, "2026-12-29T06:00:00", hour).toString()
        assertNull(LateReminders.settleOne(over, now))
        // "Due" and a reminder without a timeout stay as they are.
        val due = reminder(1, "2026-12-29T06:00:00").toString()
        assertEquals(due, LateReminders.settleOne(due, now))
    }

    @Test
    fun theAlarmUsesOurReceiverAndDropsAReminderThatIsOver() {
        assumeTrue(Build.VERSION.SDK_INT >= Build.VERSION_CODES.P)
        val context = InstrumentationRegistry.getInstrumentation().targetContext
        val plugin = "com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver"
        val receiver = AppComponentFactory()
            .instantiateReceiver(context.classLoader, plugin, null)
        assertTrue(receiver is ReminderAlarmReceiver)
        assertEquals(
            AppComponentFactory::class.java.name,
            context.applicationInfo.appComponentFactory,
        )

        val prefs = context.getSharedPreferences(LateReminders.STORE, Context.MODE_PRIVATE)
        val before = prefs.getString(LateReminders.STORE, null)
        try {
            val over = reminder(3, "2020-01-01T06:00:00", hour)
            val other = reminder(1, "2099-01-01T07:00:00")
            prefs.edit()
                .putString(LateReminders.STORE, JSONArray(listOf(over, other)).toString())
                .commit()
            receiver.onReceive(
                context,
                Intent().putExtra(ReminderAlarmReceiver.DETAILS, over.toString()),
            )
            val left = JSONArray(prefs.getString(LateReminders.STORE, null))
            assertEquals(1, left.length())
            assertEquals(1, left.getJSONObject(0).getInt("id"))
        } finally {
            prefs.edit().putString(LateReminders.STORE, before).commit()
        }
    }

    @Test
    fun nothingLateIsLeftAsItIs() {
        assertNull(settle())
        assertNull(
            settle(
                reminder(1, "2026-12-29T07:00:00"),
                reminder(3, "2026-12-29T07:30:00", hour),
            ),
        )
    }
}
