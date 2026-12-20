import Flutter
import Foundation

/// Publishes and resolves the stable Bonjour name used by LAN sync.
final class LanDiscoveryChannel: NSObject, NetServiceDelegate {
  private let channel: FlutterMethodChannel
  private var service: NetService?
  private var timeout: DispatchWorkItem?
  private var advertised: NetService?
  private var publication: FlutterResult?
  private var publishTimeout: DispatchWorkItem?
  private var waiters: [FlutterResult] = []

  init(messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(name: "app.cleartray/lan_discovery", binaryMessenger: messenger)
    super.init()
    channel.setMethodCallHandler { [weak self] call, result in
      guard let self else { return result(FlutterMethodNotImplemented) }
      self.handle(call, result: result)
    }
  }

  private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "resolve", "advertise":
      guard let args = call.arguments as? [String: Any],
        let hostId = args["hostId"] as? String,
        hostId.range(of: "^[A-Za-z0-9_-]{1,50}$", options: .regularExpression) != nil
      else {
        return result(FlutterError(code: "invalid_argument", message: nil, details: nil))
      }
      if call.method == "resolve" {
        resolve("Trayzero-\(hostId)", result: result)
      } else {
        guard let port = args["port"] as? Int, (1...65535).contains(port) else {
          return result(FlutterError(code: "invalid_argument", message: nil, details: nil))
        }
        advertise(hostId: hostId, port: port, result: result)
      }
    case "stop":
      withdraw()
      result(nil)
    case "localAddresses":
      result(Self.localAddresses())
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func advertise(hostId: String, port: Int, result: @escaping FlutterResult) {
    let name = "Trayzero-\(hostId)"
    if let service = advertised, service.name == name, service.port == port, publication == nil {
      return result(nil)
    }

    withdraw()
    let service = NetService(
      domain: "local.", type: "_trayzero-sync._tcp.", name: name, port: Int32(port))
    advertised = service
    publication = result
    service.delegate = self

    let timeout = DispatchWorkItem { [weak self] in
      self?.withdraw(error: FlutterError(code: "lan_discovery_timeout", message: nil, details: nil))
    }
    self.publishTimeout = timeout
    DispatchQueue.main.asyncAfter(deadline: .now() + 5, execute: timeout)

    // Android searches for this exact stable host ID, so don't allow the OS
    // to automatically rename the advertisement if a name is already taken.
    service.publish(options: .noAutoRename)
  }

  private func completePublication(_ value: Any?) {
    publishTimeout?.cancel()
    publishTimeout = nil
    let result = publication
    publication = nil
    result?(value)
  }

  private func withdraw(error: FlutterError? = nil) {
    advertised?.delegate = nil
    advertised?.stop()
    advertised = nil
    if publication != nil {
      completePublication(
        error ?? FlutterError(code: "lan_discovery_cancelled", message: nil, details: nil))
    }
  }

  func netServiceDidPublish(_ sender: NetService) {
    guard advertised === sender else { return }
    completePublication(nil)
  }

  func netService(_ sender: NetService, didNotPublish errorDict: [String: NSNumber]) {
    guard advertised === sender else { return }
    withdraw(error: FlutterError(code: "lan_discovery_failed", message: nil, details: errorDict))
  }

  private func resolve(_ name: String, result: @escaping FlutterResult) {
    if service?.name == name {
      waiters.append(result)
      return
    }
    finish(nil)
    waiters.append(result)
    let resolving = NetService(domain: "local.", type: "_trayzero-sync._tcp.", name: name)
    service = resolving
    resolving.delegate = self
    // NetService may report success for IPv6 before it finds IPv4. Bound the
    // wait ourselves in case no usable address follows that first callback.
    let resolveTimeout: TimeInterval = 4
    let timeout = DispatchWorkItem { [weak self, weak resolving] in
      guard let self, let resolving, resolving === self.service else { return }
      self.finish(nil)
    }
    self.timeout = timeout
    DispatchQueue.main.asyncAfter(deadline: .now() + resolveTimeout, execute: timeout)
    resolving.resolve(withTimeout: resolveTimeout)
  }

  func netServiceDidResolveAddress(_ sender: NetService) {
    guard sender === service, (1...65535).contains(sender.port),
      let address = sender.addresses?.lazy.compactMap(Self.privateIPv4).first
    else { return }
    finish(["host": address, "port": sender.port])
  }

  func netService(_ sender: NetService, didNotResolve errorDict: [String: NSNumber]) {
    if sender === service { finish(nil) }
  }

  private func finish(_ value: [String: Any]?) {
    timeout?.cancel()
    timeout = nil
    service?.delegate = nil
    service?.stop()
    service = nil
    let results = waiters
    waiters.removeAll()
    for result in results { result(value) }
  }

  /// IPv4 addresses for Dart's pickLocalAddresses: Wi-Fi (en*) and Personal
  /// Hotspot (bridge*), which devices that join this one reach it through.
  /// Mobile data (pdp_ip*) and VPN (utun*, ipsec*) are never listed.
  private static func localAddresses() -> [[String: Any]] {
    var addresses: UnsafeMutablePointer<ifaddrs>?
    guard getifaddrs(&addresses) == 0, let addresses else { return [] }
    defer { freeifaddrs(addresses) }

    var listed: [[String: Any]] = []
    var current: UnsafeMutablePointer<ifaddrs>? = addresses
    while let interface = current?.pointee {
      current = interface.ifa_next
      let name = String(cString: interface.ifa_name)
      let wifi = name.hasPrefix("en")
      let flags = interface.ifa_flags
      let active = UInt32(IFF_UP | IFF_RUNNING)
      guard wifi || name.hasPrefix("bridge"), flags & active == active,
        let address = interface.ifa_addr, address.pointee.sa_family == AF_INET,
        let host = privateIPv4(address.withMemoryRebound(to: sockaddr_in.self, capacity: 1) {
          $0.pointee
        })
      else { continue }
      listed.append([
        "address": host,
        "interface": name,
        "wifi": wifi,
        "broadcast": flags & UInt32(IFF_BROADCAST) != 0,
        "pointToPoint": flags & UInt32(IFF_POINTOPOINT) != 0,
      ])
    }
    // en0 is Wi-Fi; keep a stable order within each kind.
    return listed.sorted {
      let first = $0["interface"] as? String ?? ""
      let second = $1["interface"] as? String ?? ""
      let firstWifi = $0["wifi"] as? Bool ?? false
      let secondWifi = $1["wifi"] as? Bool ?? false
      if firstWifi != secondWifi { return firstWifi }
      return first < second
    }
  }

  private static func privateIPv4(_ data: Data) -> String? {
    guard data.count >= MemoryLayout<sockaddr_in>.size else { return nil }
    return data.withUnsafeBytes { privateIPv4($0.loadUnaligned(as: sockaddr_in.self)) }
  }

  private static func privateIPv4(_ address: sockaddr_in) -> String? {
    guard address.sin_family == AF_INET else { return nil }
    let octets = withUnsafeBytes(of: address.sin_addr.s_addr) { Array($0) }
    let first = octets[0]
    let second = octets[1]
    guard first == 10 || (first == 172 && (16...31).contains(second)) ||
      (first == 192 && second == 168) || (first == 169 && second == 254)
    else { return nil }
    return octets.map { String($0) }.joined(separator: ".")
  }
}
