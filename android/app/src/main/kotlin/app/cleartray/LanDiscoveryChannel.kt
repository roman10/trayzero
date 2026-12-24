package app.cleartray

import android.app.Activity
import android.app.AppOpsManager
import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.ConnectivityManager
import android.net.LinkProperties
import android.net.NetworkCapabilities
import android.net.nsd.NsdManager
import android.net.nsd.NsdServiceInfo
import android.net.wifi.WifiManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.Process
import android.provider.Settings
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.net.Inet4Address
import java.net.NetworkInterface
import java.net.SocketException

/** Publishes and resolves the Trayzero sync service through Android NSD. */
internal class LanDiscoveryChannel(private val activity: Activity, messenger: BinaryMessenger) {
    private val channel = MethodChannel(messenger, "app.cleartray/lan_discovery")
    private val nsd = activity.getSystemService(NsdManager::class.java)
    private val wifi = activity.applicationContext.getSystemService(WifiManager::class.java)
    private val connectivity = activity.getSystemService(ConnectivityManager::class.java)
    private val main = Handler(Looper.getMainLooper())
    private var lookup: Lookup? = null

    private var publication: Publication? = null
    private val permissionReplies = mutableListOf<MethodChannel.Result>()

    private val prefs = activity.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    /** Whether Android no longer asks. Kept on disk so a restart still knows. */
    private var permissionBlocked: Boolean
        get() = prefs.getBoolean(BLOCKED_KEY, false)
        set(value) {
            if (value != permissionBlocked) prefs.edit().putBoolean(BLOCKED_KEY, value).apply()
        }

    /** Whether Android had a rationale to show before the open request. */
    private var rationaleBeforeRequest = false

    /**
     * Whether the activity paused during the open request. Android shows its
     * prompt as an activity of its own, so no pause means no prompt.
     */
    private var pausedDuringRequest = false

    init {
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "resolve", "advertise" -> {
                    val hostId = call.argument<String>("hostId")
                    if (hostId == null || !HOST_ID.matches(hostId)) {
                        result.error("invalid_argument", null, null)
                    } else if (call.method == "resolve") {
                        resolve(hostId, result)
                    } else {
                        val port = call.argument<Int>("port")
                        if (port == null || port !in 1..65535) {
                            result.error("invalid_argument", null, null)
                        } else {
                            advertise(hostId, port, result)
                        }
                    }
                }
                "stop" -> stop { result.success(null) }
                "localAddresses" -> result.success(localAddresses())
                "hasLocalNetwork" -> result.success(hasLocalNetwork())
                "localNetworkAccess" -> result.success(localNetworkAccess())
                "requestLocalNetwork" -> requestLocalNetwork(result)
                "openWifiSettings" -> result.success(open(Settings.ACTION_WIFI_SETTINGS))
                "openBluetoothSettings" -> result.success(open(Settings.ACTION_BLUETOOTH_SETTINGS))
                else -> result.notImplemented()
            }
        }
    }

    /**
     * Android 17 enforces local network access for every app that declares the
     * permission, whatever SDK it targets: the implicit grant older targets
     * get through INTERNET is withdrawn once the permission is declared. So
     * only the permission, with its app op, says whether sync can reach other
     * devices.
     */
    private fun localNetworkAccess(): String = when {
        Build.VERSION.SDK_INT < 37 -> "granted"
        hasPermission() -> {
            permissionBlocked = false
            if (turnedOffInSettings()) "blocked" else "granted"
        }
        permissionBlocked -> "blocked"
        else -> "denied"
    }

    private fun hasPermission(): Boolean =
        activity.checkSelfPermission(LOCAL_NETWORK) == PackageManager.PERMISSION_GRANTED

    /**
     * Whether the person turned the permission off in Settings. For an app
     * that targets an older SDK, Android keeps the permission granted then
     * and denies its app op instead, which blocks the connections all the
     * same. Only Settings turns it back on.
     */
    private fun turnedOffInSettings(): Boolean {
        val op = AppOpsManager.permissionToOp(LOCAL_NETWORK) ?: return false
        val mode = activity.getSystemService(AppOpsManager::class.java)
            ?.unsafeCheckOpNoThrow(op, Process.myUid(), activity.packageName)
        return mode == AppOpsManager.MODE_IGNORED || mode == AppOpsManager.MODE_ERRORED
    }

    private fun requestLocalNetwork(result: MethodChannel.Result) {
        val access = localNetworkAccess()
        // A prompt can't turn on what Settings turned off.
        if (access == "granted" || hasPermission()) {
            result.success(access)
            return
        }
        permissionReplies.add(result)
        // One prompt answers every caller that asks while it is up.
        if (permissionReplies.size == 1) {
            rationaleBeforeRequest = activity.shouldShowRequestPermissionRationale(LOCAL_NETWORK)
            pausedDuringRequest = false
            activity.requestPermissions(arrayOf(LOCAL_NETWORK), LOCAL_NETWORK_REQUEST)
        }
    }

    fun onPause() {
        if (permissionReplies.isNotEmpty()) pausedDuringRequest = true
    }

    fun onRequestPermissionsResult(requestCode: Int, grantResults: IntArray): Boolean {
        if (requestCode != LOCAL_NETWORK_REQUEST) return false
        // A refusal without a prompt means Android no longer asks, even when
        // the stored flag was lost. After a prompt, the rationale tells: it
        // shows once after one refusal and goes after a second, when Android
        // stops asking. No rationale before or after is a first prompt
        // dismissed with Back, which Android asks again. An empty result
        // means the request was interrupted. Only a request made here counts:
        // a recreated activity gets the answer to an older one.
        if (permissionReplies.isNotEmpty() && grantResults.isNotEmpty() &&
            grantResults.all { it == PackageManager.PERMISSION_DENIED }
        ) {
            if (!pausedDuringRequest) {
                permissionBlocked = true
            } else if (activity.shouldShowRequestPermissionRationale(LOCAL_NETWORK)) {
                permissionBlocked = false
            } else if (rationaleBeforeRequest) {
                permissionBlocked = true
            }
        }
        answerPermissionRequests()
        return true
    }

    private fun answerPermissionRequests() {
        val access = localNetworkAccess()
        val replies = permissionReplies.toList()
        permissionReplies.clear()
        for (reply in replies) reply.success(access)
    }

    private fun open(settings: String): Boolean = try {
        activity.startActivity(Intent(settings))
        true
    } catch (_: ActivityNotFoundException) {
        false
    }

    /**
     * Whether a local network is up: Wi-Fi, Ethernet, or this device's own
     * hotspot, which ConnectivityManager doesn't list. Mobile data and VPN
     * interfaces have no broadcast address.
     */
    private fun hasLocalNetwork(): Boolean = wifiNetworks().any { link ->
        link.linkAddresses.any { address ->
            (address.address as? Inet4Address)?.let { it.isSiteLocalAddress || it.isLinkLocalAddress } == true
        }
    } || try {
        NetworkInterface.getNetworkInterfaces()?.asSequence().orEmpty().any { network ->
            network.isUp && !network.isLoopback && !network.isPointToPoint &&
                network.interfaceAddresses.any { it.address is Inet4Address && it.broadcast != null }
        }
    } catch (_: SocketException) {
        true // Not known, so let the connection decide.
    }

    /** Wi-Fi networks, the active one first. Includes Wi-Fi behind a VPN. */
    @Suppress("DEPRECATION") // allNetworks also lists Wi-Fi without validated Internet.
    private fun wifiNetworks(): Sequence<LinkProperties> {
        val manager = connectivity ?: return emptySequence()
        val active = manager.activeNetwork
        return manager.allNetworks.sortedByDescending { it == active }
            .asSequence()
            .filter {
                val capabilities = manager.getNetworkCapabilities(it)
                capabilities?.hasTransport(NetworkCapabilities.TRANSPORT_WIFI) == true &&
                    capabilities.hasCapability(NetworkCapabilities.NET_CAPABILITY_NOT_VPN)
            }
            .mapNotNull { manager.getLinkProperties(it) }
    }

    /**
     * This device's IPv4 addresses for Dart's pickLocalAddresses: Wi-Fi first,
     * then every other interface that is up, which includes the device's own
     * hotspot. ConnectivityManager doesn't list the hotspot, but it does say
     * which interfaces carry mobile data or a VPN.
     */
    @Suppress("DEPRECATION")
    private fun localAddresses(): List<Map<String, Any>> {
        val listed = mutableListOf<Map<String, Any>>()
        val wifiInterfaces = mutableSetOf<String>()
        for (link in wifiNetworks()) {
            link.interfaceName?.let { wifiInterfaces += it }
            for (address in link.linkAddresses) {
                val ipv4 = address.address as? Inet4Address ?: continue
                listed += mapOf(
                    "address" to ipv4.hostAddress.orEmpty(),
                    "interface" to link.interfaceName.orEmpty(),
                    "wifi" to true,
                )
            }
        }
        val excluded = mutableSetOf<String>()
        connectivity?.let { manager ->
            for (network in manager.allNetworks) {
                val capabilities = manager.getNetworkCapabilities(network) ?: continue
                if (capabilities.hasTransport(NetworkCapabilities.TRANSPORT_CELLULAR) ||
                    capabilities.hasTransport(NetworkCapabilities.TRANSPORT_VPN) ||
                    !capabilities.hasCapability(NetworkCapabilities.NET_CAPABILITY_NOT_VPN)
                ) {
                    manager.getLinkProperties(network)?.interfaceName?.let { excluded += it }
                }
            }
        }
        try {
            for (network in NetworkInterface.getNetworkInterfaces()?.asSequence().orEmpty()) {
                if (!network.isUp || network.isLoopback || network.name in wifiInterfaces) continue
                for (address in network.interfaceAddresses) {
                    val ipv4 = address.address as? Inet4Address ?: continue
                    listed += mapOf(
                        "address" to ipv4.hostAddress.orEmpty(),
                        "interface" to network.name,
                        "wifi" to false,
                        "broadcast" to (address.broadcast != null),
                        "pointToPoint" to network.isPointToPoint,
                        "excluded" to (network.name in excluded),
                    )
                }
            }
        } catch (_: SocketException) {
            // Wi-Fi alone, as before the hotspot counted.
        }
        return listed
    }

    private fun advertise(hostId: String, port: Int, result: MethodChannel.Result) {
        val manager = nsd
        if (manager == null) {
            result.error("lan_discovery_unavailable", null, null)
            return
        }
        val name = "Trayzero-$hostId"
        if (publication?.matches(name, port) == true) {
            result.success(null)
            return
        }
        stop {
            val next = Publication(manager, name, port, result)
            publication = next
            next.start()
        }
    }

    private fun stop(onStopped: () -> Unit) {
        val active = publication
        if (active == null) onStopped() else active.stop(onStopped)
    }

    private inner class Publication(
        private val manager: NsdManager,
        private val name: String,
        private val port: Int,
        private var reply: MethodChannel.Result?,
    ) : NsdManager.RegistrationListener {
        private var registered = false
        private var stopped: (() -> Unit)? = null
        private val deadline = Runnable {
            fail("lan_discovery_timeout")
            if (stopped == null) stop {} else finishStop()
        }

        fun matches(name: String, port: Int): Boolean =
            registered && stopped == null && this.name == name && this.port == port

        fun start() {
            main.postDelayed(deadline, LOOKUP_TIMEOUT_MS)
            try {
                manager.registerService(NsdServiceInfo().apply {
                    serviceName = name
                    serviceType = SERVICE_TYPE
                    setPort(this@Publication.port)
                }, NsdManager.PROTOCOL_DNS_SD, this)
            } catch (_: SecurityException) {
                registrationFailed()
            } catch (_: IllegalArgumentException) {
                registrationFailed()
            }
        }

        fun stop(onStopped: () -> Unit) {
            val pending = stopped
            if (pending != null) {
                stopped = { pending(); onStopped() }
                return
            }
            stopped = onStopped
            fail("lan_discovery_cancelled")
            main.removeCallbacks(deadline)
            main.postDelayed(deadline, LOOKUP_TIMEOUT_MS)
            try {
                manager.unregisterService(this)
            } catch (_: IllegalArgumentException) {
                finishStop()
            } catch (_: SecurityException) {
                finishStop()
            }
        }

        private fun fail(code: String) {
            val pending = reply
            reply = null
            pending?.error(code, null, null)
        }

        private fun registrationFailed() {
            if (publication !== this) return
            fail("lan_discovery_failed")
            finishStop()
        }

        private fun finishStop() {
            main.removeCallbacks(deadline)
            if (publication === this) publication = null
            val callback = stopped
            stopped = null
            callback?.invoke()
        }

        override fun onServiceRegistered(service: NsdServiceInfo) {
            main.post {
                if (publication !== this || stopped != null) return@post
                if (!service.serviceName.equals(name, ignoreCase = true)) {
                    // A renamed service cannot be rediscovered by the pinned host ID.
                    fail("lan_discovery_name_conflict")
                    stop {}
                    return@post
                }
                registered = true
                main.removeCallbacks(deadline)
                val pending = reply
                reply = null
                pending?.success(null)
            }
        }

        override fun onRegistrationFailed(service: NsdServiceInfo, errorCode: Int) {
            main.post { registrationFailed() }
        }

        override fun onServiceUnregistered(service: NsdServiceInfo) {
            main.post { finishStop() }
        }

        override fun onUnregistrationFailed(service: NsdServiceInfo, errorCode: Int) {
            main.post { finishStop() }
        }
    }

    private fun resolve(hostId: String, result: MethodChannel.Result) {
        if (nsd == null) {
            result.success(null)
            return
        }

        val active = lookup
        if (active?.hostId == hostId) {
            active.results.add(result)
            return
        }
        active?.finish()
        val next = Lookup(hostId, result, nsd)
        lookup = next
        next.start()
    }

    fun dispose() {
        lookup?.finish()
        stop {}
        answerPermissionRequests()
        channel.setMethodCallHandler(null)
    }

    @Suppress("DEPRECATION") // resolveService supports older Android releases.
    private inner class Lookup(
        val hostId: String,
        result: MethodChannel.Result,
        private val manager: NsdManager,
    ) : NsdManager.DiscoveryListener {
        val results = mutableListOf(result)

        // NsdManager refuses a listener object that is already registered for
        // another request, so resolving needs its own object, not this one.
        private val resolver = object : NsdManager.ResolveListener {
            override fun onResolveFailed(service: NsdServiceInfo, errorCode: Int) {
                main.post { resolving = false }
            }

            override fun onServiceResolved(service: NsdServiceInfo) {
                main.post { resolved(service) }
            }
        }
        private val serviceName = "Trayzero-$hostId"
        private val deadline = Runnable { finish() }
        private var multicast: WifiManager.MulticastLock? = null
        private var discovering = false
        private var resolving = false

        fun start() {
            main.postDelayed(deadline, LOOKUP_TIMEOUT_MS)
            // Older Android versions need a lock to receive Wi-Fi mDNS packets.
            // Android 14+ manages multicast reception for foreground apps.
            if (Build.VERSION.SDK_INT < Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
                try {
                    multicast = wifi?.createMulticastLock("TrayzeroSync")?.apply {
                        setReferenceCounted(false)
                        acquire()
                    }
                } catch (_: SecurityException) {
                    // Continue: Ethernet and some Wi-Fi devices can resolve without a lock.
                }
            }
            try {
                manager.discoverServices(SERVICE_TYPE, NsdManager.PROTOCOL_DNS_SD, this)
                discovering = true
            } catch (_: SecurityException) {
                finish(error = "lan_discovery_permission")
            } catch (_: IllegalArgumentException) {
                finish()
            }
        }

        fun finish(endpoint: Map<String, Any>? = null, error: String? = null) {
            if (lookup !== this) return
            lookup = null
            main.removeCallbacks(deadline)
            if (discovering) {
                try {
                    manager.stopServiceDiscovery(this)
                } catch (_: IllegalArgumentException) {
                    // The system already stopped discovery.
                }
                discovering = false
            }
            if (resolving && Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
                try {
                    manager.stopServiceResolution(resolver)
                } catch (_: IllegalArgumentException) {
                    // Resolution already completed.
                }
            }
            resolving = false
            multicast?.release()
            multicast = null

            for (result in results) {
                if (error == null) {
                    result.success(endpoint)
                } else {
                    result.error(error, null, null)
                }
            }
        }

        override fun onDiscoveryStarted(serviceType: String) = Unit

        override fun onStartDiscoveryFailed(serviceType: String, errorCode: Int) {
            main.post {
                discovering = false
                finish()
            }
        }

        override fun onDiscoveryStopped(serviceType: String) {
            main.post {
                discovering = false
                finish()
            }
        }

        override fun onStopDiscoveryFailed(serviceType: String, errorCode: Int) = Unit

        override fun onServiceFound(service: NsdServiceInfo) {
            if (!service.serviceName.equals(serviceName, ignoreCase = true)) return
            main.post {
                if (lookup !== this || resolving) return@post
                try {
                    manager.resolveService(service, resolver)
                    resolving = true
                } catch (_: SecurityException) {
                    finish(error = "lan_discovery_permission")
                } catch (_: IllegalArgumentException) {
                    finish()
                }
            }
        }

        override fun onServiceLost(service: NsdServiceInfo) = Unit

        private fun resolved(service: NsdServiceInfo) {
            resolving = false
            val addresses = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
                service.hostAddresses
            } else {
                listOfNotNull(service.host)
            }
            // The first transport version listens on IPv4 private LANs.
            val host = addresses.filterIsInstance<Inet4Address>()
                .firstOrNull { it.isSiteLocalAddress || it.isLinkLocalAddress }
                ?.hostAddress
            if (host != null && service.port in 1..65535) {
                finish(mapOf("host" to host, "port" to service.port))
            }
        }
    }

    private companion object {
        const val LOCAL_NETWORK = "android.permission.ACCESS_LOCAL_NETWORK"
        const val LOCAL_NETWORK_REQUEST = 7156
        const val PREFS = "lan_discovery"
        const val BLOCKED_KEY = "local_network_blocked"
        const val SERVICE_TYPE = "_trayzero-sync._tcp"
        const val LOOKUP_TIMEOUT_MS = 4_000L
        val HOST_ID = Regex("[A-Za-z0-9_-]{1,50}")
    }
}
