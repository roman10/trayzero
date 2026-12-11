import CoreBluetooth
import Flutter
import Foundation
import Network

/// Connects to the Mac's advertised L2CAP channel. The Dart HTTP client uses
/// a loopback TCP port and authenticates the Mac with the existing TLS pin.
final class BluetoothSyncChannel: NSObject, CBCentralManagerDelegate, CBPeripheralDelegate {
  private let channel: FlutterMethodChannel
  private var central: CBCentralManager?
  private var permissionWaiters: [FlutterResult] = []
  private var service: CBUUID?
  private var peripheral: CBPeripheral?
  private var psm: CBL2CAPPSM?
  private var listener: NWListener?
  private var port: UInt16?
  private var opening: NWConnection?
  private var pending: [NWConnection] = []
  private var bridges: [ObjectIdentifier: BluetoothSyncBridge] = [:]
  private var waiters: [FlutterResult] = []
  private var setupTimeout: DispatchWorkItem?
  private var streamTimeout: DispatchWorkItem?
  private var idleTimeout: DispatchWorkItem?
  private static let characteristic = CBUUID(string: "9CD75F08-54F0-4AEE-86A1-C074E66E4775")

  init(messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(name: "app.trayzero/bluetooth_sync", binaryMessenger: messenger)
    super.init()
    channel.setMethodCallHandler { [weak self] call, result in
      guard let self else { return result(FlutterMethodNotImplemented) }
      switch call.method {
      case "permission":
        result(self.bluetoothState ?? "off")
      case "allow":
        self.allow(result)
      case "connect":
        guard let args = call.arguments as? [String: Any],
          let service = args["service"] as? String, UUID(uuidString: service) != nil
        else { return result(Self.error("unavailable")) }
        self.connect(CBUUID(string: service), result: result)
      case "disconnect":
        self.reset()
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  // Reading authorization does not create a central manager or show the
  // permission prompt. Only the explicit "Allow Bluetooth" action does that.
  private var bluetoothState: String? {
    if central?.state == .unsupported { return "unsupported" }
    switch CBManager.authorization {
    case .notDetermined, .denied, .restricted: return "permission"
    case .allowedAlways: break
    @unknown default: return "unsupported"
    }
    switch central?.state {
    case .poweredOn: return "ready"
    case .poweredOff: return "off"
    case .unauthorized: return "permission"
    default: return nil
    }
  }

  private func ensureCentral() {
    if central == nil {
      central = CBCentralManager(
        delegate: self, queue: .main, options: [CBCentralManagerOptionShowPowerAlertKey: false])
    }
  }

  private var permissionResult: String? {
    let state = bluetoothState
    return CBManager.authorization != .notDetermined || state == "unsupported" ? state : nil
  }

  private func allow(_ result: @escaping FlutterResult) {
    if let state = permissionResult { return result(state) }
    permissionWaiters.append(result)
    ensureCentral()
  }

  private func connect(_ id: CBUUID, result: @escaping FlutterResult) {
    if let state = bluetoothState, state != "ready" {
      return result(Self.error(state))
    }
    if service == id, let port {
      scheduleIdleTimeout()
      return result(Int(port))
    }
    if service == id {
      waiters.append(result)
      return
    }
    reset()
    service = id
    waiters.append(result)
    ensureCentral()
    let timeout = DispatchWorkItem { [weak self] in self?.reset() }
    setupTimeout = timeout
    DispatchQueue.main.asyncAfter(deadline: .now() + .seconds(12), execute: timeout)
  }

  func centralManagerDidUpdateState(_ manager: CBCentralManager) {
    guard manager === central else { return }
    if let state = permissionResult {
      let results = permissionWaiters
      permissionWaiters.removeAll()
      for result in results { result(state) }
    }
    guard let service else { return }
    if manager.state == .poweredOn {
      if peripheral == nil { manager.scanForPeripherals(withServices: [service]) }
    } else if peripheral != nil || bluetoothState != nil {
      reset(bluetoothState ?? "unavailable")
    }
  }

  func centralManager(_ manager: CBCentralManager, didDiscover device: CBPeripheral,
                      advertisementData: [String: Any], rssi RSSI: NSNumber) {
    guard manager === central, service != nil, peripheral == nil else { return }
    manager.stopScan()
    peripheral = device
    device.delegate = self
    manager.connect(device)
  }

  func centralManager(_ manager: CBCentralManager, didConnect device: CBPeripheral) {
    guard manager === central, device === peripheral, let service else { return }
    device.discoverServices([service])
  }

  func centralManager(_ manager: CBCentralManager, didFailToConnect device: CBPeripheral, error: Error?) {
    if manager === central, device === peripheral { reset() }
  }

  func centralManager(_ manager: CBCentralManager, didDisconnectPeripheral device: CBPeripheral, error: Error?) {
    if manager === central, device === peripheral { reset() }
  }

  func peripheral(_ device: CBPeripheral, didDiscoverServices error: Error?) {
    guard device === peripheral else { return }
    guard error == nil, let selected = device.services?.first(where: { $0.uuid == service }) else {
      return reset()
    }
    device.discoverCharacteristics([Self.characteristic], for: selected)
  }

  func peripheral(_ device: CBPeripheral, didDiscoverCharacteristicsFor selected: CBService, error: Error?) {
    guard device === peripheral, selected.uuid == service else { return }
    guard error == nil, let characteristic = selected.characteristics?.first(where: {
      $0.uuid == Self.characteristic
    }) else { return reset() }
    device.readValue(for: characteristic)
  }

  func peripheral(_ device: CBPeripheral, didUpdateValueFor characteristic: CBCharacteristic, error: Error?) {
    guard device === peripheral, characteristic.uuid == Self.characteristic, listener == nil else { return }
    guard error == nil, let bytes = characteristic.value, bytes.count == 2 else { return reset() }
    let psm = bytes.reduce(UInt16(0)) { ($0 << 8) | UInt16($1) }
    guard psm != 0 else { return reset() }
    self.psm = psm
    startListener()
  }

  private func startListener() {
    let parameters = NWParameters.tcp
    parameters.requiredLocalEndpoint = .hostPort(host: "127.0.0.1", port: .any)
    guard let server = try? NWListener(using: parameters) else { return reset() }
    listener = server
    server.stateUpdateHandler = { [weak self, weak server] state in
      guard let self, let server, self.listener === server else { return }
      switch state {
      case .ready:
        guard let port = server.port?.rawValue, port != 0 else { return self.reset() }
        self.port = port
        self.setupTimeout?.cancel()
        self.setupTimeout = nil
        self.scheduleIdleTimeout()
        self.completeWaiters(Int(port))
      case .failed, .cancelled:
        self.reset()
      default:
        break
      }
    }
    server.newConnectionHandler = { [weak self, weak server] connection in
      guard let self, let server, self.listener === server, self.connectionCount < 4 else {
        return connection.cancel()
      }
      self.pending.append(connection)
      self.openNext()
    }
    server.start(queue: .main)
  }

  private var connectionCount: Int {
    pending.count + bridges.count + (opening == nil ? 0 : 1)
  }

  // Core Bluetooth identifies an open by its peripheral, so serialize opens
  // while allowing established streams to transfer concurrently.
  private func openNext() {
    guard opening == nil, !pending.isEmpty, let peripheral, let psm else { return }
    opening = pending.removeFirst()
    idleTimeout?.cancel()
    idleTimeout = nil
    let timeout = DispatchWorkItem { [weak self] in self?.reset() }
    streamTimeout = timeout
    DispatchQueue.main.asyncAfter(deadline: .now() + .seconds(10), execute: timeout)
    peripheral.openL2CAPChannel(psm)
  }

  func peripheral(_ device: CBPeripheral, didOpen stream: CBL2CAPChannel?, error: Error?) {
    guard device === peripheral, let connection = opening, let stream, error == nil else {
      (stream?.inputStream as InputStream?)?.close()
      (stream?.outputStream as OutputStream?)?.close()
      if device === peripheral { reset() }
      return
    }
    streamTimeout?.cancel()
    streamTimeout = nil
    opening = nil
    let id = ObjectIdentifier(stream)
    let bridge = BluetoothSyncBridge(channel: stream, connection: connection) { [weak self] in
      self?.bridges.removeValue(forKey: id)
      self?.scheduleIdleTimeout()
    }
    bridges[id] = bridge
    bridge.start()
    openNext()
  }

  private func scheduleIdleTimeout() {
    guard port != nil, connectionCount == 0 else { return }
    idleTimeout?.cancel()
    let timeout = DispatchWorkItem { [weak self] in self?.reset() }
    idleTimeout = timeout
    DispatchQueue.main.asyncAfter(deadline: .now() + .seconds(30), execute: timeout)
  }

  private func completeWaiters(_ value: Any) {
    let results = waiters
    waiters.removeAll()
    for result in results { result(value) }
  }

  private func reset(_ reason: String = "unavailable") {
    service = nil
    port = nil
    psm = nil
    for timeout in [setupTimeout, streamTimeout, idleTimeout] { timeout?.cancel() }
    setupTimeout = nil
    streamTimeout = nil
    idleTimeout = nil
    listener?.cancel()
    listener = nil
    opening?.cancel()
    opening = nil
    for connection in pending { connection.cancel() }
    pending.removeAll()
    for bridge in Array(bridges.values) { bridge.close() }
    peripheral?.delegate = nil
    if let central, central.state == .poweredOn {
      central.stopScan()
      if let peripheral { central.cancelPeripheralConnection(peripheral) }
    }
    peripheral = nil
    central?.delegate = nil
    central = nil
    completeWaiters(Self.error(reason))
    let permissions = permissionWaiters
    permissionWaiters.removeAll()
    for result in permissions { result(bluetoothState ?? "off") }
  }

  private static func error(_ code: String) -> FlutterError {
    FlutterError(code: code, message: "Bluetooth sync is unavailable", details: nil)
  }
}
