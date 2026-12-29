package app.cleartray

import java.time.Instant
import org.json.JSONArray
import org.json.JSONObject
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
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
