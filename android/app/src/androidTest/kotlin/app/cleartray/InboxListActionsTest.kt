package app.cleartray

import android.content.Context
import android.content.ContextWrapper
import android.content.SharedPreferences
import android.database.sqlite.SQLiteDatabase
import java.io.File
import es.antonborri.home_widget.HomeWidgetPlugin
import androidx.test.platform.app.InstrumentationRegistry
import org.json.JSONArray
import org.junit.After
import org.junit.Assert.*
import org.junit.Before
import org.junit.Test

class InboxListActionsTest {
    // Keep the fixture separate from the installed app's real widget data.
    private val context = object : ContextWrapper(InstrumentationRegistry.getInstrumentation().targetContext) {
        override fun getDir(name: String, mode: Int) =
            File(baseContext.cacheDir, "test-inbox-list-actions-$name").apply { mkdirs() }

        override fun getNoBackupFilesDir() = File(baseContext.cacheDir, "test-inbox-list-actions")

        override fun getSharedPreferences(name: String, mode: Int): SharedPreferences =
            baseContext.getSharedPreferences("test-inbox-list-actions", Context.MODE_PRIVATE)
    }
    private val prefs get() = context.getSharedPreferences("test-inbox-list-actions", Context.MODE_PRIVATE)
    private fun queue() = JSONArray(InboxListActions.read(context))
    private fun feedback() = InboxListActions.feedback(prefs)

    @Before fun setUp() {
        prefs.edit().clear().putString("inbox_snapshot",
            """{"v":1,"count":1,"items":[{"id":"a","title":"Review notes"}]}""").commit()
    }

    @After fun tearDown() {
        prefs.edit().clear().commit()
    }

    @Test fun undoAfterCommitRetainsTheTitleAndUsesTheOriginalToken() {
        assertTrue(InboxListActions.enqueue(context, "a", null))
        val complete = queue().getJSONObject(0)
        prefs.edit().putString("inbox_snapshot", """{"v":1,"count":0,"items":[]}""").commit()
        InboxListActions.acknowledge(context, setOf(complete.getString("receipt")), emptySet())
        assertEquals(0, queue().length())
        val row = feedback().single()
        assertEquals("Review notes", row.title)
        assertTrue(row.expires > System.currentTimeMillis())
        assertFalse(InboxListActions.enqueue(context, "a", "stale-token"))
        assertTrue(InboxListActions.enqueue(context, "a", row.token))
        val undo = queue().getJSONObject(0)
        assertEquals("undo", undo.getString("action"))
        assertEquals(complete.getString("token"), undo.getString("token"))
        assertTrue(feedback().single().undoing)
        InboxListActions.acknowledge(context, setOf(undo.getString("receipt")), emptySet())
        assertTrue(feedback().isEmpty())
    }

    @Test fun undoBeforeAcknowledgementSurvivesPartialDrain() {
        assertTrue(InboxListActions.enqueue(context, "a", null))
        assertFalse(InboxListActions.enqueue(context, "a", null))
        val complete = queue().getJSONObject(0)
        assertTrue(InboxListActions.enqueue(context, "a", complete.getString("token")))
        assertFalse(InboxListActions.enqueue(context, "a", complete.getString("token")))
        assertEquals(2, queue().length())
        InboxListActions.acknowledge(context, setOf(complete.getString("receipt")), emptySet())
        assertTrue(feedback().single().undoing)
        assertEquals("undo", queue().getJSONObject(0).getString("action"))
    }

    @Test fun completionImmediatelyFreesTheRowAndExpiryKeepsItFree() {
        prefs.edit().putString("inbox_snapshot",
            """{"v":1,"count":2,"items":[{"id":"a","title":"Review notes"},{"id":"b","title":"Call Alex"}]}""").commit()
        val snapshot = InboxListWidgetProvider.readSnapshot(context, prefs)
        val now = System.currentTimeMillis()
        assertTrue(InboxListActions.enqueue(context, "a", null, now))
        val completion = feedback().single()
        assertTrue(completion.expires > now)
        assertEquals(listOf("b"), InboxListWidgetProvider.displayRows(snapshot.rows, feedback()).map { it.id })
        val expired = InboxListActions.feedback(prefs, completion.expires)
        assertEquals(listOf("b"), InboxListWidgetProvider.displayRows(snapshot.rows, expired).map { it.id })
        assertEquals(1, snapshot.displayedCount(expired))
        assertFalse(InboxListActions.enqueue(context, "a", completion.token, completion.expires))
        assertFalse(InboxListActions.enqueue(context, "a", null, completion.expires))
        assertEquals(1, queue().length())
        InboxListActions.acknowledge(context, setOf(queue().getJSONObject(0).getString("receipt")), emptySet())
        assertTrue(InboxListActions.feedback(prefs, completion.expires).isEmpty())
    }

    @Test fun restoredRowCanBeCompletedAgainBeforeUndoIsApplied() {
        assertTrue(InboxListActions.enqueue(context, "a", null))
        val first = queue().getJSONObject(0)
        val firstToken = first.getString("token")
        val expires = feedback().single().expires
        // Flutter published the first completion. The restored row now exists
        // only in the native overlay, and must still have a working checkbox.
        prefs.edit().putString("inbox_snapshot", """{"v":1,"count":0,"items":[]}""").commit()
        InboxListActions.acknowledge(context, setOf(first.getString("receipt")), emptySet())
        assertEquals(expires, feedback().single().expires)
        assertTrue(InboxListActions.enqueue(context, "a", firstToken))
        val snapshot = InboxListWidgetProvider.readSnapshot(context, prefs)
        val restored = InboxListWidgetProvider.displayRows(snapshot.rows, feedback()).single()
        assertEquals("a", restored.id)
        assertEquals(1, snapshot.displayedCount(feedback()))
        assertTrue(InboxListActions.enqueue(context, "a", null))
        val actions = queue()
        assertEquals(listOf("undo", "complete"), (0 until actions.length()).map { actions.getJSONObject(it).getString("action") })
        val token = actions.getJSONObject(1).getString("token")
        assertNotEquals(firstToken, token)
        assertFalse(InboxListActions.enqueue(context, "a", firstToken))
        InboxListActions.acknowledge(context, setOf(actions.getJSONObject(0).getString("receipt")), emptySet())
        assertEquals(token, feedback().single().token)
        assertEquals(0, snapshot.displayedCount(feedback()))
    }

    @Test fun consecutiveUndosRestoreThePublishedInboxOrder() {
        prefs.edit().putString("inbox_snapshot",
            """{"v":1,"count":3,"items":[{"id":"a","title":"A"},{"id":"b","title":"B"},{"id":"c","title":"C"}]}""").commit()
        assertTrue(InboxListActions.enqueue(context, "a", null))
        assertTrue(InboxListActions.enqueue(context, "b", null))
        prefs.edit().putString("inbox_snapshot", """{"v":1,"count":1,"items":[{"id":"c","title":"C"}]}""").commit()
        val receipts = queue().let { batch -> (0 until batch.length()).map { batch.getJSONObject(it).getString("receipt") } }
        InboxListActions.acknowledge(context, receipts.toSet(), emptySet())
        val remaining = InboxListWidgetProvider.readSnapshot(context, prefs).rows
        for (entry in feedback().asReversed()) {
            assertTrue(InboxListActions.enqueue(context, entry.id, entry.token))
        }
        assertEquals(listOf("a", "b", "c"), InboxListWidgetProvider.displayRows(remaining, feedback()).map { it.id })
    }

    @Test fun legacyQueuedCompletionExpiresRelativeToItsTap() {
        val now = System.currentTimeMillis()
        val at = now - 60_000
        prefs.edit().putString(InboxListActions.KEY,
            """[{"id":"a","action":"complete","token":"old","receipt":"receipt","at":$at}]""")
            .putString("inbox_list_feedback", """[{"id":"a","title":"Review notes","position":0,"token":"old"}]""").commit()
        val snapshot = InboxListWidgetProvider.readSnapshot(context, prefs)
        assertTrue(InboxListWidgetProvider.displayRows(snapshot.rows, feedback()).isEmpty())
        assertEquals(0, snapshot.displayedCount(feedback()))
        assertFalse(InboxListActions.enqueue(context, "a", "old", now))
        assertEquals(1, queue().length())
    }

    @Test fun malformedActionCanBeAcknowledgedAlongsideAValidCompletion() {
        assertTrue(InboxListActions.enqueue(context, "a", null))
        val actions = queue()
        val receipt = actions.getJSONObject(0).getString("receipt")
        actions.put(org.json.JSONObject().put("receipt", "malformed")).put(3)
        prefs.edit().putString(InboxListActions.KEY, actions.toString()).commit()
        InboxListActions.acknowledge(context, setOf(receipt, "malformed"), emptySet())
        assertEquals(0, queue().length())
        assertTrue(feedback().single().expires > System.currentTimeMillis())
    }

    @Test fun coldBatchCanCompleteAndUndoAcrossMultiplePages() {
        val file = File(context.getDir("flutter", Context.MODE_PRIVATE), "cleartray.sqlite")
        SQLiteDatabase.deleteDatabase(file)
        try {
            SQLiteDatabase.openOrCreateDatabase(file, null).use { db ->
                db.execSQL("CREATE TABLE items (id TEXT PRIMARY KEY, title TEXT, status TEXT, sort_order INT, created_at INT)")
                for (i in 1..32) {
                    db.execSQL("INSERT INTO items VALUES (?, ?, 'inbox', 0, ?)", arrayOf<Any>("id-$i", "Task $i", i))
                }
            }
            val firstPage = (32 downTo 25).joinToString(",") { """{"id":"id-$it","title":"Task $it"}""" }
            prefs.edit().putString("inbox_snapshot", """{"v":1,"count":32,"items":[$firstPage]}""").commit()
            for (i in 32 downTo 1) {
                val snapshot = InboxListWidgetProvider.readSnapshot(context, prefs)
                val pending = feedback()
                assertEquals(i, snapshot.displayedCount(pending))
                val next = InboxListWidgetProvider.displayRows(snapshot.rows, pending)
                    .first()
                assertEquals("id-$i", next.id)
                assertTrue(InboxListActions.enqueue(context, next.id, null))
            }
            // A distinct SharedPreferences namespace recreates the uncached
            // process-death path from only the durable publication and actions.
            val restarted = object : ContextWrapper(context) {
                override fun getSharedPreferences(name: String, mode: Int) =
                    InstrumentationRegistry.getInstrumentation().targetContext
                        .getSharedPreferences("test-inbox-restarted", mode)
            }
            val restartedPrefs = HomeWidgetPlugin.getData(restarted)
            try {
                val editor = restartedPrefs.edit().clear()
                for ((key, value) in prefs.all) if (value is String) editor.putString(key, value)
                editor.commit()
                val restored = InboxListWidgetProvider.readSnapshot(restarted, restartedPrefs)
                assertEquals(0, restored.displayedCount(InboxListActions.feedback(restartedPrefs)))
            } finally {
                restartedPrefs.edit().clear().commit()
            }
            val latest = feedback().last()
            assertTrue(InboxListActions.enqueue(context, latest.id, latest.token))
            val snapshot = InboxListWidgetProvider.readSnapshot(context, prefs)
            assertEquals(1, snapshot.displayedCount(feedback()))
            assertEquals("id-1", InboxListWidgetProvider.displayRows(snapshot.rows, feedback())
                .single().id)
        } finally {
            SQLiteDatabase.deleteDatabase(file)
        }
    }

    @Test fun rejectedCompletionRemovesStaleUndo() {
        assertTrue(InboxListActions.enqueue(context, "a", null))
        val complete = queue().getJSONObject(0)
        InboxListActions.acknowledge(context, setOf(complete.getString("receipt")),
            setOf(complete.getString("token")))
        assertTrue(feedback().isEmpty())
        assertFalse(InboxListActions.enqueue(context, "a", complete.getString("token")))
    }
}
