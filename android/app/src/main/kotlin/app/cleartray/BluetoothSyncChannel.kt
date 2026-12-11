package app.cleartray

import android.Manifest
import android.annotation.SuppressLint
import android.bluetooth.BluetoothDevice
import android.bluetooth.BluetoothGatt
import android.bluetooth.BluetoothGattCallback
import android.bluetooth.BluetoothGattCharacteristic
import android.bluetooth.BluetoothManager
import android.bluetooth.BluetoothProfile
import android.bluetooth.BluetoothSocket
import android.bluetooth.le.ScanCallback
import android.bluetooth.le.ScanFilter
import android.bluetooth.le.ScanResult
import android.bluetooth.le.ScanSettings
import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.ParcelUuid
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.Closeable
import java.io.IOException
import java.net.InetAddress
import java.net.ServerSocket
import java.net.Socket
import java.net.SocketTimeoutException
import java.util.UUID
import java.util.concurrent.CompletableFuture
import java.util.concurrent.Executors
import java.util.concurrent.Future
import java.util.concurrent.Semaphore
import java.util.concurrent.TimeUnit

/** BLE locates a byte stream. Only pinned TLS is sent through the loopback relay. */
@SuppressLint("MissingPermission")
internal class BluetoothSyncChannel(
    private val activity: MainActivity,
    messenger: BinaryMessenger,
) {
    private val channel = MethodChannel(messenger, "app.trayzero/bluetooth_sync")
    private val main = Handler(Looper.getMainLooper())
    private val discovery = Executors.newSingleThreadExecutor()
    private val manager = activity.getSystemService(Context.BLUETOOTH_SERVICE) as? BluetoothManager
    private var permissionRequest: MethodChannel.Result? = null
    private var tunnel: BluetoothSyncTunnel? = null
    private var service: UUID? = null
    private val opening = mutableListOf<MethodChannel.Result>()
    private var search: Future<*>? = null
    private var generation = 0

    init {
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "permission" -> result.success(state())
                "allow" -> allow(result)
                "connect" -> {
                    val id = runCatching { UUID.fromString(call.argument<String>("service")) }.getOrNull()
                    if (id == null) result.error("unavailable", "Invalid Bluetooth service", null)
                    else connect(id, result)
                }
                "disconnect" -> {
                    reset()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun state(): String {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S || manager?.adapter == null ||
            !activity.packageManager.hasSystemFeature(PackageManager.FEATURE_BLUETOOTH_LE)
        ) return "unsupported"
        if (permissions.any { activity.checkSelfPermission(it) != PackageManager.PERMISSION_GRANTED }) {
            return "permission"
        }
        return if (manager.adapter.isEnabled) "ready" else "off"
    }

    private fun allow(result: MethodChannel.Result) {
        val state = state()
        if (state != "permission") {
            result.success(state)
        } else if (permissionRequest != null) {
            result.success(state)
        } else {
            permissionRequest = result
            activity.requestPermissions(permissions, requestCode)
        }
    }

    fun onRequestPermissionsResult(code: Int): Boolean {
        if (code != requestCode) return false
        val result = permissionRequest
        permissionRequest = null
        result?.success(state())
        return true
    }

    private fun connect(id: UUID, result: MethodChannel.Result) {
        val state = state()
        if (state != "ready") {
            result.error(state, "Bluetooth unavailable", null)
            return
        }
        val active = tunnel
        if (service == id && active != null && active.isOpen) {
            result.success(active.port)
            return
        }
        if (service == id && search != null) {
            opening.add(result)
            return
        }
        reset()
        service = id
        opening.add(result)
        val attempt = generation
        search = discovery.submit {
            val opened = runCatching {
                val device = find(id)
                BluetoothSyncTunnel(device, readPsm(device, id))
            }.getOrNull()
            main.post {
                if (attempt != generation) {
                    opened?.close()
                } else {
                    search = null
                    tunnel = opened
                    val results = opening.toList()
                    opening.clear()
                    for (waiting in results) {
                        if (opened == null) {
                            waiting.error("unavailable", "Could not reach the Mac", null)
                        } else {
                            waiting.success(opened.port)
                        }
                    }
                }
            }
        }
    }

    private fun find(service: UUID): BluetoothDevice {
        val scanner = manager?.adapter?.bluetoothLeScanner ?: throw IOException("Bluetooth disabled")
        val found = CompletableFuture<BluetoothDevice>()
        val callback = object : ScanCallback() {
            override fun onScanResult(callbackType: Int, result: ScanResult) {
                found.complete(result.device)
            }

            override fun onScanFailed(errorCode: Int) {
                found.completeExceptionally(IOException("BLE scan failed"))
            }
        }
        val filter = ScanFilter.Builder().setServiceUuid(ParcelUuid(service)).build()
        val settings = ScanSettings.Builder().setScanMode(ScanSettings.SCAN_MODE_LOW_LATENCY).build()
        scanner.startScan(listOf(filter), settings, callback)
        try {
            return found.get(6, TimeUnit.SECONDS)
        } finally {
            runCatching { scanner.stopScan(callback) }
        }
    }

    private fun readPsm(device: BluetoothDevice, service: UUID): Int {
        val value = CompletableFuture<Int>()
        fun failed() { value.completeExceptionally(IOException("BLE service unavailable")) }
        val callback = object : BluetoothGattCallback() {
            override fun onConnectionStateChange(gatt: BluetoothGatt, status: Int, newState: Int) {
                when {
                    status != BluetoothGatt.GATT_SUCCESS -> failed()
                    newState == BluetoothProfile.STATE_CONNECTED -> {
                        if (!runCatching { gatt.discoverServices() }.getOrDefault(false)) failed()
                    }
                    newState == BluetoothProfile.STATE_DISCONNECTED -> failed()
                }
            }

            override fun onServicesDiscovered(gatt: BluetoothGatt, status: Int) {
                val characteristic = gatt.getService(service)?.getCharacteristic(channelCharacteristic)
                if (status != BluetoothGatt.GATT_SUCCESS ||
                    characteristic == null ||
                    !runCatching { gatt.readCharacteristic(characteristic) }.getOrDefault(false)
                ) failed()
            }

            override fun onCharacteristicRead(
                gatt: BluetoothGatt,
                characteristic: BluetoothGattCharacteristic,
                bytes: ByteArray,
                status: Int,
            ) = complete(bytes, status)

            @Suppress("DEPRECATION", "OVERRIDE_DEPRECATION")
            override fun onCharacteristicRead(
                gatt: BluetoothGatt,
                characteristic: BluetoothGattCharacteristic,
                status: Int,
            ) = complete(characteristic.value, status)

            private fun complete(bytes: ByteArray?, status: Int) {
                if (status != BluetoothGatt.GATT_SUCCESS || bytes?.size != 2) {
                    failed()
                    return
                }
                val psm = ((bytes[0].toInt() and 255) shl 8) or (bytes[1].toInt() and 255)
                if (psm == 0) failed() else value.complete(psm)
            }
        }
        val gatt = device.connectGatt(activity, false, callback, BluetoothDevice.TRANSPORT_LE)
            ?: throw IOException("GATT unavailable")
        try {
            return value.get(6, TimeUnit.SECONDS)
        } finally {
            runCatching { gatt.close() }
        }
    }

    private fun reset() {
        generation++
        search?.cancel(true)
        search = null
        for (waiting in opening) waiting.error("unavailable", "Bluetooth connection cancelled", null)
        opening.clear()
        tunnel?.close()
        tunnel = null
        service = null
    }

    fun dispose() {
        channel.setMethodCallHandler(null)
        reset()
        permissionRequest?.success("permission")
        permissionRequest = null
        discovery.shutdownNow()
    }

    companion object {
        private const val requestCode = 7421
        private val permissions = arrayOf(Manifest.permission.BLUETOOTH_SCAN, Manifest.permission.BLUETOOTH_CONNECT)
        private val channelCharacteristic = UUID.fromString("9CD75F08-54F0-4AEE-86A1-C074E66E4775")
    }
}

/** Each loopback connection maps to one BLE stream. No plaintext is decoded here. */
@SuppressLint("MissingPermission")
private class BluetoothSyncTunnel(
    private val device: BluetoothDevice,
    private val psm: Int,
) : Closeable {
    private val listener = ServerSocket(0, 4, InetAddress.getByAddress(byteArrayOf(127, 0, 0, 1)))
    private val workers = Executors.newFixedThreadPool(8)
    private val timer = Executors.newSingleThreadScheduledExecutor()
    private val capacity = Semaphore(4)
    private val sessions = mutableSetOf<Relay>()
    private val lock = Any()
    private val acceptor = Thread(::accept, "Trayzero Bluetooth listener")

    val port: Int get() = listener.localPort
    val isOpen: Boolean get() = !listener.isClosed

    init {
        listener.soTimeout = 30_000
        acceptor.start()
    }

    private fun accept() {
        try {
            while (isOpen) {
                val local = try {
                    listener.accept()
                } catch (idle: SocketTimeoutException) {
                    if (synchronized(lock) { sessions.isEmpty() }) break else continue
                }
                synchronized(lock) {
                    if (!isOpen || !capacity.tryAcquire()) {
                        local.close()
                    } else {
                        val relay = Relay(local)
                        sessions.add(relay)
                        workers.execute(relay::connect)
                    }
                }
            }
        } catch (_: IOException) {
            // Closing the listener also releases a pending accept.
        } finally {
            close()
        }
    }

    private inner class Relay(private val local: Socket) : Closeable {
        private var bluetooth: BluetoothSocket? = null

        fun connect() {
            try {
                // Peer identity comes from the existing certificate pin,
                // without adding a second, operating-system pairing prompt.
                val remote = device.createInsecureL2capChannel(psm)
                synchronized(lock) {
                    if (local.isClosed) {
                        remote.close()
                        return
                    }
                    bluetooth = remote
                }
                val deadline = timer.schedule({ close() }, 10, TimeUnit.SECONDS)
                try {
                    remote.connect()
                } finally {
                    deadline.cancel(false)
                }
                synchronized(lock) {
                    if (local.isClosed) return
                    workers.execute {
                        try {
                            remote.inputStream.copyTo(local.getOutputStream())
                        } catch (_: IOException) {
                            // Both directions end when either socket closes.
                        } finally {
                            close()
                        }
                    }
                }
                local.getInputStream().copyTo(remote.outputStream)
            } catch (_: IOException) {
                // Dart observes the closed socket and applies sync retry policy.
            } catch (_: SecurityException) {
                // Nearby devices permission can be revoked during a transfer.
            } finally {
                close()
            }
        }

        override fun close() = synchronized(lock) {
            if (sessions.remove(this)) {
                runCatching { local.close() }
                runCatching { bluetooth?.close() }
                capacity.release()
            }
        }
    }

    override fun close() = synchronized(lock) {
        if (isOpen) {
            runCatching { listener.close() }
            sessions.toList().forEach(Relay::close)
            workers.shutdownNow()
            timer.shutdownNow()
        }
    }
}
