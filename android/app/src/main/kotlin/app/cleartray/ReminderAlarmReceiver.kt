package app.cleartray

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import android.util.Log
import androidx.annotation.Keep
import androidx.annotation.RequiresApi
import androidx.core.app.CoreComponentFactory
import com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver
import java.time.Instant

/**
 * Posts a reminder when its alarm fires, as the plugin does, except that one
 * with a timeout ends when it would have had the alarm been on time.
 *
 * Some phones deliver exact alarms up to an hour late. Android counts
 * `timeoutAfter` from when a notification posts, so a late "Soon" or "Ready"
 * would stay next to its "Due". See [LateReminders].
 */
class ReminderAlarmReceiver : ScheduledNotificationReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        try {
            val details = intent.getStringExtra(DETAILS)
            if (details != null) {
                val settled = LateReminders.settleOne(details, Instant.now())
                if (settled == null) {
                    LateReminders.forget(context, details)
                    return
                }
                intent.putExtra(DETAILS, settled)
            }
        } catch (e: Exception) {
            // A reminder that stays too long is better than none.
            Log.w(TAG, "A late reminder was left as it is", e)
        }
        super.onReceive(context, intent)
    }

    companion object {
        /** `FlutterLocalNotificationsPlugin.NOTIFICATION_DETAILS`. */
        const val DETAILS = "notificationDetails"
        private const val TAG = "ReminderAlarmReceiver"
    }
}

/**
 * Creates [ReminderAlarmReceiver] in place of the plugin's receiver, whose
 * class the plugin names in every alarm. Android 8.1 and older do not use
 * this and keep the plugin's own.
 */
@Keep
@RequiresApi(Build.VERSION_CODES.P)
class AppComponentFactory : CoreComponentFactory() {
    override fun instantiateReceiver(
        cl: ClassLoader,
        className: String,
        intent: Intent?,
    ): BroadcastReceiver =
        if (className == PLUGIN_RECEIVER) {
            ReminderAlarmReceiver()
        } else {
            super.instantiateReceiver(cl, className, intent)
        }

    private companion object {
        const val PLUGIN_RECEIVER =
            "com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver"
    }
}
