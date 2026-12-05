import Cocoa
import FlutterMacOS

@main
class AppDelegate: FlutterAppDelegate, NSWindowDelegate, NSMenuItemValidation {
  private static let helpURL = URL(string: "https://trayzero.app")!

  /// Native → Flutter menu commands. MainFlutterWindow owns the handler for
  /// this channel (setLabels); sending from here does not replace it.
  private var desktopCommands: FlutterMethodChannel?
  /// Flutter → native: which commands Flutter would currently accept.
  private var menuStateChannel: FlutterMethodChannel?
  private var menuState: [String: Bool] = [:]

  override func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
    return true
  }

  override func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
    return true
  }

  override func awakeFromNib() {
    super.awakeFromNib()
    // FlutterAppDelegate handles some launch callbacks itself; observe launch
    // instead of overriding them.
    NotificationCenter.default.addObserver(
      self, selector: #selector(connectFlutterMenu(_:)),
      name: NSApplication.didFinishLaunchingNotification, object: nil)
  }

  @objc private func connectFlutterMenu(_ notification: Notification) {
    guard desktopCommands == nil, let window = mainFlutterWindow,
      let controller = window.contentViewController as? FlutterViewController
    else { return }
    let messenger = controller.engine.binaryMessenger
    desktopCommands = FlutterMethodChannel(
      name: "app.trayzero/desktop_commands", binaryMessenger: messenger)
    let stateChannel = FlutterMethodChannel(
      name: "app.trayzero/desktop_menu_state", binaryMessenger: messenger)
    stateChannel.setMethodCallHandler { [weak self] call, result in
      guard call.method == "setState", let state = call.arguments as? [String: Bool] else {
        result(FlutterMethodNotImplemented)
        return
      }
      self?.menuState = state
      result(nil)
    }
    menuStateChannel = stateChannel
    if window.delegate == nil {
      window.delegate = self
    }
  }

  // The window is the whole app, so its close button quits. Route it through
  // terminate, which asks Flutter first (unsaved capture drafts, pending
  // editor saves) instead of closing the window before Flutter can object.
  func windowShouldClose(_ sender: NSWindow) -> Bool {
    NSApp.terminate(nil)
    return false
  }

  // MARK: - Menu commands

  @IBAction func captureFromMenu(_ sender: Any?) {
    desktopCommands?.invokeMethod("capture", arguments: nil)
  }

  @IBAction func searchFromMenu(_ sender: Any?) {
    desktopCommands?.invokeMethod("search", arguments: nil)
  }

  @IBAction func settingsFromMenu(_ sender: Any?) {
    desktopCommands?.invokeMethod("settings", arguments: nil)
  }

  /// ⌘W closes the topmost dialog or page; at a root section it closes the
  /// window, as Flutter declines.
  @IBAction func closeFromMenu(_ sender: Any?) {
    guard let channel = desktopCommands else {
      mainFlutterWindow?.performClose(sender)
      return
    }
    channel.invokeMethod("close", arguments: nil) { [weak self] result in
      if (result as? Bool) != true {
        self?.mainFlutterWindow?.performClose(sender)
      }
    }
  }

  @IBAction func backFromMenu(_ sender: Any?) {
    desktopCommands?.invokeMethod("back", arguments: nil)
  }

  /// Go menu sections use their tag (1-based, matching the side rail).
  @IBAction func sectionFromMenu(_ sender: Any?) {
    guard let item = sender as? NSMenuItem else { return }
    desktopCommands?.invokeMethod("section", arguments: item.tag)
  }

  @IBAction func helpFromMenu(_ sender: Any?) {
    NSWorkspace.shared.open(AppDelegate.helpURL)
  }

  @IBAction func feedbackFromMenu(_ sender: Any?) {
    desktopCommands?.invokeMethod("feedback", arguments: nil)
  }

  func validateMenuItem(_ menuItem: NSMenuItem) -> Bool {
    switch menuItem.action {
    case #selector(captureFromMenu(_:)), #selector(searchFromMenu(_:)),
      #selector(settingsFromMenu(_:)), #selector(sectionFromMenu(_:)):
      return menuState["commands"] ?? true
    case #selector(backFromMenu(_:)):
      return menuState["back"] ?? true
    default:
      return true
    }
  }
}
