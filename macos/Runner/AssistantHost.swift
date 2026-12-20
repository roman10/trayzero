import Cocoa
import FlutterMacOS
import Security

/// Native side of AI assistants on macOS (ADR 0023 §2): the on/off switch,
/// the App Group socket location, the background launch requested by the
/// trayzero-mcp helper, its menu bar item, and the single-instance guard.
///
/// The App Group container is touched only when assistants are on and the
/// build is signed by the Trayzero team. Ad-hoc builds (local `flutter run`)
/// report `available: false`: macOS would ask a hidden "access data from
/// other apps" question for them and the connection would hang.
///
/// Flutter talks to it over `app.trayzero/assistant`:
/// - `getState` → [stateMap]
/// - `setEnabled(bool)` → [stateMap]
/// - `setConnections({count: int, clients: [String]})`
/// - `showWindow()`
/// - `setStatusLabels({inUse, open, quit})`; `inUse` may contain
///   `{clients}`, replaced by the connected clients' names.
final class AssistantHost: NSObject {
  static let shared = AssistantHost()

  // Shared with trayzero-mcp (Helpers/trayzero-mcp/main.swift) and the
  // entitlements files.
  static let groupId = DesktopIdentity.group(for: Bundle.main.bundleIdentifier ?? "")
  static let teamId = DesktopIdentity.team
  static let socketName = "mcp.sock"
  static let markerName = "background-launch"
  static let offName = "assistants-off"
  /// The helper writes the marker right before launching the app.
  static let markerMaxAge: TimeInterval = 20

  static let enabledKey = "trayzero.assistants.enabled"
  /// macOS `sockaddr_un.sun_path` is 104 bytes including the NUL.
  static let maxSocketPathBytes = 103
  /// After a background launch, quit this long after the last client leaves.
  static let idleQuitDelay: TimeInterval = 10
  /// ...or this long after launch if no client ever connects.
  static let firstClientGrace: TimeInterval = 60

  private override init() {}

  private var prepared = false
  private(set) var isBackgroundLaunch = false
  /// Whether the window has been shown in a background launch.
  private var windowShown = false
  private var instanceLockFd: Int32 = -1

  private weak var window: NSWindow?
  private var channel: FlutterMethodChannel?
  private var statusItem: NSStatusItem?
  private var titleItem: NSMenuItem?
  private var openItem: NSMenuItem?
  private var quitItem: NSMenuItem?
  private var idleQuitTimer: Timer?
  private var connectionCount = 0
  private var clients: [String] = []
  private var labels = [
    "inUse": "Trayzero · in use by {clients}",
    "open": "Open Trayzero",
    "quit": "Quit Trayzero",
  ]

  /// True while the app runs for assistants only: no window, no Dock icon.
  var isInBackgroundMode: Bool { isBackgroundLaunch && !windowShown }

  // MARK: - Launch

  /// Runs once, before the Flutter engine starts: hands off to a running
  /// copy, takes the instance lock, and decides whether this is a background
  /// launch. May exit the process.
  func prepareLaunch() {
    guard !prepared else { return }
    prepared = true
    ensureSingleInstance()
    isBackgroundLaunch = readLaunchMarker()
    if isBackgroundLaunch {
      log("background launch for an AI assistant")
    }
  }

  /// Called from AppDelegate when launching finishes.
  func didFinishLaunching() {
    guard isBackgroundLaunch else { return }
    window?.orderOut(nil)
    updateStatusItem()
    scheduleIdleQuit(after: AssistantHost.firstClientGrace)
  }

  /// A second launch from Finder or the Dock while running in the background
  /// shows the window. Returns whether it did.
  func handleReopen() -> Bool {
    guard isInBackgroundMode else { return false }
    showWindow()
    return true
  }

  /// `open` and NSWorkspace already reuse a running copy; running the binary
  /// directly does not. Checked before the engine opens the database.
  ///
  /// The lock alone decides who stays: if two copies starting together asked
  /// NSRunningApplication instead, each could see the other and both exit.
  /// It lives as long as the process and holds its pid.
  private func ensureSingleInstance() {
    guard let bundleId = Bundle.main.bundleIdentifier,
      let lockURL = instanceLockURL(bundleId)
    else { return }
    let fd = open(lockURL.path, O_RDWR | O_CREAT | O_CLOEXEC, 0o600)
    guard fd >= 0 else {
      log("instance lock unavailable (\(String(cString: strerror(errno))))")
      return
    }
    var attempts = 0
    while flock(fd, LOCK_EX | LOCK_NB) != 0 {
      if let holder = lockHolder(fd, bundleId) { handOff(to: holder) }
      attempts += 1
      if attempts > 30 {
        log("another Trayzero holds the instance lock; exiting")
        exit(0)
      }
      // The holder is still starting, or quitting and about to let go.
      Thread.sleep(forTimeInterval: 0.1)
    }
    let pid = Array("\(getpid())\n".utf8)
    ftruncate(fd, 0)
    pwrite(fd, pid, pid.count, 0)
    instanceLockFd = fd
  }

  /// The running copy whose pid is in the lock file.
  private func lockHolder(_ fd: Int32, _ bundleId: String) -> NSRunningApplication? {
    var buffer = [UInt8](repeating: 0, count: 32)
    let n = pread(fd, &buffer, buffer.count, 0)
    guard n > 0,
      let pid = pid_t(
        String(decoding: buffer[0..<n], as: UTF8.self)
          .trimmingCharacters(in: .whitespacesAndNewlines)),
      let app = NSRunningApplication(processIdentifier: pid),
      app.bundleIdentifier == bundleId, !app.isTerminated
    else { return nil }
    return app
  }

  private func instanceLockURL(_ bundleId: String) -> URL? {
    guard
      let support = FileManager.default.urls(
        for: .applicationSupportDirectory, in: .userDomainMask
      ).first
    else { return nil }
    let dir = support.appendingPathComponent(bundleId, isDirectory: true)
    try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
    return dir.appendingPathComponent("instance.lock")
  }

  /// Brings the running copy forward (a reopen, so a background copy shows
  /// its window) and exits this one.
  private func handOff(to other: NSRunningApplication) -> Never {
    log("already running as pid \(other.processIdentifier); handing off")
    if let url = other.bundleURL {
      let config = NSWorkspace.OpenConfiguration()
      config.activates = true
      config.createsNewApplicationInstance = false
      let done = DispatchSemaphore(value: 0)
      NSWorkspace.shared.openApplication(at: url, configuration: config) { _, _ in
        done.signal()
      }
      _ = done.wait(timeout: .now() + 3)
    } else {
      other.activate(options: [.activateIgnoringOtherApps])
    }
    exit(0)
  }

  /// Consumes the helper's marker. With assistants on, a fresh marker makes
  /// this a background launch. With them off, a fresh marker means a hidden
  /// start nobody will see: tell the helper and exit.
  private func readLaunchMarker() -> Bool {
    guard isAvailable else { return false }
    if isEnabled {
      guard let container = groupContainer() else { return false }
      return consumeMarker(in: container)
    }
    // Off: never create the container; look only if the helper made it.
    let container = groupContainerPath()
    guard FileManager.default.fileExists(atPath: container.path),
      consumeMarker(in: container)
    else { return false }
    let off = container.appendingPathComponent(AssistantHost.offName)
    FileManager.default.createFile(
      atPath: off.path, contents: Data("\(Date().timeIntervalSince1970)\n".utf8))
    log("started by an AI assistant while assistants are off; exiting")
    exit(0)
  }

  private func consumeMarker(in container: URL) -> Bool {
    let marker = container.appendingPathComponent(AssistantHost.markerName)
    guard
      let modified = (try? FileManager.default.attributesOfItem(atPath: marker.path))?[
        .modificationDate] as? Date
    else { return false }
    try? FileManager.default.removeItem(at: marker)
    let age = Date().timeIntervalSince(modified)
    return age >= -2 && age < AssistantHost.markerMaxAge
  }

  // MARK: - State

  var isEnabled: Bool {
    UserDefaults.standard.bool(forKey: AssistantHost.enabledKey)
  }

  private lazy var unavailableReason: String? = computeUnavailableReason()
  var isAvailable: Bool { unavailableReason == nil }

  /// Why this build cannot offer assistants, as a stable code for Flutter.
  private func computeUnavailableReason() -> String? {
    if AssistantHost.signingTeam() != AssistantHost.teamId {
      return "notTeamSigned"
    }
    if helperURL == nil {
      return "helperMissing"
    }
    // Run from a quarantined download: the path changes on every launch, so
    // client setups would break. Moving the app to Applications fixes it.
    if Bundle.main.bundlePath.contains("/AppTranslocation/") {
      return "appTranslocated"
    }
    if socketPath(in: groupContainerPath()).utf8.count > AssistantHost.maxSocketPathBytes {
      return "socketPathTooLong"
    }
    return nil
  }

  /// The team identifier in this process's code signature; nil when ad-hoc.
  static func signingTeam() -> String? {
    var code: SecCode?
    guard SecCodeCopySelf([], &code) == errSecSuccess, let code = code else { return nil }
    var staticCode: SecStaticCode?
    guard SecCodeCopyStaticCode(code, [], &staticCode) == errSecSuccess,
      let staticCode = staticCode
    else { return nil }
    var info: CFDictionary?
    guard
      SecCodeCopySigningInformation(
        staticCode, SecCSFlags(rawValue: kSecCSSigningInformation), &info) == errSecSuccess,
      let dict = info as? [String: Any]
    else { return nil }
    return dict[kSecCodeInfoTeamIdentifier as String] as? String
  }

  private var helperURL: URL? {
    let production = Bundle.main.bundleIdentifier == DesktopIdentity.production
    let helper = production ? "trayzero-mcp" : "trayzero-mcp-qa"
    let url = Bundle.main.bundleURL.appendingPathComponent("Contents/Helpers/\(helper)")
    return FileManager.default.isExecutableFile(atPath: url.path) ? url : nil
  }

  /// Creates the container if needed; call only when on and available.
  private func groupContainer() -> URL? {
    FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: AssistantHost.groupId)
  }

  /// Where macOS puts the group container, computed without creating it.
  private func groupContainerPath() -> URL {
    let home = getpwuid(getuid()).flatMap { String(validatingUTF8: $0.pointee.pw_dir) }
      ?? NSHomeDirectory()
    return URL(fileURLWithPath: home, isDirectory: true)
      .appendingPathComponent("Library/Group Containers", isDirectory: true)
      .appendingPathComponent(AssistantHost.groupId, isDirectory: true)
  }

  private func socketPath(in container: URL) -> String {
    container.appendingPathComponent(AssistantHost.socketName).path
  }

  func stateMap() -> [String: Any] {
    let on = isEnabled
    let socket: String? = (on && isAvailable) ? groupContainer().map(socketPath(in:)) : nil
    return [
      "enabled": on,
      "backgroundLaunch": isBackgroundLaunch,
      "socketPath": socket as Any,
      "helperPath": helperURL?.path as Any,
      "available": isAvailable,
      "unavailableReason": unavailableReason as Any,
    ]
  }

  // MARK: - Channel

  func attach(messenger: FlutterBinaryMessenger, window: NSWindow) {
    self.window = window
    let channel = FlutterMethodChannel(name: "app.trayzero/assistant", binaryMessenger: messenger)
    channel.setMethodCallHandler { [weak self] call, result in
      self?.handle(call, result: result)
    }
    self.channel = channel
  }

  private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "getState":
      result(stateMap())
    case "setEnabled":
      guard let on = call.arguments as? Bool else {
        result(FlutterError(code: "bad_args", message: "setEnabled expects a bool", details: nil))
        return
      }
      UserDefaults.standard.set(on, forKey: AssistantHost.enabledKey)
      result(stateMap())
    case "setConnections":
      guard let args = call.arguments as? [String: Any], let count = args["count"] as? Int else {
        result(FlutterError(code: "bad_args", message: "setConnections expects {count, clients}", details: nil))
        return
      }
      setConnections(count: count, clients: args["clients"] as? [String] ?? [])
      result(nil)
    case "showWindow":
      showWindow()
      result(nil)
    case "setStatusLabels":
      if let args = call.arguments as? [String: Any] {
        for key in ["inUse", "open", "quit"] {
          if let value = args[key] as? String, !value.isEmpty { labels[key] = value }
        }
      }
      updateStatusItem()
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  // MARK: - Connections, window and menu bar item

  private func setConnections(count: Int, clients: [String]) {
    let hadClients = connectionCount > 0
    connectionCount = count
    self.clients = count > 0 ? clients : []
    updateStatusItem()
    guard isInBackgroundMode else { return }
    if count > 0 {
      idleQuitTimer?.invalidate()
      idleQuitTimer = nil
    } else if hadClients {
      // Not for a 0 reported before the first client: that one still has
      // firstClientGrace to connect.
      scheduleIdleQuit(after: AssistantHost.idleQuitDelay)
    }
  }

  private func scheduleIdleQuit(after delay: TimeInterval) {
    idleQuitTimer?.invalidate()
    idleQuitTimer = Timer.scheduledTimer(withTimeInterval: delay, repeats: false) { [weak self] _ in
      guard let self = self, self.isInBackgroundMode else { return }
      // Text in the menu bar's capture box (ADR 0024) lives only in memory.
      if (self.window as? MainFlutterWindow)?.quickCapture?.hasDraft == true {
        self.scheduleIdleQuit(after: AssistantHost.idleQuitDelay)
        return
      }
      self.log("no AI assistant connected; quitting")
      NSApp.terminate(nil)
    }
  }

  func showWindow() {
    windowShown = true
    idleQuitTimer?.invalidate()
    idleQuitTimer = nil
    NSApp.setActivationPolicy(.regular)
    NSApp.unhide(nil)
    if let window = window {
      window.alphaValue = 1
      window.makeKeyAndOrderFront(nil)
    }
    NSApp.activate(ignoringOtherApps: true)
    updateStatusItem()
    // Deferred from launch so Sparkle shows nothing while windowless.
    AppUpdater.shared.start()
  }

  /// The menu bar item exists only while running in the background: the
  /// only way to see, open or quit a windowless Trayzero.
  private func updateStatusItem() {
    guard isInBackgroundMode else {
      if let item = statusItem {
        NSStatusBar.system.removeStatusItem(item)
        statusItem = nil
      }
      return
    }
    if statusItem == nil {
      let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
      item.button?.image = NSImage(systemSymbolName: "tray", accessibilityDescription: "Trayzero")
      let menu = NSMenu()
      menu.autoenablesItems = false
      let title = NSMenuItem(title: "", action: nil, keyEquivalent: "")
      title.isEnabled = false
      let open = NSMenuItem(title: "", action: #selector(openFromMenu(_:)), keyEquivalent: "")
      open.target = self
      let quit = NSMenuItem(title: "", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "")
      menu.addItem(title)
      menu.addItem(NSMenuItem.separator())
      menu.addItem(open)
      menu.addItem(quit)
      item.menu = menu
      statusItem = item
      titleItem = title
      openItem = open
      quitItem = quit
    }
    let inUse =
      clients.isEmpty
      ? "Trayzero"
      : (labels["inUse"] ?? "").replacingOccurrences(
        of: "{clients}", with: clients.joined(separator: ", "))
    titleItem?.title = inUse
    statusItem?.button?.toolTip = inUse
    openItem?.title = labels["open"] ?? "Open Trayzero"
    quitItem?.title = labels["quit"] ?? "Quit Trayzero"
  }

  @objc private func openFromMenu(_ sender: Any?) {
    showWindow()
  }

  private func log(_ message: String) {
    NSLog("[assistant] %@", message)
  }
}
