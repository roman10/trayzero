package app.cleartray

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.view.HapticFeedbackConstants
import android.app.Activity
import android.app.ActivityManager
import java.lang.ref.WeakReference
import androidx.core.splashscreen.SplashScreen.Companion.installSplashScreen
import es.antonborri.home_widget.HomeWidgetLaunchIntent

class MainActivity : FlutterActivity() {
    companion object {
        private var liveHost = WeakReference<MainActivity>(null)

        /** A different launcher component must not create a second Flutter engine. */
        fun bringExistingTaskToFront(from: Activity): Boolean {
            val host = liveHost.get() ?: return false
            if (host.isFinishing || host.isDestroyed || host.taskId == from.taskId) return false
            val task = from.getSystemService(ActivityManager::class.java).appTasks
                .firstOrNull { it.taskInfo.taskId == host.taskId } ?: return false
            task.moveToFront()
            return true
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        // The manifest supplies a neutral starting window for direct entrypoints.
        // Once native code runs, use the current icon for the compat splash too.
        setTheme(AppIconManager(this).splashTheme())
        installSplashScreen()
        normalizeLink(intent)
        super.onCreate(savedInstanceState)
        liveHost = WeakReference(this)
        AppShortcuts.publish(this)
    }

    override fun onNewIntent(intent: Intent) {
        normalizeLink(intent)
        // A retained task can receive this before Dart subscribes to widget
        // events. Keep the latest intent for home_widget's initial read.
        setIntent(intent)
        super.onNewIntent(intent)
    }

    /**
     * Route external links through home_widget. Keep the original URI so
     * Dart receives the share or pairing fragment.
     */
    private fun normalizeLink(intent: Intent?) {
        if (intent?.action != Intent.ACTION_VIEW) return
        val uri = intent.data ?: return
        val isTrayzeroHost = uri.host.equals("trayzero.app", ignoreCase = true)
        val isWebLink = uri.scheme.equals("https", ignoreCase = true) &&
            when (uri.path) {
                "/s" -> isTrayzeroHost || uri.host.equals("www.trayzero.app", ignoreCase = true)
                "/pair" -> isTrayzeroHost
                else -> false
            }
        if (uri.scheme == "cleartray" || isWebLink) {
            intent.action = HomeWidgetLaunchIntent.HOME_WIDGET_LAUNCH_ACTION
        }
    }

    override fun onDestroy() {
        if (liveHost.get() === this) liveHost.clear()
        super.onDestroy()
    }

    private var playBilling: PlayBillingChannel? = null
    private var folderBackup: FolderBackupChannel? = null
    private var syncFolder: SyncFolderChannel? = null
    private var lanDiscovery: LanDiscoveryChannel? = null
    private var bluetoothSync: BluetoothSyncChannel? = null
    private var calendarEvents: CalendarEventsChannel? = null
    private var hapticsChannel: MethodChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        playBilling = PlayBillingChannel(this, flutterEngine.dartExecutor.binaryMessenger)
        folderBackup = FolderBackupChannel(this, flutterEngine.dartExecutor.binaryMessenger)
        syncFolder = SyncFolderChannel(this, flutterEngine.dartExecutor.binaryMessenger)
        lanDiscovery = LanDiscoveryChannel(this, flutterEngine.dartExecutor.binaryMessenger)
        bluetoothSync = BluetoothSyncChannel(this, flutterEngine.dartExecutor.binaryMessenger)
        calendarEvents = CalendarEventsChannel(this, flutterEngine.dartExecutor.binaryMessenger)
        hapticsChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "app.cleartray/haptics"
        ).apply {
            setMethodCallHandler { call, result ->
                val decorView = window.decorView
                when (call.method) {
                    "setEnabled" -> {
                        val enabled = call.arguments as? Boolean
                        if (enabled == null) {
                            result.error("invalid_argument", "Expected a boolean", null)
                            return@setMethodCallHandler
                        }
                        // Flutter's PlatformPlugin requests haptics on this view.
                        decorView.isHapticFeedbackEnabled = enabled
                        result.success(null)
                    }
                    "confirm" -> {
                        val effect = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                            HapticFeedbackConstants.CONFIRM
                        } else {
                            HapticFeedbackConstants.VIRTUAL_KEY
                        }
                        decorView.performHapticFeedback(effect)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
        }
        val icons = AppIconManager(this)
        LaunchLinks.channel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            LaunchLinks.CHANNEL
        ).apply {
            // iOS holds App Intent links here; Android launches go through
            // home_widget, so there is never a pending link.
            setMethodCallHandler { call, result ->
                try {
                    when (call.method) {
                        "takePending" -> result.success(null)
                        "refreshShortcuts" -> result.success(AppShortcuts.publish(this@MainActivity))
                        "setWidgetColors" -> {
                            WidgetColors.save(this@MainActivity, call.arguments as String)
                            result.success(null)
                        }
                        "setWidgetClock" -> {
                            WidgetClock.setEnabled(this@MainActivity, call.arguments as Boolean)
                            result.success(null)
                        }
                        "pinInboxWidget" -> result.success(
                            CleartrayInboxWidgetProvider.requestPin(this@MainActivity)
                        )
                        "publishInboxSnapshot" -> result.success(
                            InboxListWidgetProvider.publishSnapshot(this@MainActivity, call.arguments as String)
                        )
                        "readExternalQueue" -> {
                            result.success(ExternalQueue.readQueue(this@MainActivity, call.arguments as? String))
                        }
                        "acknowledgeExternalQueue" -> {
                            val key = call.argument<String>("key")
                            val receipts = call.argument<List<String>>("receipts").orEmpty()
                            val rejected = call.argument<List<String>>("rejectedTokens").orEmpty()
                            ExternalQueue.acknowledge(this@MainActivity, key, receipts.toSet(), rejected.toSet())
                            if (key == ExternalQueue.CAPTURES_KEY || key == InboxListActions.KEY) {
                                CleartrayInboxWidgetProvider.refresh(this@MainActivity)
                            }
                            if (key == TodayWidgetActions.KEY) TodayWidgetProvider.refreshAll(this@MainActivity)
                            result.success(null)
                        }
                        else -> result.notImplemented()
                    }
                } catch (error: Exception) {
                    result.error("external_queue_failed", error.message, null)
                }
            }
        }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "app.cleartray/app_icon")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getState" -> result.success(icons.state())
                    "setIcon" -> {
                        val icon = call.argument<String>("icon")
                        try {
                            requireNotNull(icon) { "Missing app icon" }
                            val state = icons.setIcon(icon)
                            // Shortcuts belong to the launcher alias that is now enabled.
                            AppShortcuts.publish(this)
                            result.success(state)
                        } catch (error: IllegalArgumentException) {
                            result.error("invalid_icon", error.message, null)
                        } catch (error: Exception) {
                            result.error("icon_change_failed", error.message, null)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }
    override fun onPause() {
        super.onPause()
        lanDiscovery?.onPause()
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        if (bluetoothSync?.onRequestPermissionsResult(requestCode) == true) return
        if (lanDiscovery?.onRequestPermissionsResult(requestCode, grantResults) == true) return
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (folderBackup?.onActivityResult(requestCode, resultCode, data) == true) return
        super.onActivityResult(requestCode, resultCode, data)
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        playBilling?.dispose()
        playBilling = null
        folderBackup?.dispose()
        folderBackup = null
        syncFolder?.dispose()
        syncFolder = null
        lanDiscovery?.dispose()
        lanDiscovery = null
        bluetoothSync?.dispose()
        bluetoothSync = null
        calendarEvents?.dispose()
        calendarEvents = null
        hapticsChannel?.setMethodCallHandler(null)
        hapticsChannel = null
        LaunchLinks.channel = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
