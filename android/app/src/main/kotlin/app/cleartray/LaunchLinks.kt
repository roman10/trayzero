package app.cleartray

import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.net.Uri
import android.os.Handler
import android.os.Looper
import android.system.Os
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetPlugin
import io.flutter.plugin.common.MethodChannel
import org.json.JSONArray
import org.json.JSONObject
import java.io.File
import java.io.FileOutputStream
import java.util.UUID

/**
 * System entry points that open the main app (ADR 0009). Send `cleartray://`
 * links with home_widget's launch action for both cold and warm starts.
 */
object LaunchLinks {
    const val CHANNEL = "app.cleartray/launch_link"

    fun intent(context: Context, link: String): Intent =
        Intent(context, MainActivity::class.java)
            .setAction(HomeWidgetLaunchIntent.HOME_WIDGET_LAUNCH_ACTION)
            .setData(Uri.parse(link))

    fun pendingIntent(context: Context, link: String): PendingIntent =
        HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java, Uri.parse(link))

    /** Set while a Flutter engine is attached; lets native code signal queued work. */
    @Volatile
    var channel: MethodChannel? = null

    /** Ask a live app to drain the queue now instead of on its next resume. */
    fun notifyQueueChanged() {
        Handler(Looper.getMainLooper()).post {
            channel?.invokeMethod("queueChanged", null)
        }
    }
}

/**
 * The widget receiver and Flutter's method channel both run in this process.
 * Serialize the read/modify/write operations so an acknowledgment cannot
 * overwrite a concurrently queued tap.
 */
object ExternalQueue {
    const val SNAPSHOT_KEY = "today_snapshot"
    const val COMPLETIONS_KEY = "today_completions"
    const val CAPTURES_KEY = "inbox_captures"
    private const val RECEIPT = "receipt"

    @Synchronized
    fun pendingCompletionIds(context: Context): Set<String> =
        readEntries(HomeWidgetPlugin.getData(context))
            .map { it.optString("id") }
            .filter { it.isNotEmpty() }
            .toSet()

    @Synchronized
    fun appendCapture(context: Context, text: String) {
        val file = captureFile(context)
        val queue = readCaptures(file)
        queue.put(JSONObject()
            .put(RECEIPT, UUID.randomUUID().toString())
            .put("text", text)
            .put("at", System.currentTimeMillis()))
        writeCaptures(file, queue)
    }

    @Synchronized
    fun pendingCaptures(context: Context): JSONArray = readCaptures(captureFile(context))

    @Synchronized
    fun readQueue(context: Context, key: String?): String {
        return when (key) {
            TodayWidgetActions.KEY -> TodayWidgetActions.read(HomeWidgetPlugin.getData(context))
            InboxListActions.KEY -> InboxListActions.read(context)
            CAPTURES_KEY -> readCaptures(captureFile(context)).toString()
            COMPLETIONS_KEY -> readCompletions(context)
            else -> "[]"
        }
    }

    private fun readCompletions(context: Context): String {
        val prefs = HomeWidgetPlugin.getData(context)
        val queue = readEntries(prefs)
        // Stable receipts also identify each distinct entry queued before upgrade.
        var migrated = false
        queue.forEach { entry ->
            if (entry.optString(RECEIPT, "").isEmpty()) {
                entry.put(RECEIPT, UUID.randomUUID().toString())
                migrated = true
            }
        }
        if (migrated) persist(prefs, queue)
        return JSONArray(queue).toString()
    }

    @Synchronized
    fun acknowledge(context: Context, key: String?, receipts: Set<String>, rejectedTokens: Set<String> = emptySet()) {
        when (key) {
            CAPTURES_KEY -> {
                val file = captureFile(context)
                val queue = readCaptures(file)
                val remaining = JSONArray()
                for (index in 0 until queue.length()) {
                    val entry = queue.getJSONObject(index)
                    if (entry.optString(RECEIPT) !in receipts) remaining.put(entry)
                }
                if (remaining.length() != queue.length()) writeCaptures(file, remaining)
            }
            TodayWidgetActions.KEY -> TodayWidgetActions.acknowledge(HomeWidgetPlugin.getData(context), receipts, rejectedTokens)
            InboxListActions.KEY -> InboxListActions.acknowledge(context, receipts, rejectedTokens)
            COMPLETIONS_KEY -> acknowledgeCompletions(context, receipts)
        }
    }

    private fun acknowledgeCompletions(context: Context, receipts: Set<String>) {
        val prefs = HomeWidgetPlugin.getData(context)
        val queue = readEntries(prefs)
        val remaining = queue.filterNot { it.optString(RECEIPT, "") in receipts }
        if (remaining.size != queue.size) persist(prefs, remaining)
    }

    private fun captureFile(context: Context) =
        File(context.noBackupFilesDir, "$CAPTURES_KEY.json")

    private fun readCaptures(file: File): JSONArray =
        if (file.exists()) JSONArray(file.readText()) else JSONArray()

    private fun writeCaptures(file: File, queue: JSONArray) {
        // The old queue remains readable if writing or replacing it fails.
        val pending = File(file.parentFile, "${file.name}.tmp")
        try {
            FileOutputStream(pending).use { output ->
                output.write(queue.toString().toByteArray(Charsets.UTF_8))
                output.fd.sync()
            }
            Os.rename(pending.path, file.path)
        } finally {
            pending.delete()
        }
    }

    private fun readEntries(prefs: SharedPreferences): MutableList<JSONObject> {
        val queue = runCatching {
            JSONArray(prefs.getString(COMPLETIONS_KEY, "[]"))
        }.getOrElse { JSONArray() }
        return (0 until queue.length()).mapNotNull { queue.optJSONObject(it) }.toMutableList()
    }

    private fun persist(prefs: SharedPreferences, queue: List<JSONObject>) {
        check(prefs.edit().putString(COMPLETIONS_KEY, JSONArray(queue).toString()).commit()) {
            "Could not write external completion queue"
        }
    }
}
