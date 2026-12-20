import Cocoa
import FlutterMacOS

/// Merges the title bar with the app's own bar (ADR 0029): Flutter draws to
/// the top of the window, and the traffic lights sit in the sidebar's top.
///
/// The lights are centred in the app's 52pt bar by an empty toolbar in the
/// unified style, which AppKit lays out again itself after a resize, a theme
/// change or full screen. Moving the buttons by hand would need redoing after
/// each of those.
///
/// AppKit passes clicks through an empty, transparent toolbar to the content,
/// but still drags the window from anywhere in it, buttons and text fields
/// included. `TitleBarDragBlocker` turns that off. Dart knows which parts of
/// its bars are empty, and asks for the drag over `app.trayzero/title_bar`:
/// - `getState` → `{fullScreen: Bool, buttonsEnd: Double}`
/// - `startDrag`, and `click` for a click that did not become a drag
/// - to Dart: `stateChanged`, with the same map as `getState`
final class TitleBar: NSObject {
  private weak var window: NSWindow?
  private weak var flutter: FlutterViewController?
  private let channel: FlutterMethodChannel
  private var fullScreen = false
  /// The press a drag or double-click comes from. The channel answers later,
  /// when `NSApp.currentEvent` may be another event.
  private var lastMouseDown: NSEvent?

  init(window: NSWindow, flutter: FlutterViewController) {
    self.window = window
    self.flutter = flutter
    channel = FlutterMethodChannel(
      name: "app.trayzero/title_bar", binaryMessenger: flutter.engine.binaryMessenger)
    super.init()

    window.styleMask.insert(.fullSizeContentView)
    // Hidden, not empty: the Window menu, Mission Control and VoiceOver use it.
    window.titleVisibility = .hidden
    window.titlebarSeparatorStyle = .none
    let toolbar = NSToolbar(identifier: "TrayzeroTitleBar")
    toolbar.allowsUserCustomization = false
    window.toolbar = toolbar
    window.toolbarStyle = .unified
    let blocker = TitleBarDragBlocker()
    blocker.translatesAutoresizingMaskIntoConstraints = false
    flutter.view.addSubview(blocker)
    NSLayoutConstraint.activate([
      blocker.leftAnchor.constraint(equalTo: flutter.view.leftAnchor),
      blocker.rightAnchor.constraint(equalTo: flutter.view.rightAnchor),
      blocker.topAnchor.constraint(equalTo: flutter.view.topAnchor),
      blocker.heightAnchor.constraint(equalToConstant: 100),
    ])
    apply()

    channel.setMethodCallHandler { [weak self] call, result in
      switch call.method {
      case "getState":
        result(self?.state)
      case "startDrag":
        self?.startDrag()
        result(nil)
      case "click":
        self?.click()
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
    let center = NotificationCenter.default
    for (name, selector) in [
      (NSWindow.willEnterFullScreenNotification, #selector(enterFullScreen)),
      (NSWindow.willExitFullScreenNotification, #selector(exitFullScreen)),
      (NSWindow.didEnterFullScreenNotification, #selector(sync)),
      (NSWindow.didExitFullScreenNotification, #selector(sync)),
    ] {
      center.addObserver(self, selector: selector, name: name, object: window)
    }
  }

  func willSend(_ event: NSEvent) {
    if event.type == .leftMouseDown { lastMouseDown = event }
  }

  // MARK: - Full screen

  // Both run as the animation starts, so the page moves with it.
  @objc private func enterFullScreen() { setFullScreen(true) }
  @objc private func exitFullScreen() { setFullScreen(false) }

  /// Also after a failed transition, which sends no notification.
  @objc func sync() {
    setFullScreen(window?.styleMask.contains(.fullScreen) ?? false)
    // AppKit ignores a toolbar shown while the window is still leaving full
    // screen, which would leave the lights in the corner.
    apply()
  }

  private func setFullScreen(_ value: Bool) {
    guard value != fullScreen else { return }
    fullScreen = value
    apply()
    channel.invokeMethod("stateChanged", arguments: state)
  }

  private func apply() {
    // In full screen a toolbar would stay over the page, and the title bar
    // that slides down with the menu bar needs its own background.
    window?.toolbar?.isVisible = !fullScreen
    window?.titlebarAppearsTransparent = !fullScreen
  }

  private var state: [String: Any] {
    window?.layoutIfNeeded()
    let zoom = window?.standardWindowButton(.zoomButton)
    let end = zoom.map { $0.convert($0.bounds, to: nil).maxX } ?? 0
    return ["fullScreen": fullScreen, "buttonsEnd": Double(end)]
  }

  // MARK: - Dragging

  private func startDrag() {
    guard !fullScreen, let window, let event = lastMouseDown,
      NSEvent.pressedMouseButtons & 1 != 0
    else { return }
    window.performDrag(with: event)
    // The window server takes the rest of the press, and may keep its mouse
    // up: without one Flutter would take the next click for part of this one.
    // If it does arrive, Flutter reads the second as a hover.
    if let up = NSEvent.mouseEvent(
      with: .leftMouseUp, location: event.locationInWindow, modifierFlags: [],
      timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: window.windowNumber,
      context: nil, eventNumber: event.eventNumber, clickCount: 1, pressure: 0)
    {
      flutter?.mouseUp(with: up)
    }
  }

  /// What System Settings says a double-click on a title bar does, at the
  /// system's double-click speed.
  private func click() {
    guard !fullScreen, let window, lastMouseDown?.clickCount == 2 else { return }
    switch UserDefaults.standard.string(forKey: "AppleActionOnDoubleClick") {
    case "None": break
    case "Minimize": window.miniaturize(nil)
    default: window.zoom(nil)  // "Maximize", "Fill", or never set
    }
  }
}

/// Covers the content under the title bar (66pt at most so far), and lets every event through to it. AppKit does not
/// drag the window from a control under a transparent title bar that accepts
/// first responder; a plain view (such as Flutter's) does not count, whatever
/// its `mouseDownCanMoveWindow`.
private final class TitleBarDragBlocker: NSControl {
  override var acceptsFirstResponder: Bool { true }
  // But never takes the keyboard from Flutter.
  override func becomeFirstResponder() -> Bool { false }
  override var canBecomeKeyView: Bool { false }
  override func hitTest(_ point: NSPoint) -> NSView? { nil }
  override func isAccessibilityElement() -> Bool { false }
}
