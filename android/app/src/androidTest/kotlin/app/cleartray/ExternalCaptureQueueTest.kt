package app.cleartray

import android.content.Context
import android.content.Intent
import android.view.KeyEvent
import android.view.inputmethod.EditorInfo
import android.widget.EditText
import androidx.test.platform.app.InstrumentationRegistry
import org.json.JSONArray
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotEquals
import org.junit.Assert.assertTrue
import org.junit.Test
import java.util.UUID

class ExternalCaptureQueueTest {
    private val context = InstrumentationRegistry.getInstrumentation().targetContext

    @Test
    fun fullscreenKeyboardActionSavesMultilineDraftOnce() {
        val instrumentation = InstrumentationRegistry.getInstrumentation()
        val activity = instrumentation.startActivitySync(
            Intent(context, WidgetCaptureActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        ) as WidgetCaptureActivity
        val firstLine = "Widget capture " + UUID.randomUUID()
        val draft = "$firstLine\nsecond line"
        try {
            instrumentation.runOnMainSync {
                val editor = activity.findViewById<EditText>(R.id.widget_capture_text)
                val info = EditorInfo()
                val connection = requireNotNull(editor.onCreateInputConnection(info))
                assertEquals(context.getString(R.string.widget_capture_submit), info.actionLabel.toString())
                assertEquals(EditorInfo.IME_ACTION_DONE, info.actionId)
                assertTrue((info.imeOptions and EditorInfo.IME_FLAG_NO_ENTER_ACTION) != 0)

                connection.commitText("  ", 1)
                connection.performEditorAction(info.actionId)
                assertFalse(activity.isFinishing)
                editor.setText("")
                connection.commitText(firstLine, 1)
                editor.dispatchKeyEvent(KeyEvent(KeyEvent.ACTION_DOWN, KeyEvent.KEYCODE_ENTER))
                editor.dispatchKeyEvent(KeyEvent(KeyEvent.ACTION_UP, KeyEvent.KEYCODE_ENTER))
                connection.commitText("second line", 1)
                assertEquals(draft, editor.text.toString())
                connection.performEditorAction(info.actionId)
                connection.performEditorAction(info.actionId)
                assertTrue(activity.isFinishing)
            }
            assertEquals(1, captures(draft).size)
        } finally {
            instrumentation.runOnMainSync { activity.finish() }
            ExternalQueue.acknowledge(context, ExternalQueue.CAPTURES_KEY, captures(draft).toSet())
        }
    }

    @Test
    fun acknowledgingOneCaptureKeepsOtherCapturesWithTheSameText() {
        val text = "Widget capture ${UUID.randomUUID()} 📝"
        val capturesKey = ExternalQueue.CAPTURES_KEY
        val completions = ExternalQueue.readQueue(context, ExternalQueue.COMPLETIONS_KEY)
        try {
            ExternalQueue.appendCapture(context, text)
            val first = captures(text).single()
            ExternalQueue.appendCapture(context, text)
            val receipts = captures(text)
            assertEquals(2, receipts.size)
            assertNotEquals(first, receipts.last())

            ExternalQueue.acknowledge(context, capturesKey, setOf(first))
            ExternalQueue.acknowledge(context, capturesKey, setOf(first))
            assertEquals(listOf(receipts.last()), captures(text))
            assertEquals(completions, ExternalQueue.readQueue(context, ExternalQueue.COMPLETIONS_KEY))
        } finally {
            ExternalQueue.acknowledge(context, capturesKey, captures(text).toSet())
        }
    }

    @Test
    fun projectionsShowNewestFirstAndCountCommittedReceiptsOutsideTheVisibleRowsOnlyOnce() {
        val prefs = context.getSharedPreferences("capture-projection-test", Context.MODE_PRIVATE)
        val queue = JSONArray("""[
            {"receipt":"old","text":"Offscreen"},
            {"receipt":"new","text":"First"},
            {"receipt":"newer","text":"First"}
        ]""")
        try {
            prefs.edit().putInt("inbox_count", 6).commit()
            val before = InboxListWidgetProvider.projectCaptures(prefs, queue)
            assertEquals(9, before.count)
            assertEquals(listOf("widget-capture-newer", "widget-capture-new", "widget-capture-old"),
                before.rows.map { it.id })

            // Simulate a partial import with a delayed acknowledgment.
            prefs.edit().putString("inbox_snapshot", """{"v":1,"count":8,
                "items":[{"id":"widget-capture-new","title":"First"}],
                "appliedCaptureReceipts":["old","new"]}""").commit()
            val after = InboxListWidgetProvider.projectCaptures(prefs, queue)
            assertEquals(9, after.count)
            assertEquals(listOf("widget-capture-newer", "widget-capture-new"), after.rows.map { it.id })
        } finally {
            prefs.edit().clear().commit()
        }
    }

    private fun captures(text: String): List<String> {
        val queue = JSONArray(ExternalQueue.readQueue(context, ExternalQueue.CAPTURES_KEY))
        return (0 until queue.length())
            .map(queue::getJSONObject)
            .filter { it.getString("text") == text }
            .map { it.getString("receipt") }
    }
}
