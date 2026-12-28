import Cocoa
import FlutterMacOS

@main
class AppDelegate: FlutterAppDelegate, NSWindowDelegate {
  private static let helpURL = URL(string: "https://trayzero.app")!

  /// Native → Flutter menu commands, for MainMenu.xib's items: Flutter's own
  /// menu bar replaces them at its first frame. MainFlutterWindow owns the
  /// handler for this channel; sending from here does not replace it.
  private var desktopCommands: FlutterMethodChannel?
  /// Set while a closed window leaves full screen, to hide it once it has.
  private var hidesAfterFullScreen = false

  private enum Quit { case none, asked, accepted }
  private var quit = Quit.none

  /// Flutter asks the app whether it may quit, for an unsaved capture, and
  /// then quits again. It takes any quit in between as that second one, which
  /// would drop the capture, or abort the process while the database closes.
  /// So until the app has answered, another ⌘Q only shows the window.
  override func applicationShouldTerminate(_ sender: NSApplication)
    -> NSApplication.TerminateReply
  {
    if quit == .asked {
      (mainFlutterWindow as? MainFlutterWindow)?.raise()
      return .terminateCancel
    }
    // Before Flutter listens, this call quits at once, through this method.
    let reply = super.applicationShouldTerminate(sender)
    if reply == .terminateCancel { quit = .asked }
    return reply
  }

  /// From `TrayzeroBinding`, just before Flutter learns the same answer.
  func quitAnswered(_ quits: Bool) {
    quit = quits ? .accepted : .none
  }

  /// With the menu-bar icon on (ADR 0024) the app outlives its window, so
  /// the icon and the capture shortcut keep working.
  private var keepsRunningWithoutWindow: Bool {
    (mainFlutterWindow as? MainFlutterWindow)?.quickCapture?.showsInMenuBar ?? false
  }

  override func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
    // A background launch for an AI assistant (ADR 0023) has no window to
    // close, and AppKit counts its menu bar item as one: removing that item
    // when the real window opens would quit the app. The window's own close
    // button quits through windowShouldClose.
    return !keepsRunningWithoutWindow && !AssistantHost.shared.isBackgroundLaunch
  }

  /// The Dock icon brings back a window hidden by closing it, and opening the
  /// app again ends a background launch.
  override func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool)
    -> Bool
  {
    if AssistantHost.shared.handleReopen() { return false }
    if !flag { mainFlutterWindow?.makeKeyAndOrderFront(nil) }
    return true
  }

  /// Widget links (ADR 0036). macOS hands them to the app that holds the
  /// widget, so the scheme is not registered: the everyday app and a test
  /// build would compete for it.
  override func application(_ application: NSApplication, open urls: [URL]) {
    let links = urls.filter(WidgetHost.isWidgetLink)
    if !links.isEmpty {
      (mainFlutterWindow as? MainFlutterWindow)?.raise()
      links.forEach(WidgetHost.shared.open)
    }
    let others = urls.filter { !WidgetHost.isWidgetLink($0) }
    if !others.isEmpty { super.application(application, open: others) }
  }

  override func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
    return true
  }

  override func awakeFromNib() {
    super.awakeFromNib()
    AssistantHost.shared.prepareLaunch()
    if AssistantHost.shared.isBackgroundLaunch {
      // No Dock icon until the person opens the window.
      NSApp.setActivationPolicy(.accessory)
    }
    // FlutterAppDelegate handles some launch callbacks itself; observe launch
    // instead of overriding them.
    NotificationCenter.default.addObserver(
      self, selector: #selector(connectFlutterMenu(_:)),
      name: NSApplication.didFinishLaunchingNotification, object: nil)
    NotificationCenter.default.addObserver(
      self, selector: #selector(showHiddenWindow(_:)),
      name: NSApplication.didBecomeActiveNotification, object: nil)
  }

  /// Switching to the app (⌘Tab, a notification, a link) brings back a window
  /// hidden by closing it. The capture box never activates the app.
  @objc private func showHiddenWindow(_ notification: Notification) {
    (mainFlutterWindow as? MainFlutterWindow)?.showIfHidden()
  }

  @objc private func connectFlutterMenu(_ notification: Notification) {
    DockIcon.restore()
    AssistantHost.shared.didFinishLaunching()
    // Waits for the window in a background launch (ADR 0026).
    AppUpdater.shared.start()
    guard desktopCommands == nil, let window = mainFlutterWindow,
      let controller = window.contentViewController as? FlutterViewController
    else { return }
    desktopCommands = FlutterMethodChannel(
      name: "app.trayzero/desktop_commands",
      binaryMessenger: controller.engine.binaryMessenger)
    if window.delegate == nil {
      window.delegate = self
    }
  }

  // The window is the whole app, so its close button quits. Route it through
  // terminate, which asks Flutter first (unsaved capture drafts, pending
  // editor saves) instead of closing the window before Flutter can object.
  // With the menu-bar icon on, closing only hides the window: Flutter keeps
  // running, with its drafts, for the capture box.
  func windowShouldClose(_ sender: NSWindow) -> Bool {
    if !keepsRunningWithoutWindow {
      NSApp.terminate(nil)
    } else if sender.styleMask.contains(.fullScreen) {
      // Hidden in full screen it would leave an empty black Space behind.
      hidesAfterFullScreen = true
      sender.toggleFullScreen(nil)
    } else {
      sender.orderOut(nil)
    }
    return false
  }

  func windowDidExitFullScreen(_ notification: Notification) {
    guard hidesAfterFullScreen else { return }
    hidesAfterFullScreen = false
    (notification.object as? NSWindow)?.orderOut(nil)
  }

  func windowDidFailToEnterFullScreen(_ window: NSWindow) {
    (window as? MainFlutterWindow)?.titleBar?.sync()
  }

  func windowDidFailToExitFullScreen(_ window: NSWindow) {
    (window as? MainFlutterWindow)?.titleBar?.sync()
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
}
