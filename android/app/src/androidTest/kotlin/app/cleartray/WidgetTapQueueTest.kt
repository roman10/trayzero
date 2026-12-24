package app.cleartray

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

/** The taps handed to Dart's `widgetTapReminders` (ADR 0031). */
class WidgetTapQueueTest {
    @Test
    fun tapsKeepTheirOrderAndTheWireFormDartReads() {
        val queue = WidgetTapQueue()
        queue.add(WidgetTapQueue.done("meds", 1_000L))
        queue.add(WidgetTapQueue.undo("meds", 2_000L))

        // Read by `WidgetTap.tryDecode`: an Undo must follow its completion.
        assertEquals("""{"id":"meds","kind":"done","at":1000}""", queue.take().toString())
        assertEquals("""{"id":"meds","kind":"undo","at":2000}""", queue.take().toString())
        assertNull(queue.take())
    }
}
