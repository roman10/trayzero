import CoreBluetooth
import FlutterMacOS
import Foundation
import Network

/// Advertises how to open a Bluetooth byte stream to the existing HTTPS
/// listener. TLS and all peer authorization stay in the Dart server.
final class BluetoothSyncChannel: NSObject, CBPeripheralManagerDelegate {
  private let channel: FlutterMethodChannel
  private var manager: CBPeripheralManager?
  private var target: (service: CBUUID, port: UInt16)?
  private var publishedPSM: CBL2CAPPSM?
  private var publishing = false
  private var ready = false
  private var bridges: [ObjectIdentifier: BluetoothSyncBridge] = [:]
  private var waiters: [FlutterResult] = []
  private var timeout: DispatchWorkItem?
  private static let channelCharacteristic = CBUUID(string: "9CD75F08-54F0-4AEE-86A1-C074E66E4775")

  init(messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(name: "app.trayzero/bluetooth_sync", binaryMessenger: messenger)
    super.init()
    channel.setMethodCallHandler { [weak self] call, result in
      guard let self else { result(false); return }
      switch call.method {
      case "host":
        guard let args = call.arguments as? [String: Any],
          let service = args["service"] as? String, UUID(uuidString: service) != nil,
          let port = args["port"] as? Int, (1...65535).contains(port)
        else { result(false); return }
        self.host(service: CBUUID(string: service), port: UInt16(port), result: result)
      case "stopHost":
        self.stop()
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private func host(service: CBUUID, port: UInt16, result: @escaping FlutterResult) {
    if target?.service == service, target?.port == port {
      if ready { result(true); return }
    } else {
      stop()
      target = (service, port)
    }

    waiters.append(result)
    if timeout == nil {
      let timer = DispatchWorkItem { [weak self] in self?.stop() }
      timeout = timer
      DispatchQueue.main.asyncAfter(deadline: .now() + .seconds(8), execute: timer)
    }
    if let manager {
      publishIfPossible(manager)
    } else {
      manager = CBPeripheralManager(delegate: self, queue: nil)
    }
  }

  private func publishIfPossible(_ peripheral: CBPeripheralManager) {
    guard target != nil, !publishing, publishedPSM == nil else { return }
    switch peripheral.state {
    case .poweredOn:
      publishing = true
      // The stream carries pinned TLS. Requiring a system-level Bluetooth
      // bond would add a second pairing flow and grants no app access.
      peripheral.publishL2CAPChannel(withEncryption: false)
    case .poweredOff, .unauthorized, .unsupported:
      stop()
    default:
      break
    }
  }

  func peripheralManagerDidUpdateState(_ peripheral: CBPeripheralManager) {
    guard peripheral === manager else { return }
    if peripheral.state != .poweredOn, publishedPSM != nil { stop() }
    publishIfPossible(peripheral)
  }

  func peripheralManager(_ peripheral: CBPeripheralManager, didPublishL2CAPChannel psm: CBL2CAPPSM, error: Error?) {
    guard peripheral === manager else { return }
    publishing = false
    guard error == nil, psm != 0, let target else { stop(); return }
    publishedPSM = psm
    let value = Data([UInt8(psm >> 8), UInt8(truncatingIfNeeded: psm)])
    let characteristic = CBMutableCharacteristic(
      type: Self.channelCharacteristic, properties: .read, value: value, permissions: .readable)
    let service = CBMutableService(type: target.service, primary: true)
    service.characteristics = [characteristic]
    peripheral.add(service)
  }

  func peripheralManager(_ peripheral: CBPeripheralManager, didAdd service: CBService, error: Error?) {
    guard peripheral === manager, service.uuid == target?.service else { return }
    guard error == nil else { stop(); return }
    peripheral.startAdvertising([CBAdvertisementDataServiceUUIDsKey: [service.uuid]])
  }

  func peripheralManagerDidStartAdvertising(_ peripheral: CBPeripheralManager, error: Error?) {
    guard peripheral === manager else { return }
    guard error == nil, target != nil else { stop(); return }
    ready = true
    complete(true)
  }

  func peripheralManager(_ peripheral: CBPeripheralManager, didOpen channel: CBL2CAPChannel?, error: Error?) {
    guard let channel else { return }
    guard error == nil, peripheral === manager, let target, ready, bridges.count < 4 else {
      channel.inputStream?.close()
      channel.outputStream?.close()
      return
    }
    let id = ObjectIdentifier(channel)
    let connection = NWConnection(
      host: "127.0.0.1", port: NWEndpoint.Port(rawValue: target.port)!, using: .tcp)
    let bridge = BluetoothSyncBridge(channel: channel, connection: connection) { [weak self] in
      self?.bridges.removeValue(forKey: id)
    }
    bridges[id] = bridge
    bridge.start()
  }

  private func complete(_ success: Bool) {
    timeout?.cancel()
    timeout = nil
    let results = waiters
    waiters.removeAll()
    for result in results { result(success) }
  }

  private func stop() {
    target = nil
    ready = false
    publishing = false
    for bridge in Array(bridges.values) { bridge.close() }
    if let manager, manager.state == .poweredOn {
      manager.stopAdvertising()
      manager.removeAllServices()
      if let publishedPSM { manager.unpublishL2CAPChannel(publishedPSM) }
    }
    publishedPSM = nil
    manager?.delegate = nil
    manager = nil
    complete(false)
  }
}
