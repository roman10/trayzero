package app.cleartray

import android.content.ContentResolver
import android.content.Context
import android.os.Handler
import android.os.Looper
import android.provider.CalendarContract.Events
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

/**
 * Says which events a calendar still holds, from the events table itself.
 *
 * device_calendar looks ids up among event instances over all time: a few
 * repeating events become thousands of rows, each with two more queries, which
 * takes over a minute.
 */
internal class CalendarEventsChannel(context: Context, messenger: BinaryMessenger) {
    private val resolver = context.applicationContext.contentResolver
    private val worker = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())
    private val channel = MethodChannel(messenger, "app.cleartray/calendar_events")

    init {
        channel.setMethodCallHandler { call, result ->
            if (call.method != "existing") {
                result.notImplemented()
                return@setMethodCallHandler
            }
            val calendarId = call.argument<String>("calendarId")?.toLongOrNull()
            val ids = call.argument<List<String>>("eventIds").orEmpty().mapNotNull(String::toLongOrNull)
            worker.execute {
                try {
                    requireNotNull(calendarId) { "Invalid calendar id" }
                    val found = existing(resolver, calendarId, ids)
                    main.post { result.success(found) }
                } catch (error: Exception) {
                    main.post { result.error("lookup_failed", error.message, null) }
                }
            }
        }
    }

    fun dispose() {
        channel.setMethodCallHandler(null)
        worker.shutdown()
    }

    private fun existing(resolver: ContentResolver, calendarId: Long, ids: List<Long>): List<String> =
        ids.chunked(CHUNK).flatMap { chunk ->
            val cursor = checkNotNull(
                resolver.query(
                    Events.CONTENT_URI,
                    arrayOf(Events._ID),
                    "${Events.CALENDAR_ID} = $calendarId AND ${Events.DELETED} != 1 AND " +
                        "${Events._ID} IN (${chunk.joinToString()})",
                    null,
                    null,
                )
            ) { "No calendar provider" }
            cursor.use { buildList { while (it.moveToNext()) add(it.getLong(0).toString()) } }
        }

    private companion object {
        const val CHUNK = 500
    }
}
