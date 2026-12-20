package app.cleartray

import android.content.BroadcastReceiver
import android.content.Context
import android.os.Handler
import android.os.Looper
import android.util.Log
import io.flutter.FlutterInjector
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugin.common.MethodChannel
import org.json.JSONObject

/**
 * Settles a widget tap's reminders while the app is not running (ADR 0031):
 * a completion cancels the Item's reminders and sets a repeating Item's next
 * ones, and an Undo cancels those again. The rules are Dart's
 * (`widgetTapReminders` in local_notification_scheduler.dart), run in a
 * short-lived engine, so the plugin cancels its own alarms, its saved
 * schedule and the showing notification, and there is one implementation of
 * a Done from a closed app.
 *
 * A live app gets no taps here: the widget receivers signal it, and its queue
 * drain applies and reconciles them at once.
 *
 * Main thread only: widget receivers and the method channel both run there.
 */
internal object WidgetTapReminders {
    private const val CHANNEL = "app.cleartray/widget_tap_reminders"
    private const val LIBRARY = "package:cleartray/infrastructure/local_notification_scheduler.dart"
    private const val ENTRY_POINT = "widgetTapReminders"
    /** Within a receiver's time limit, so an engine that never asks is torn down. */
    private const val TIMEOUT_MS = 9_000L

    private val handler = Handler(Looper.getMainLooper())
    private val taps = WidgetTapQueue()
    private val receivers = mutableListOf<BroadcastReceiver.PendingResult>()
    private var engine: FlutterEngine? = null
    private val timeout = Runnable {
        Log.w(TAG, "Widget tap reminders timed out; the app settles them when it next runs")
        taps.clear()
        stop()
    }

    fun completed(receiver: BroadcastReceiver, context: Context, id: String, at: Long) =
        settle(receiver, context, WidgetTapQueue.done(id, at))

    fun undone(receiver: BroadcastReceiver, context: Context, id: String, at: Long) =
        settle(receiver, context, WidgetTapQueue.undo(id, at))

    private fun settle(receiver: BroadcastReceiver, context: Context, tap: JSONObject) {
        if (LaunchLinks.channel != null) return
        taps.add(tap)
        // Keeps the process up until the taps are settled.
        receiver.goAsync()?.let(receivers::add)
        if (engine == null) start(context.applicationContext)
    }

    private fun start(context: Context) {
        try {
            val loader = FlutterInjector.instance().flutterLoader()
            loader.startInitialization(context)
            loader.ensureInitializationComplete(context, null)
            val started = FlutterEngine(context)
            engine = started
            MethodChannel(started.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
                if (call.method != "take") return@setMethodCallHandler result.notImplemented()
                val next = taps.take()
                result.success(next?.toString())
                if (next == null) stop()
            }
            handler.postDelayed(timeout, TIMEOUT_MS)
            started.dartExecutor.executeDartEntrypoint(
                DartExecutor.DartEntrypoint(loader.findAppBundlePath(), LIBRARY, ENTRY_POINT))
        } catch (error: Exception) {
            Log.e(TAG, "Could not settle widget tap reminders", error)
            taps.clear()
            stop()
        }
    }

    /** Destroys the engine after its last reply. A tap arriving meanwhile starts a new one. */
    private fun stop() {
        handler.removeCallbacks(timeout)
        val stopped = engine
        engine = null
        receivers.forEach { it.finish() }
        receivers.clear()
        if (stopped != null) handler.post { stopped.destroy() }
    }

    private const val TAG = "TrayzeroWidget"
}

/** The widget taps waiting for the engine, oldest first. In tap order, so an Undo follows its completion. */
internal class WidgetTapQueue {
    private val taps = ArrayDeque<JSONObject>()

    fun add(tap: JSONObject) = taps.addLast(tap)
    fun take(): JSONObject? = taps.removeFirstOrNull()
    fun clear() = taps.clear()

    companion object {
        /** The wire form `WidgetTap.tryDecode` reads. */
        fun done(id: String, at: Long): JSONObject = tap(id, "done", at)
        fun undo(id: String, at: Long): JSONObject = tap(id, "undo", at)
        private fun tap(id: String, kind: String, at: Long) =
            JSONObject().put("id", id).put("kind", kind).put("at", at)
    }
}
