package app.cleartray

import android.content.Context
import android.content.ContextWrapper
import android.content.SharedPreferences
import android.database.sqlite.SQLiteDatabase
import android.graphics.Rect
import android.util.TypedValue
import android.view.View
import android.view.ViewGroup
import android.widget.FrameLayout
import android.widget.LinearLayout
import android.widget.RemoteViews
import android.widget.TextClock
import android.widget.TextView
import androidx.test.platform.app.InstrumentationRegistry
import java.io.File
import java.time.LocalDate
import java.time.ZoneId
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test
import org.json.JSONArray

class TodayWidgetProviderTest {
    private val instrumentation = InstrumentationRegistry.getInstrumentation()
    private val context = instrumentation.targetContext
    // The instrumentation process runs as the target app UID. Keep both the
    // snapshot and the external capture queue separate from installed widgets.
    private val snapshotContext = object : ContextWrapper(context) {
        override fun getSharedPreferences(name: String, mode: Int): SharedPreferences =
            baseContext.getSharedPreferences("widget_test_$name", mode)
        override fun getDir(name: String, mode: Int) =
            File(baseContext.cacheDir, "widget_snapshot_test/$name").apply { mkdirs() }
        override fun getNoBackupFilesDir(): File = File(baseContext.cacheDir, "widget_snapshot_test")
    }
    private val rows = List(8) { index ->
        TodayWidgetProvider.Row("item-$index", "Task $index", pending = index == 0)
    }

    @Test
    fun clockDropsTheDateInANarrowHeaderAndPreservesTheRows() = onMain {
        val localized = context.createConfigurationContext(
            android.content.res.Configuration(context.resources.configuration).apply {
                setLocale(java.util.Locale.US)
                fontScale = 1f
            }
        )
        val snapshot = TodayWidgetProvider.Snapshot(rows.drop(1), 0, 0)
        fun render(width: Float?) = TodayWidgetProvider.viewsAtHeight(
            localized, snapshot, 210f, compact = true, clockWidth = width,
        ).apply(localized, FrameLayout(localized))
        val off = render(null)
        assertEquals(View.GONE, off.findViewById<View>(R.id.widget_clock).visibility)
        for (width in listOf(190f, 320f)) {
            val widget = render(width)
            val clock = widget.findViewById<TextClock>(R.id.widget_clock)
            assertEquals(View.VISIBLE, clock.visibility)
            assertEquals(width == 320f, clock.format12Hour.contains(" · "))
            assertEquals(width == 320f, clock.format24Hour.contains(" · "))
            assertEquals(off.findViewById<LinearLayout>(R.id.today_rows).childCount,
                widget.findViewById<LinearLayout>(R.id.today_rows).childCount)
        }
    }

    @Test
    fun compactTextFitsAnExtraRowWithSmallerText() = onMain {
        val snapshot = TodayWidgetProvider.Snapshot(rows, 0, 0)
        val standard = inflate(snapshot, 210)
        val compact = inflate(snapshot, 210, compact = true)
        val standardRows = standard.findViewById<LinearLayout>(R.id.today_rows)
        val compactRows = compact.findViewById<LinearLayout>(R.id.today_rows)
        assertEquals(3, standardRows.childCount)
        assertEquals(4, compactRows.childCount)
        fun sp(value: Float) =
            TypedValue.applyDimension(TypedValue.COMPLEX_UNIT_SP, value, context.resources.displayMetrics)
        fun title(widget: View) = widget.findViewById<TextView>(R.id.today_title).textSize
        fun rowText(rendered: LinearLayout) =
            rendered.getChildAt(0).findViewById<TextView>(R.id.today_row_title).textSize
        assertEquals(sp(16f), title(standard), 1f)
        assertEquals(sp(15f), title(compact), 1f)
        assertEquals(sp(15f), rowText(standardRows), 1f)
        assertEquals(sp(13.5f), rowText(compactRows), 1f)
        assertEquals(pixels(48), standardRows.getChildAt(0).height)
        assertEquals(pixels(36), compactRows.getChildAt(0).height)
        val last = compactRows.getChildAt(3).findViewById<View>(R.id.today_row_check)
        assertEquals(pixels(48), last.width)
        assertTrue(compact.visibleHeightContains(last))
        val overflow = compact.findViewById<TextView>(R.id.today_more)
        assertEquals(context.getString(R.string.today_widget_more, 4), overflow.text)
        assertTrue(compact.visibleHeightContains(overflow))
    }

    @Test
    fun minimumHeightFitsOneCheckboxAndTheOverflowLink() = onMain {
        val widget = inflate(TodayWidgetProvider.Snapshot(rows, 2, 1), 110)
        assertEquals(1, widget.findViewById<LinearLayout>(R.id.today_rows).childCount)
        val overflow = widget.findViewById<TextView>(R.id.today_more)
        assertEquals(context.getString(R.string.today_widget_more, 9), overflow.text)
        assertTrue(overflow.isClickable)
        assertTrue(overflow.height >= pixels(24))
        val checkbox = widget.findViewById<View>(R.id.today_row_check)
        assertEquals(pixels(48), checkbox.width)
        assertEquals(pixels(48), checkbox.height)
        assertTrue(widget.visibleHeightContains(overflow))
        assertTrue(widget.visibleHeightContains(checkbox))
    }

    @Test
    fun unknownHeightListsEveryPublishedTask() = onMain {
        // Lawnchair on Android 11 reports no size at all (issue #17).
        val widget = TodayWidgetProvider.viewsAtHeight(context, TodayWidgetProvider.Snapshot(rows, 2, 1), null)
            .apply(context, FrameLayout(context))
            .also { it.measureAndLayout(420) }
        assertEquals(rows.size, widget.findViewById<LinearLayout>(R.id.today_rows).childCount)
        val overflow = widget.findViewById<TextView>(R.id.today_more)
        assertEquals(context.getString(R.string.today_widget_more, 2), overflow.text)
        assertTrue(widget.visibleHeightContains(overflow))
    }

    @Test
    fun pendingCheckboxExposesItsStateAndDoesNotRepeatTheAction() = onMain {
        val widget = inflate(TodayWidgetProvider.Snapshot(rows, 0, 3), 360)
        val rendered = widget.findViewById<LinearLayout>(R.id.today_rows)
        assertTrue(rendered.childCount > 1)
        val pending = rendered.getChildAt(0).findViewById<View>(R.id.today_row_check)
        assertEquals(
            context.getString(R.string.today_widget_completion_pending, rows[0].title),
            pending.contentDescription
        )
        assertFalse(pending.isClickable)
        val open = rendered.getChildAt(1).findViewById<View>(R.id.today_row_check)
        assertEquals(context.getString(R.string.today_widget_complete, rows[1].title), open.contentDescription)
        assertTrue(open.isClickable)
        assertEquals(
            context.getString(R.string.today_widget_pending, 1),
            widget.findViewById<TextView>(R.id.today_status).text
        )
    }

    @Test
    fun coldCompletionExpiresOnTheLauncherAndReconcilesWithPublishedState() = onMain {
        val prefs = context.getSharedPreferences("test_today_complete", Context.MODE_PRIVATE)
        prefs.edit().clear().commit()
        val now = System.currentTimeMillis()
        val row = TodayWidgetProvider.Row("task", "Buy milk")
        val before = TodayWidgetProvider.Snapshot(listOf(row), 0, 2)
        TodayWidgetActions.complete(prefs, row, 0, "day", now)
        val feedback = TodayWidgetActions.feedback(prefs, "day", now)
        val snapshot = TodayWidgetProvider.project(before, feedback, now)
        assertEquals(3, snapshot.done)
        val widget = inflate(snapshot, 180)
        val undo = widget.findViewById<View>(R.id.today_header_undo)
        assertEquals(View.VISIBLE, undo.visibility)
        assertTrue(undo.isClickable)
        val after = now + TodayWidgetActions.UNDO_WINDOW_MS
        val expired = TodayWidgetProvider.project(before, TodayWidgetActions.feedback(prefs, "day", after), after)
        assertEquals(emptyList<TodayWidgetProvider.Row>(), expired.rows)
        assertEquals(3, expired.done)
        assertFalse(TodayWidgetActions.undo(prefs, row.id, feedback.single().token, after))
        val action = JSONArray(TodayWidgetActions.read(prefs)).getJSONObject(0)
        TodayWidgetActions.acknowledge(prefs, setOf(action.getString("receipt")), emptySet())
        val committed = TodayWidgetProvider.Snapshot(emptyList(), 0, 3)
        assertEquals(3, TodayWidgetProvider.project(committed, feedback, now).done)
        assertTrue(TodayWidgetActions.feedback(prefs, "day", after).isEmpty())
    }

    @Test
    fun batchCompletionShowsOpenTasksAndTargetsTheMostRecentTap() = onMain {
        val prefs = context.getSharedPreferences("test_today_batch", Context.MODE_PRIVATE)
        prefs.edit().clear().commit()
        val now = System.currentTimeMillis()
        val tasks = rows.take(5).map { it.copy(pending = false) }
        val base = TodayWidgetProvider.Snapshot(tasks, 2, 0)
        fun snapshot(at: Long) = TodayWidgetProvider.project(base, TodayWidgetActions.feedback(prefs, "day", at), at)

        for (index in 0..2) TodayWidgetActions.complete(prefs, tasks[index], index, "day", now, 60_000)
        val firstToken = TodayWidgetActions.feedback(prefs, "day", now).first().token
        assertTrue(TodayWidgetActions.undo(prefs, tasks[0].id, firstToken, now + 1))
        TodayWidgetActions.complete(prefs, tasks[0], 0, "day", now + 2, 60_000)

        val during = snapshot(now + 10_000)
        val widget = inflate(during, 180)
        val rendered = widget.findViewById<LinearLayout>(R.id.today_rows)
        val undo = widget.findViewById<View>(R.id.today_header_undo)
        assertTrue(undo.isClickable && undo.visibility == View.VISIBLE)
        assertEquals(context.getString(R.string.inbox_list_widget_undo_item, tasks[0].title), undo.contentDescription)
        assertEquals(tasks[3].title, rendered.getChildAt(0).findViewById<TextView>(R.id.today_row_title).text)
        assertTrue(rendered.getChildAt(0).findViewById<View>(R.id.today_row_check).isClickable)
        assertEquals(context.getString(R.string.today_widget_more, 2), widget.findViewById<TextView>(R.id.today_more).text)

        TodayWidgetProvider.viewsAtHeight(context, during, 110f).reapply(context, widget)
        widget.measureAndLayout(110)
        assertEquals(1, rendered.childCount)
        assertEquals(tasks[3].title, rendered.findViewById<TextView>(R.id.today_row_title).text)
        assertEquals(pixels(48), undo.width)
        assertEquals(pixels(48), undo.height)
        val more = widget.findViewById<TextView>(R.id.today_more)
        assertTrue(more.isClickable && more.visibility == View.VISIBLE)
        assertEquals(context.getString(R.string.today_widget_more, 3), more.text)
        assertTrue(widget.visibleHeightContains(rendered))
        val expired = snapshot(now + 60_002)
        assertEquals(tasks.drop(3), expired.rows)
        TodayWidgetProvider.viewsAtHeight(context, expired, 110f).reapply(context, widget)
        assertEquals(View.GONE, undo.visibility)
        assertEquals(View.VISIBLE, more.visibility)
    }

    @Test
    fun undoExpiryKeepsEveryTaskCheckboxAtTheSameScreenCoordinates() = onMain {
        val tasks = rows.take(4).map { it.copy(pending = false) }
        val completed = tasks.first().copy(undoToken = "undo")
        for (height in listOf(110, 180, 300)) {
            val during = TodayWidgetProvider.Snapshot(listOf(completed) + tasks.drop(1), 0, 1,
                latestUndoToken = completed.undoToken)
            val widget = inflate(during, height)
            val rendered = widget.findViewById<LinearLayout>(R.id.today_rows)
            fun targets() = (0 until rendered.childCount).associate { index ->
                val view = rendered.getChildAt(index)
                val check = view.findViewById<View>(R.id.today_row_check)
                val bounds = Rect(0, 0, check.width, check.height)
                (widget as ViewGroup).offsetDescendantRectToMyCoords(check, bounds)
                view.findViewById<TextView>(R.id.today_row_title).text.toString() to bounds
            }
            val before = targets()
            assertTrue(tasks[1].title in before)
            assertFalse(completed.title in before)
            val expired = during.copy(rows = tasks.drop(1), latestUndoToken = null)
            TodayWidgetProvider.viewsAtHeight(context, expired, height.toFloat()).reapply(context, widget)
            widget.measureAndLayout(height)
            assertEquals(before, targets())
            assertEquals(View.GONE, widget.findViewById<View>(R.id.today_header_undo).visibility)
        }
    }

    @Test
    fun coldBatchRefillsInFocusOrderAndUndoesBeyondPublishedPage() = verifyColdBatch(false)

    @Test
    fun coldBatchRefillsInPriorityOrderAndUndoesBeyondPublishedPage() = verifyColdBatch(true)

    private fun verifyColdBatch(priorityFirst: Boolean) {
        val testContext = object : ContextWrapper(snapshotContext) {
            override fun getDir(name: String, mode: Int) =
                File(cacheDir, "today_refill_test/$name").also { it.mkdirs() }
        }
        val file = File(testContext.getDir("flutter", Context.MODE_PRIVATE), "cleartray.sqlite")
        val prefs = testContext.getSharedPreferences("test_today_refill", Context.MODE_PRIVATE)
        val now = System.currentTimeMillis()
        val day = TodayWidgetProvider.localDay()
        val focus = now / 1000
        val statuses = listOf("nextAction", "waiting", "calendar")
        val firstPage = (1..8).joinToString(",") { """{"id":"id-$it","title":"Task $it"}""" }
        SQLiteDatabase.deleteDatabase(file)
        try {
            SQLiteDatabase.openOrCreateDatabase(file, null).use { db ->
                db.execSQL("CREATE TABLE items (id TEXT PRIMARY KEY, title TEXT, status TEXT, " +
                    "focused_at INT, created_at INT, completed_at INT, priority TEXT, focus_rank INT)")
                for (index in 22 downTo 1) {
                    val priority = when (index) {
                        in 1..3 -> "high"
                        in 4..9 -> "medium"
                        in 10..16 -> "low"
                        else -> null
                    }
                    // The high-priority rows were added last. Both modes keep tie order.
                    val created = if (priorityFirst && index <= 9) index + 22 else index
                    db.execSQL("INSERT INTO items VALUES (?, ?, ?, ?, ?, NULL, ?, NULL)",
                        arrayOf<Any?>("id-$index", "Task $index", statuses[index % 3], focus, created, priority))
                }
                db.execSQL("INSERT INTO items VALUES ('carry', 'Carry over', 'nextAction', ?, 0, NULL, NULL, NULL)",
                    arrayOf(focus - 86400 * 2))
                db.execSQL("INSERT INTO items VALUES ('trash', 'Trash', 'trashed', ?, 0, NULL, NULL, NULL)", arrayOf(focus))
                // A carry-over completed today contributes to the done count.
                db.execSQL("INSERT INTO items VALUES ('done', 'Already done', 'done', ?, 0, ?, NULL, NULL)",
                    arrayOf(focus - 86400 * 2, focus))
            }
            prefs.edit().clear().putString("today_snapshot",
                """{"day":"$day","priorityFirst":$priorityFirst,"items":[$firstPage],"more":14,"done":1}""").commit()
            fun read() = TodayWidgetProvider.readSnapshot(testContext, prefs)
            for (index in 1..20) {
                val snapshot = read()
                assertEquals(index, snapshot.done)
                val open = snapshot.rows.filter { it.undoToken == null }
                assertEquals(23 - index, open.size + snapshot.more)
                val row = open.first()
                assertEquals("id-$index", row.id)
                TodayWidgetActions.complete(prefs, row, snapshot.rows.indexOf(row), day, now,
                    undoWindow = if (index == 20) 60_000L else 0L)
            }
            val after = read()
            assertEquals(listOf("id-21", "id-22"), after.rows.filter { it.undoToken == null }.map { it.id })
            assertEquals(21, after.done)
            val undo = after.rows.single { it.undoToken != null }
            assertEquals("id-20", undo.id)
            // Flutter may commit this tap before republishing or acknowledging it.
            SQLiteDatabase.openDatabase(file.path, null, SQLiteDatabase.OPEN_READWRITE).use { db ->
                db.execSQL("UPDATE items SET status = 'done', completed_at = ? WHERE id = 'id-20'", arrayOf(focus))
            }
            assertEquals(21, read().done)
            assertTrue(TodayWidgetActions.undo(prefs, undo.id, undo.undoToken!!, System.currentTimeMillis()))
            val restored = read()
            assertEquals(listOf("id-20", "id-21", "id-22"), restored.rows.map { it.id })
            assertEquals(0, restored.more)
            assertEquals(20, restored.done)
        } finally {
            prefs.edit().clear().commit()
            SQLiteDatabase.deleteDatabase(file)
        }
    }

    @Test
    fun undoRestoresRowEvenIfAppAlreadyPublishedCompletion() = onMain {
        val prefs = context.getSharedPreferences("test_today_undo", Context.MODE_PRIVATE)
        prefs.edit().clear().commit()
        val now = System.currentTimeMillis()
        val row = TodayWidgetProvider.Row("focus", "Reply")
        TodayWidgetActions.complete(prefs, row, 0, "day", now)
        val action = JSONArray(TodayWidgetActions.read(prefs)).getJSONObject(0)
        TodayWidgetActions.acknowledge(prefs, setOf(action.getString("receipt")), emptySet())
        assertTrue(TodayWidgetActions.undo(prefs, row.id, action.getString("token"), now + 1))
        val feedback = TodayWidgetActions.feedback(prefs, "day", now + 1)
        val restored = TodayWidgetProvider.project(TodayWidgetProvider.Snapshot(emptyList(), 0, 1), feedback, now + 1)
        assertEquals(listOf(row), restored.rows)
        assertEquals(0, restored.done)
        val undo = JSONArray(TodayWidgetActions.read(prefs)).getJSONObject(0)
        assertEquals("undo", undo.getString("action"))
        TodayWidgetActions.acknowledge(prefs, setOf(undo.getString("receipt")), emptySet())
        assertTrue(TodayWidgetActions.feedback(prefs, "day", now).isEmpty())
    }

    @Test
    fun midnightExpiresThePublishedDayEvenDuringUndo() {
        val day = LocalDate.of(2026, 11, 28)
        val midnight = day.plusDays(1).atStartOfDay(ZoneId.systemDefault()).toInstant().toEpochMilli()
        val before = midnight - 500
        val row = TodayWidgetProvider.Row("task", "Last task")
        val prefs = snapshotContext.getSharedPreferences("test_midnight", Context.MODE_PRIVATE)
        prefs.edit().clear().putString("today_snapshot",
            """{"day":"$day","items":[{"id":"task","title":"Last task"}],"done":1}""").commit()
        fun read(at: Long) = TodayWidgetProvider.readSnapshot(snapshotContext, prefs, at)
        try {
            assertEquals(listOf(row), read(before).rows)
            assertEquals(midnight, read(before).expiry)
            TodayWidgetActions.complete(prefs, row, 0, day.toString(), before)
            assertEquals(midnight, read(before).expiry)
            val nextDay = read(midnight)
            assertTrue(nextDay.rows.isEmpty())
            assertEquals(0, nextDay.done)
            assertEquals(null, nextDay.expiry)
            assertEquals(TodayWidgetProvider.EmptyAction.PLAN, nextDay.emptyAction)
            assertEquals(1, JSONArray(TodayWidgetActions.read(prefs)).length())
        } finally {
            prefs.edit().clear().commit()
        }
    }

    @Test
    fun morningActionUsesCurrentPlanCandidatesAndQueuedCompletions() {
        val testContext = snapshotContext
        val prefs = testContext.getSharedPreferences("morning_action", Context.MODE_PRIVATE)
        val day = LocalDate.of(2026, 11, 29)
        val start = day.atStartOfDay(ZoneId.systemDefault()).toEpochSecond()
        val file = File(testContext.getDir("flutter", Context.MODE_PRIVATE), "cleartray.sqlite")
        fun read(seconds: Long = start) = TodayWidgetProvider.readSnapshot(testContext, prefs, seconds * 1000)
        val plan = TodayWidgetProvider.EmptyAction.PLAN
        val process = TodayWidgetProvider.EmptyAction.PROCESS
        prefs.edit().clear().putString("today_snapshot", """{"day":"${day.minusDays(1)}","items":[]}""")
            .putInt("inbox_count", 1).commit()
        try {
            SQLiteDatabase.openOrCreateDatabase(file, null).use { db ->
                db.execSQL("CREATE TABLE items (id TEXT PRIMARY KEY, status TEXT, completed_at INT, focused_at INT, " +
                    "defer_until INT, due_at INT, recurrence TEXT)")
                assertEquals(process, read().emptyAction)
                prefs.edit().putInt("inbox_count", 0).commit()
                assertEquals(TodayWidgetProvider.EmptyAction.CAPTURE, read().emptyAction)
                prefs.edit().putInt("inbox_count", 1).commit()
                db.execSQL("INSERT INTO items VALUES ('x','waiting',NULL,NULL,NULL,?,NULL)", arrayOf(start + 172800))
                assertEquals(process, read().emptyAction)
                db.execSQL("UPDATE items SET due_at = ?", arrayOf(start + 3600))
                assertEquals(plan, read().emptyAction)
                db.execSQL("UPDATE items SET status = 'calendar'")
                assertEquals(plan, read().emptyAction)
                db.execSQL("UPDATE items SET status = 'nextAction', defer_until = ?", arrayOf(start + 3600))
                assertEquals(process, read().emptyAction)
                assertEquals((start + 3600) * 1000, read().expiry)
                assertEquals(plan, read(start + 3600).emptyAction)
                db.execSQL("UPDATE items SET focused_at = ?", arrayOf(start - 60))
                assertEquals(plan, read().emptyAction)
                TodayWidgetActions.complete(prefs, TodayWidgetProvider.Row("x", "Task"), 0,
                    day.minusDays(1).toString(), (start - 60) * 1000)
                assertEquals(process, read().emptyAction)
            }
        } finally {
            prefs.edit().clear().commit()
            SQLiteDatabase.deleteDatabase(file)
        }
    }

    @Test
    fun emptyPlanTracksInboxCountWithoutRepublishingToday() = onMain {
        val testContext = snapshotContext
        val prefs = testContext.getSharedPreferences("test_empty_plan_inbox", Context.MODE_PRIVATE)
        val day = TodayWidgetProvider.localDay()
        prefs.edit().clear().putString("today_snapshot",
            """{"day":"$day","items":[],"emptyPlan":true}""").commit()
        fun action() = TodayWidgetProvider.readSnapshot(testContext, prefs).emptyAction
        assertEquals(TodayWidgetProvider.EmptyAction.PLAN, action())
        prefs.edit().putInt("inbox_count", 0).commit()
        assertEquals(TodayWidgetProvider.EmptyAction.CAPTURE, action())
        prefs.edit().putInt("inbox_count", 1).commit()
        assertEquals(TodayWidgetProvider.EmptyAction.PROCESS, action())
    }

    @Test
    fun completingLastRowColdUsesPredictedPlanAndLiveInboxCount() = onMain {
        val testContext = snapshotContext
        val prefs = testContext.getSharedPreferences("test_today_last_row", Context.MODE_PRIVATE)
        val day = TodayWidgetProvider.localDay()
        val row = TodayWidgetProvider.Row("last", "Reply")
        prefs.edit().clear().putInt("inbox_count", 8).commit()
        TodayWidgetActions.complete(prefs, row, 0, day, System.currentTimeMillis() - 60_000)
        fun button(emptyPlan: Boolean): CharSequence {
            prefs.edit().putString("today_snapshot",
                """{"day":"$day","items":[{"id":"last","title":"Reply"}],"emptyPlan":$emptyPlan}""").commit()
            val snapshot = TodayWidgetProvider.readSnapshot(testContext, prefs)
            assertTrue(snapshot.rows.isEmpty())
            assertEquals(1, snapshot.done)
            return inflate(snapshot, 180).findViewById<TextView>(R.id.today_plan_button).text
        }
        assertEquals(context.getString(R.string.shortcut_process_long), button(true))
        assertEquals(context.getString(R.string.today_widget_plan), button(false))
        prefs.edit().putInt("inbox_count", 0).commit()
        assertEquals(context.getString(R.string.shortcut_capture_short), button(true))
        assertEquals(context.getString(R.string.today_widget_plan), button(false))
    }

    @Test
    fun todayTurnedOffSurvivesAStaleDayAndPointsToSettings() = onMain {
        val testContext = snapshotContext
        val prefs = testContext.getSharedPreferences("test_today_off", Context.MODE_PRIVATE)
        // Published days ago: the off state must not decay into "Plan your day".
        prefs.edit().clear().putString("today_snapshot",
            """{"day":"2000-01-01","items":[],"off":true}""").commit()
        val snapshot = TodayWidgetProvider.readSnapshot(testContext, prefs)
        assertEquals(TodayWidgetProvider.EmptyAction.TURN_ON, snapshot.emptyAction)
        val widget = inflate(snapshot, 180)
        assertEquals(context.getString(R.string.today_widget_off),
            widget.findViewById<TextView>(R.id.today_empty_title).text)
        assertEquals(context.getString(R.string.today_widget_turn_on),
            widget.findViewById<TextView>(R.id.today_plan_button).text)
    }

    @Test
    fun emptyActionUsesInboxWhenThereAreNoCandidatesToPlan() = onMain {
        val snapshot = TodayWidgetProvider.Snapshot(emptyList(), 0, 0, TodayWidgetProvider.EmptyAction.PROCESS)
        val widget = inflate(snapshot, 180)
        assertEquals(context.getString(R.string.shortcut_process_long),
            widget.findViewById<TextView>(R.id.today_plan_button).text)
    }

    @Test
    fun expandingAndShrinkingReplaceTheRowsAndOverflow() = onMain {
        val snapshot = TodayWidgetProvider.Snapshot(rows.subList(0, 3), 0, 0)
        val widget = inflate(snapshot, 210)
        val rendered = widget.findViewById<LinearLayout>(R.id.today_rows)
        val overflow = widget.findViewById<TextView>(R.id.today_more)
        assertEquals(3, rendered.childCount)
        assertEquals(View.GONE, overflow.visibility)

        TodayWidgetProvider.viewsAtHeight(context, snapshot, 110f).reapply(context, widget)
        widget.measureAndLayout(110)
        assertEquals(1, rendered.childCount)
        assertEquals(View.VISIBLE, overflow.visibility)
        assertEquals(context.getString(R.string.today_widget_more, 2), overflow.text)
        assertTrue(widget.visibleHeightContains(overflow))
    }

    @Test
    fun widgetPickerPreviewInflatesWithSampleRows() = onMain {
        val preview = RemoteViews(context.packageName, R.layout.trayzero_today_widget_preview)
            .apply(context, FrameLayout(context))
        val root = preview as LinearLayout
        assertEquals(4, root.childCount)
        assertEquals(
            context.getString(R.string.today_widget_preview_task_one),
            (root.getChildAt(1) as TextView).text
        )
    }

    private fun inflate(snapshot: TodayWidgetProvider.Snapshot, height: Int, compact: Boolean = false): View =
        TodayWidgetProvider.viewsAtHeight(context, snapshot, height.toFloat(), compact)
            .apply(context, FrameLayout(context))
            .also { it.measureAndLayout(height) }

    private fun View.measureAndLayout(height: Int) {
        val widthPx = pixels(180)
        val heightPx = pixels(height)
        measure(
            View.MeasureSpec.makeMeasureSpec(widthPx, View.MeasureSpec.EXACTLY),
            View.MeasureSpec.makeMeasureSpec(heightPx, View.MeasureSpec.EXACTLY)
        )
        layout(0, 0, widthPx, heightPx)
    }

    private fun View.visibleHeightContains(child: View): Boolean {
        val rootLocation = IntArray(2)
        val childLocation = IntArray(2)
        getLocationInWindow(rootLocation)
        child.getLocationInWindow(childLocation)
        val childTop = childLocation[1] - rootLocation[1]
        return childTop >= 0 && childTop + child.height <= height
    }

    private fun pixels(dp: Int) = Math.round(dp * context.resources.displayMetrics.density)

    private fun onMain(block: () -> Unit) = instrumentation.runOnMainSync(block)
}
