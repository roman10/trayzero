package app.cleartray

import android.app.Activity
import android.content.Context
import android.content.pm.PackageManager
import android.net.ConnectivityManager
import android.net.NetworkCapabilities
import android.net.nsd.NsdManager
import android.net.nsd.NsdServiceInfo
import android.net.wifi.WifiManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.net.Inet4Address

/** Publishes and resolves the Trayzero sync service through Android NSD. */
internal class LanDiscoveryChannel(private val activity: Activity, messenger: BinaryMessenger) {
    private val channel = MethodChannel(messenger, "app.cleartray/lan_discovery")
    private val nsd = activity.getSystemService(NsdManager::class.java)
    private val wifi = activity.applicationContext.getSystemService(WifiManager::class.java)
    private val connectivity = activity.getSystemService(ConnectivityManager::class.java)
    private val main = Handler(Looper.getMainLooper())
    private var lookup: Lookup? = null

    private var publication: Publication? = null
    private var permissionReply: MethodChannel.Result? = null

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
                "localAddress" -> result.success(localAddress())
                "requestLocalNetwork" -> requestLocalNetwork(result)
                else -> result.notImplemented()
            }
        }
    }

    private fun requestLocalNetwork(result: MethodChannel.Result) {
        // Android 17 enforces this for apps targeting SDK 37 or higher.
        if (Build.VERSION.SDK_INT < 37 || activity.applicationInfo.targetSdkVersion < 37 ||
            activity.checkSelfPermission(LOCAL_NETWORK) == PackageManager.PERMISSION_GRANTED
        ) {
            result.success(true)
        } else if (permissionReply != null) {
            result.success(false)
        } else {
            permissionReply = result
            activity.requestPermissions(arrayOf(LOCAL_NETWORK), LOCAL_NETWORK_REQUEST)
        }
    }

    fun onRequestPermissionsResult(requestCode: Int): Boolean {
        if (requestCode != LOCAL_NETWORK_REQUEST) return false
        val reply = permissionReply
        permissionReply = null
        reply?.success(activity.checkSelfPermission(LOCAL_NETWORK) == PackageManager.PERMISSION_GRANTED)
        return true
    }

    @Suppress("DEPRECATION") // Includes Wi-Fi behind a VPN or without validated Internet.
    private fun localAddress(): String? {
        val manager = connectivity ?: return null
        val active = manager.activeNetwork
        return manager.allNetworks.sortedByDescending { it == active }
            .asSequence()
            .filter {
                val capabilities = manager.getNetworkCapabilities(it)
                capabilities?.hasTransport(NetworkCapabilities.TRANSPORT_WIFI) == true &&
                    capabilities.hasCapability(NetworkCapabilities.NET_CAPABILITY_NOT_VPN)
            }
            .flatMap { manager.getLinkProperties(it)?.linkAddresses.orEmpty().asSequence() }
            .mapNotNull { it.address as? Inet4Address }
            .filter { it.isSiteLocalAddress || it.isLinkLocalAddress }
            .sortedBy { it.isLinkLocalAddress }
            .firstOrNull()?.hostAddress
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
        permissionReply?.success(false)
        permissionReply = null
        channel.setMethodCallHandler(null)
    }

    @Suppress("DEPRECATION") // resolveService supports older Android releases.
    private inner class Lookup(
        val hostId: String,
        result: MethodChannel.Result,
        private val manager: NsdManager,
    ) : NsdManager.DiscoveryListener, NsdManager.ResolveListener {
        val results = mutableListOf(result)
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
                    manager.stopServiceResolution(this)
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
                    manager.resolveService(service, this)
                    resolving = true
                } catch (_: SecurityException) {
                    finish(error = "lan_discovery_permission")
                } catch (_: IllegalArgumentException) {
                    finish()
                }
            }
        }

        override fun onServiceLost(service: NsdServiceInfo) = Unit

        override fun onResolveFailed(service: NsdServiceInfo, errorCode: Int) {
            main.post { resolving = false }
        }

        override fun onServiceResolved(service: NsdServiceInfo) {
            main.post {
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
    }

    private companion object {
        const val LOCAL_NETWORK = "android.permission.ACCESS_LOCAL_NETWORK"
        const val LOCAL_NETWORK_REQUEST = 7156
        const val SERVICE_TYPE = "_trayzero-sync._tcp"
        const val LOOKUP_TIMEOUT_MS = 4_000L
        val HOST_ID = Regex("[A-Za-z0-9_-]{1,50}")
    }
}
