package app.cleartray

import android.app.job.JobScheduler
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.res.Configuration
import android.provider.Settings
import android.util.SizeF
import android.util.TypedValue
import android.view.View
import android.widget.FrameLayout
import android.widget.LinearLayout
import android.widget.TextClock
import android.widget.TextView
import androidx.test.platform.app.InstrumentationRegistry
import java.util.Locale
import kotlin.math.roundToInt
import org.junit.Assert.*
import org.junit.Test

class InboxListWidgetLayoutTest {
    private val instrumentation = InstrumentationRegistry.getInstrumentation()
    private val rows = List(6) { InboxListWidgetProvider.Row("id-$it", "Task $it") }

    private fun contextFor(locale: Locale, scale: Float): Context {
        val base = instrumentation.targetContext
        val config = Configuration(base.resources.configuration).apply {
            setLocale(locale)
            fontScale = scale
        }
        return base.createConfigurationContext(config)
    }

    private fun render(
        context: Context, width: Int, items: List<InboxListWidgetProvider.Row> = rows,
        height: Int = 180, lastUndo: InboxListActions.Feedback? = null, compact: Boolean = false,
        clock: Boolean = false,
    ): View {
        val views = InboxListWidgetProvider.views(context, items, items.size,
            SizeF(width.toFloat(), height.toFloat()), lastUndo, compact, clock)
        val widget = views.apply(context, FrameLayout(context))
        val density = context.resources.displayMetrics.density
        fun exact(dp: Int) = View.MeasureSpec.makeMeasureSpec((dp * density).roundToInt(), View.MeasureSpec.EXACTLY)
        widget.measure(exact(width), exact(height))
        widget.layout(0, 0, widget.measuredWidth, widget.measuredHeight)
        return widget
    }

    private fun bounds(view: View) = android.graphics.Rect().also { assertTrue(view.getGlobalVisibleRect(it)) }

    @Test fun clockFitsWideHeadersWithoutTakingRowsOrActions() = instrumentation.runOnMainSync {
        val context = contextFor(Locale.US, 1f)
        for (width in listOf(216, 320)) {
            val original = render(context, width, height = 250, compact = true)
            val enabled = render(context, width, height = 250, compact = true, clock = true)
            val readout = enabled.findViewById<TextClock>(R.id.widget_clock)
            if (width == 320) {
                assertEquals(View.VISIBLE, readout.visibility)
                assertTrue(readout.format12Hour.contains(" · "))
                assertTrue(readout.format24Hour.contains(" · "))
                assertFalse(android.graphics.Rect.intersects(bounds(readout),
                    bounds(enabled.findViewById(R.id.inbox_list_capture))))
            }
            assertEquals(original.findViewById<LinearLayout>(R.id.inbox_list_rows).childCount,
                enabled.findViewById<LinearLayout>(R.id.inbox_list_rows).childCount)
            for (id in listOf(R.id.inbox_list_capture, R.id.inbox_list_header_process, R.id.inbox_list_process)) {
                assertEquals(boundsOrHidden(original.findViewById(id)), boundsOrHidden(enabled.findViewById(id)))
            }
        }
    }

    private fun boundsOrHidden(view: View) = if (view.visibility == View.VISIBLE) bounds(view) else null

    @Test fun countClockCanBeEnabledAndRemovedFromAnExistingView() = instrumentation.runOnMainSync {
        val context = contextFor(Locale.US, 1f)
        val provider = CleartrayInboxWidgetProvider()
        val off = provider.views(context, 3, wide = false)
        val on = provider.views(context, 3, wide = false, clockWidth = 240f)
        val widget = off.apply(context, FrameLayout(context))
        val clock = widget.findViewById<TextClock>(R.id.widget_clock)
        assertEquals(View.GONE, clock.visibility)
        on.reapply(context, widget)
        assertEquals(View.VISIBLE, clock.visibility)
        assertTrue(clock.format24Hour.contains(" · "))
        off.reapply(context, widget)
        assertEquals(View.GONE, clock.visibility)
    }

    @Test fun compactTextShowsAnExtraRowAndKeepsTheFooter() = instrumentation.runOnMainSync {
        val context = contextFor(Locale.US, 1f)
        val standard = render(context, 320, height = 250)
        val compact = render(context, 320, height = 250, compact = true)
        val standardRows = standard.findViewById<LinearLayout>(R.id.inbox_list_rows)
        val compactRows = compact.findViewById<LinearLayout>(R.id.inbox_list_rows)
        assertEquals(3, standardRows.childCount)
        assertEquals(4, compactRows.childCount)
        val metrics = context.resources.displayMetrics
        fun sp(value: Float) = TypedValue.applyDimension(TypedValue.COMPLEX_UNIT_SP, value, metrics)
        fun header(widget: View) = widget.findViewById<TextView>(R.id.inbox_list_header).textSize
        fun rowText(rendered: LinearLayout) =
            rendered.getChildAt(0).findViewById<TextView>(R.id.inbox_row_title).textSize
        assertEquals(sp(15f), header(standard), 1f)
        assertEquals(sp(14f), header(compact), 1f)
        assertEquals(sp(15f), rowText(standardRows), 1f)
        assertEquals(sp(13.5f), rowText(compactRows), 1f)
        assertEquals((36 * metrics.density).roundToInt(), compactRows.getChildAt(0).height)
        val footer = compact.findViewById<TextView>(R.id.inbox_list_process)
        assertEquals(View.VISIBLE, footer.visibility)
        assertTrue(bounds(footer).bottom <= bounds(compact).bottom)
    }

    @Test fun compactCountWidgetUsesSmallerText() = instrumentation.runOnMainSync {
        val context = contextFor(Locale.US, 1f)
        val provider = CleartrayInboxWidgetProvider()
        val metrics = context.resources.displayMetrics
        fun sp(value: Float) = TypedValue.applyDimension(TypedValue.COMPLEX_UNIT_SP, value, metrics)
        fun size(widget: View, id: Int) = widget.findViewById<TextView>(id).textSize
        val standard = provider.views(context, 3, wide = true).apply(context, FrameLayout(context))
        val compact = provider.views(context, 3, wide = true, compactText = true)
            .apply(context, FrameLayout(context))
        assertEquals(sp(20f), size(standard, R.id.widget_count), 1f)
        assertEquals(sp(14f), size(standard, R.id.widget_label), 1f)
        assertEquals(sp(17f), size(compact, R.id.widget_count), 1f)
        assertEquals(sp(12.5f), size(compact, R.id.widget_label), 1f)
        assertEquals(sp(12.5f), size(compact, R.id.widget_capture_button), 1f)
        assertTrue(size(compact, R.id.widget_process_button) < size(standard, R.id.widget_process_button))
    }

    @Test fun compactHeaderExposesAnExtraRowAndFullSizedActions() = instrumentation.runOnMainSync {
        val context = contextFor(Locale.US, 1f)
        val widget = render(context, 216)
        val process = widget.findViewById<TextView>(R.id.inbox_list_header_process)
        assertEquals(View.VISIBLE, process.visibility)
        assertEquals(context.getString(R.string.shortcut_process_long), process.contentDescription)
        assertTrue(process.isClickable)
        assertEquals(View.GONE, widget.findViewById<View>(R.id.inbox_list_process).visibility)
        assertEquals(2, widget.findViewById<LinearLayout>(R.id.inbox_list_rows).childCount)
        val target = (48 * context.resources.displayMetrics.density).roundToInt()
        for (id in listOf(R.id.inbox_list_open, R.id.inbox_list_header_process, R.id.inbox_list_capture)) {
            val action = widget.findViewById<View>(id)
            assertTrue(action.width >= target && action.height >= target)
            if (action is TextView) assertEquals(0, action.layout.getEllipsisCount(0))
        }
    }

    @Test fun batchCompletionKeepsTheNextOpenItemAndLatestUndoReachable() = instrumentation.runOnMainSync {
        val context = contextFor(Locale.US, 1f)
        val pending = rows.take(2).mapIndexed { index, row ->
            InboxListActions.Feedback(row.id, row.title, index, "token-$index", false, 999L)
        }
        val open = InboxListWidgetProvider.displayRows(rows, pending)
        for (width in listOf(216, 320)) {
            val after = render(context, width, open)
            val afterRows = after.findViewById<LinearLayout>(R.id.inbox_list_rows)
            for (last in pending) {
                val during = render(context, width, open, lastUndo = last)
                val undo = during.findViewById<View>(R.id.inbox_list_header_undo)
                assertEquals(View.VISIBLE, undo.visibility)
                assertEquals(context.getString(R.string.inbox_list_widget_undo_item, last.title), undo.contentDescription)
                val expired = after.findViewById<View>(R.id.inbox_list_header_undo)
                assertEquals(View.INVISIBLE, expired.visibility)
                for (id in listOf(R.id.inbox_list_open, R.id.inbox_list_capture, R.id.inbox_list_header_process)) {
                    val action = during.findViewById<View>(id)
                    if (action.visibility == View.VISIBLE) {
                        assertEquals(bounds(action), bounds(after.findViewById(id)))
                        assertFalse(android.graphics.Rect.intersects(bounds(action), bounds(undo)))
                    }
                }
                val shown = during.findViewById<LinearLayout>(R.id.inbox_list_rows)
                assertEquals(afterRows.childCount, shown.childCount)
                assertTrue(shown.childCount > 0)
                for (i in 0 until shown.childCount) {
                    val check = shown.getChildAt(i).findViewById<View>(R.id.inbox_row_check)
                    val same = afterRows.getChildAt(i).findViewById<View>(R.id.inbox_row_check)
                    assertEquals(context.getString(R.string.today_widget_complete, open[i].title), check.contentDescription)
                    assertEquals(check.contentDescription, same.contentDescription)
                    assertEquals(bounds(check), bounds(same))
                }
            }
        }
    }

    @Test fun singleRowRetainsUndoAndCaptureInHeaderAndCanCompleteTheNextItem() = instrumentation.runOnMainSync {
        val context = contextFor(Locale.GERMANY, 1.8f)
        val first = rows.first()
        val last = InboxListActions.Feedback(first.id, first.title, 0, "token", false, 999L)
        val items = rows.drop(1)
        for (height in listOf(110, 180)) {
            val widget = render(context, 180, items, height = height, lastUndo = last)
            val headerUndo = widget.findViewById<View>(R.id.inbox_list_header_undo)
            val target = (48 * context.resources.displayMetrics.density).roundToInt()
            assertEquals(View.VISIBLE, headerUndo.visibility)
            assertEquals(context.getString(R.string.inbox_list_widget_undo_item, first.title), headerUndo.contentDescription)
            assertTrue(headerUndo.isClickable && headerUndo.width >= target && headerUndo.height >= target)
            assertTrue(widget.findViewById<View>(R.id.inbox_list_capture).isClickable)
            assertEquals(rows[1].title, widget.findViewById<TextView>(R.id.inbox_row_title).text.toString())
            assertTrue(widget.findViewById<View>(R.id.inbox_row_check).isClickable)
            assertEquals(if (height == 180) View.VISIBLE else View.GONE,
                widget.findViewById<View>(R.id.inbox_list_process).visibility)
        }
    }

    @Test fun widgetUpdatesArmTheSystemFontWatchAndRemovalCancelsIt() {
        val context = instrumentation.targetContext
        val scheduler = context.getSystemService(JobScheduler::class.java)
        val manager = AppWidgetManager.getInstance(context)
        val service = ComponentName(context, InboxFontScaleJob::class.java)
        fun watch() = scheduler.allPendingJobs.singleOrNull { it.service == service }
        val provider = InboxListWidgetProvider()
        try {
            provider.onUpdate(context, manager, intArrayOf(),
                context.getSharedPreferences("test_widget_font_watch", Context.MODE_PRIVATE))
            val uri = Settings.System.getUriFor(Settings.System.FONT_SCALE)
            assertEquals(uri, watch()?.triggerContentUris?.single()?.uri)
            provider.onDisabled(context)
            assertNull(watch())
        } finally {
            if (manager.getAppWidgetIds(ComponentName(context, InboxListWidgetProvider::class.java)).isNotEmpty()) {
                InboxFontScaleJob.watch(context)
            }
        }
    }

    @Test fun wideCountWidgetGivesCaptureTheFullRowUntilThereIsSomethingToProcess() =
        instrumentation.runOnMainSync {
            val context = contextFor(Locale.US, 1f)
            val provider = CleartrayInboxWidgetProvider()
            val widget = provider.views(context, 0, wide = true).apply(context, FrameLayout(context))
            val capture = widget.findViewById<View>(R.id.widget_capture_button)
            val process = widget.findViewById<View>(R.id.widget_process_button)
            val widthPx = (320 * context.resources.displayMetrics.density).roundToInt()
            val heightPx = (180 * context.resources.displayMetrics.density).roundToInt()
            fun layout() {
                widget.measure(View.MeasureSpec.makeMeasureSpec(widthPx, View.MeasureSpec.EXACTLY),
                    View.MeasureSpec.makeMeasureSpec(heightPx, View.MeasureSpec.EXACTLY))
                widget.layout(0, 0, widthPx, heightPx)
            }
            layout()
            assertEquals(View.GONE, process.visibility)
            assertEquals((capture.parent as View).width, capture.width)
            assertTrue(capture.isClickable)
            provider.views(context, 1, wide = true).reapply(context, widget)
            layout()
            assertEquals(View.VISIBLE, process.visibility)
            assertTrue(process.isClickable)
            assertTrue(capture.width < (capture.parent as View).width)
            provider.views(context, 1, wide = false).reapply(context, widget)
            assertEquals(View.GONE, process.visibility)
        }

    @Test fun largeLocalizedLabelsKeepTheFooter() = instrumentation.runOnMainSync {
        val widget = render(contextFor(Locale.GERMANY, 1.8f), 216)
        assertEquals(View.GONE, widget.findViewById<View>(R.id.inbox_list_header_process).visibility)
        val footer = widget.findViewById<TextView>(R.id.inbox_list_process)
        assertEquals(View.VISIBLE, footer.visibility)
        assertTrue(footer.isClickable)
        assertEquals(1, widget.findViewById<LinearLayout>(R.id.inbox_list_rows).childCount)
    }

    @Test fun wideOrSparseWidgetsRetainTheFooter() = instrumentation.runOnMainSync {
        val context = contextFor(Locale.US, 1f)
        for (widget in listOf(render(context, 320), render(context, 216, rows.take(1)))) {
            assertEquals(View.GONE, widget.findViewById<View>(R.id.inbox_list_header_process).visibility)
            assertEquals(View.VISIBLE, widget.findViewById<View>(R.id.inbox_list_process).visibility)
        }
    }
}
