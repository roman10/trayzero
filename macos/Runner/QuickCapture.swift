import Carbon.HIToolbox
import Cocoa
import FlutterMacOS

/// Capture from anywhere (ADR 0024): a menu-bar icon and a global shortcut
/// open a small native capture box. Its text goes to Dart over
/// `app.trayzero/menu_bar_capture`, which saves it with the same capture use
/// case as the in-app capture field. Dart owns the settings and every string;
/// nothing appears until Dart sends `configure`.
///
/// The shortcut uses Carbon's `RegisterEventHotKey`, which works in the App
/// Sandbox without Accessibility permission.
final class QuickCaptureController: NSObject {
  private let channel: FlutterMethodChannel
  private var strings: [String: String] = [:]
  /// The app's text size (ADR 0035); 1 is the design's own.
  private var textScale: CGFloat = 1
  private var statusItem: NSStatusItem?
  private var panel: QuickCapturePanel?

  private var hotKey: EventHotKeyRef?
  private var hotKeyHandler: EventHandlerRef?
  /// The shortcut Dart asked for, kept so recording can restore it.
  private var wantedHotKey: (keyCode: UInt32, modifiers: UInt32)?

  private var recorder: Any?
  private var pendingRecording: FlutterResult?

  /// Shows the icon; closing the main window then hides it instead of
  /// quitting, so the icon and the shortcut keep working.
  private(set) var showsInMenuBar = false

  /// Whether the capture box is open or holds unsaved text.
  var hasDraft: Bool { panel.map { $0.isVisible || $0.hasText } ?? false }

  init(messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(
      name: "app.trayzero/menu_bar_capture", binaryMessenger: messenger)
    super.init()
    channel.setMethodCallHandler { [weak self] call, result in
      self?.handle(call, result: result)
    }
  }

  private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "configure":
      guard let args = call.arguments as? [String: Any] else {
        result(FlutterMethodNotImplemented)
        return
      }
      strings = args["strings"] as? [String: String] ?? strings
      textScale = CGFloat(args["textSize"] as? Int ?? 100) / 100
      showsInMenuBar = args["showInMenuBar"] as? Bool ?? false
      updateStatusItem()
      panel?.apply(strings, textScale: textScale)
      if let hotKey = args["hotkey"] as? [String: Int],
        let keyCode = hotKey["keyCode"], let modifiers = hotKey["modifiers"]
      {
        wantedHotKey = (UInt32(keyCode), UInt32(modifiers))
      } else {
        wantedHotKey = nil
      }
      let registered = recorder == nil ? applyHotKey() : wantedHotKey != nil
      result(["hotkeyRegistered": registered])
    case "recordShortcut":
      startRecording(result)
    case "cancelRecording":
      finishRecording(nil)
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  // MARK: - Menu-bar icon

  private func updateStatusItem() {
    if showsInMenuBar && statusItem == nil {
      let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
      item.button?.target = self
      item.button?.action = #selector(statusItemClicked(_:))
      statusItem = item
    } else if !showsInMenuBar, let item = statusItem {
      NSStatusBar.system.removeStatusItem(item)
      statusItem = nil
    }
    guard let button = statusItem?.button else { return }
    let label = strings["iconLabel"]
    let image = NSImage(systemSymbolName: "tray.and.arrow.down", accessibilityDescription: label)
    image?.isTemplate = true
    button.image = image
    button.toolTip = label
  }

  @objc private func statusItemClicked(_ sender: NSStatusBarButton) {
    if panel?.isVisible == true {
      panel?.orderOut(nil)
    } else {
      showPanel(below: sender)
    }
  }

  // MARK: - Capture box

  private func showPanel(below button: NSStatusBarButton?) {
    let panel = self.panel ?? makePanel()
    panel.apply(strings, textScale: textScale)
    let size = panel.frame.size
    if let button, let buttonWindow = button.window {
      let anchor = buttonWindow.convertToScreen(button.convert(button.bounds, to: nil))
      let visible = (buttonWindow.screen ?? NSScreen.main)?.visibleFrame ?? anchor
      let x = min(max(anchor.midX - size.width / 2, visible.minX + 8), visible.maxX - size.width - 8)
      panel.setFrameOrigin(NSPoint(x: x, y: anchor.minY - size.height - 6))
    } else {
      // Spotlight's place: centred, in the upper part of the screen in use.
      let mouse = NSEvent.mouseLocation
      let screen = NSScreen.screens.first { $0.frame.contains(mouse) } ?? NSScreen.main
      if let visible = screen?.visibleFrame {
        panel.setFrameOrigin(
          NSPoint(
            x: visible.midX - size.width / 2,
            y: visible.maxY - visible.height * 0.22 - size.height))
      }
    }
    // A non-activating panel takes the keyboard without bringing the app,
    // and so its main window, forward.
    panel.makeKeyAndOrderFront(nil)
    panel.focusTitle()
  }

  private func makePanel() -> QuickCapturePanel {
    let panel = QuickCapturePanel()
    panel.onSave = { [weak self] title, notes in self?.save(title: title, notes: notes) }
    panel.onOpenApp = { [weak self] in self?.openApp() }
    panel.onQuit = { [weak self] in self?.quit() }
    self.panel = panel
    return panel
  }

  private func save(title: String, notes: String) {
    guard let panel else { return }
    panel.saving = true
    channel.invokeMethod("capture", arguments: ["title": title, "notes": notes]) {
      [weak self] result in
      guard let self, let panel = self.panel else { return }
      panel.saving = false
      if let error = result as? FlutterError {
        // Lines already saved are dropped, so a retry never duplicates them.
        if let unsaved = error.details as? String { panel.setTitle(unsaved) }
        panel.showStatus(self.strings["failed"] ?? "", success: false)
      } else if (result as AnyObject) === FlutterMethodNotImplemented {
        panel.showStatus(self.strings["failed"] ?? "", success: false)
      } else if result as? Bool == true {
        panel.clear()
        panel.showStatus(self.strings["added"] ?? "", success: true)
        panel.closeSoon()
      }
    }
  }

  private func openApp() {
    panel?.orderOut(nil)
    if AssistantHost.shared.isInBackgroundMode {
      AssistantHost.shared.showWindow()
      return
    }
    NSApp.activate(ignoringOtherApps: true)
    let main = (NSApp.delegate as? FlutterAppDelegate)?.mainFlutterWindow
    main?.makeKeyAndOrderFront(nil)
  }

  private func quit() {
    panel?.orderOut(nil)
    NSApp.terminate(nil)
    // Flutter may keep the app open to ask about an unsaved draft; show the
    // window it asks in.
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
      self?.openApp()
    }
  }

  // MARK: - Global shortcut

  private func hotKeyPressed() {
    guard recorder == nil else { return }
    if let panel, panel.isVisible, panel.isKeyWindow {
      panel.orderOut(nil)
    } else {
      showPanel(below: nil)
    }
  }

  @discardableResult
  private func applyHotKey() -> Bool {
    unregisterHotKey()
    guard let wanted = wantedHotKey else { return false }
    installHotKeyHandler()
    var ref: EventHotKeyRef?
    let id = EventHotKeyID(signature: OSType(0x5452_5A43), id: 1)  // "TRZC"
    let status = RegisterEventHotKey(
      wanted.keyCode, wanted.modifiers, id, GetApplicationEventTarget(), 0, &ref)
    NSLog(
      "Trayzero capture shortcut: keyCode %u modifiers %u, status %d",
      wanted.keyCode, wanted.modifiers, status)
    guard status == noErr, let ref else { return false }
    hotKey = ref
    return true
  }

  private func unregisterHotKey() {
    if let hotKey { UnregisterEventHotKey(hotKey) }
    hotKey = nil
  }

  private func installHotKeyHandler() {
    guard hotKeyHandler == nil else { return }
    var spec = EventTypeSpec(
      eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
    InstallEventHandler(
      GetApplicationEventTarget(),
      { _, _, userData in
        guard let userData else { return OSStatus(eventNotHandledErr) }
        let controller = Unmanaged<QuickCaptureController>.fromOpaque(userData)
          .takeUnretainedValue()
        DispatchQueue.main.async { controller.hotKeyPressed() }
        return noErr
      }, 1, &spec, Unmanaged.passUnretained(self).toOpaque(), &hotKeyHandler)
  }

  // MARK: - Recording a new shortcut

  /// Answers with the next key press that has ⌘, ⌥ or ⌃, or nil for Esc or
  /// `cancelRecording`. The current shortcut is off meanwhile, so pressing it
  /// records it rather than opening the capture box.
  private func startRecording(_ result: @escaping FlutterResult) {
    finishRecording(nil)
    unregisterHotKey()
    pendingRecording = result
    recorder = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
      guard let self else { return event }
      let flags = event.modifierFlags.intersection([.command, .option, .control, .shift])
      if Int(event.keyCode) == kVK_Escape && flags.isEmpty {
        self.finishRecording(nil)
      } else if flags.isDisjoint(with: [.command, .option, .control]) {
        NSSound.beep()
      } else {
        self.finishRecording([
          "keyCode": Int(event.keyCode),
          "modifiers": Int(QuickCaptureController.carbonModifiers(flags)),
          "key": QuickCaptureController.keyName(event),
        ])
      }
      return nil
    }
  }

  private func finishRecording(_ value: [String: Any]?) {
    if let recorder { NSEvent.removeMonitor(recorder) }
    recorder = nil
    if let pending = pendingRecording {
      pendingRecording = nil
      // Dart configures the new shortcut after saving it; until then, and
      // after a cancel, the previous one is back.
      applyHotKey()
      pending(value)
    }
  }

  private static func carbonModifiers(_ flags: NSEvent.ModifierFlags) -> UInt32 {
    var carbon = 0
    if flags.contains(.command) { carbon |= cmdKey }
    if flags.contains(.option) { carbon |= optionKey }
    if flags.contains(.control) { carbon |= controlKey }
    if flags.contains(.shift) { carbon |= shiftKey }
    return UInt32(carbon)
  }

  /// The key as macOS menus show it. Space is empty: Dart shows its
  /// localized name.
  private static func keyName(_ event: NSEvent) -> String {
    let named: [Int: String] = [
      kVK_Space: "", kVK_Return: "↩", kVK_Tab: "⇥", kVK_Delete: "⌫",
      kVK_ForwardDelete: "⌦", kVK_LeftArrow: "←", kVK_RightArrow: "→",
      kVK_UpArrow: "↑", kVK_DownArrow: "↓", kVK_Home: "↖", kVK_End: "↘",
      kVK_PageUp: "⇞", kVK_PageDown: "⇟",
      kVK_F1: "F1", kVK_F2: "F2", kVK_F3: "F3", kVK_F4: "F4", kVK_F5: "F5",
      kVK_F6: "F6", kVK_F7: "F7", kVK_F8: "F8", kVK_F9: "F9", kVK_F10: "F10",
      kVK_F11: "F11", kVK_F12: "F12",
    ]
    if let name = named[Int(event.keyCode)] { return name }
    return (event.charactersIgnoringModifiers ?? "").uppercased()
  }
}

/// The capture box: a title line, an optional notes line, and a footer with
/// "Open Trayzero" and "Quit Trayzero". Enter saves, Esc closes, and it
/// closes when it loses the keyboard. An unsaved draft stays for next time.
final class QuickCapturePanel: NSPanel, NSTextFieldDelegate, NSWindowDelegate {
  var onSave: ((String, String) -> Void)?
  var onOpenApp: (() -> Void)?
  var onQuit: (() -> Void)?
  var saving = false

  private let titleField = NSTextField()
  private let notesField = NSTextField()
  private let statusLabel = NSTextField(labelWithString: "")
  private let openButton = NSButton(title: "", target: nil, action: nil)
  private let quitButton = NSButton(title: "", target: nil, action: nil)
  private lazy var footer = NSStackView(
    views: [statusLabel, NSView(), openButton, quitButton])
  private lazy var stack = NSStackView(views: [titleField, notesField, separator, footer])
  private let separator = NSBox()
  /// The buttons' own font, which larger and smaller text starts from.
  private var buttonFont: NSFont?
  private var titleWidth: NSLayoutConstraint?
  private var closeGeneration = 0

  /// At a text scale of 1. At 2 the width still fits the smallest Mac screen.
  private static let baseSize = NSSize(width: 440, height: 124)
  private var textScale: CGFloat = 1

  init() {
    super.init(
      contentRect: NSRect(origin: .zero, size: Self.baseSize),
      styleMask: [.nonactivatingPanel, .titled, .fullSizeContentView],
      backing: .buffered, defer: true)
    titleVisibility = .hidden
    titlebarAppearsTransparent = true
    isMovableByWindowBackground = true
    standardWindowButton(.closeButton)?.isHidden = true
    standardWindowButton(.miniaturizeButton)?.isHidden = true
    standardWindowButton(.zoomButton)?.isHidden = true
    level = .floating
    hidesOnDeactivate = false
    isReleasedWhenClosed = false
    collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .transient]
    delegate = self
    buildContent()
  }

  override var canBecomeKey: Bool { true }

  private func buildContent() {
    let background = NSVisualEffectView()
    background.material = .popover
    background.blendingMode = .behindWindow
    background.state = .active
    contentView = background

    for field in [titleField, notesField] {
      field.isBordered = false
      field.drawsBackground = false
      field.focusRingType = .none
      field.usesSingleLineMode = true
      field.lineBreakMode = .byTruncatingTail
      field.cell?.isScrollable = true
      field.delegate = self
    }

    separator.boxType = .separator

    statusLabel.textColor = .secondaryLabelColor
    statusLabel.lineBreakMode = .byTruncatingTail
    statusLabel.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)

    for button in [openButton, quitButton] {
      button.bezelStyle = .inline
      button.controlSize = .small
      button.target = self
    }
    buttonFont = openButton.font
    openButton.action = #selector(openApp)
    quitButton.action = #selector(quitApp)

    footer.orientation = .horizontal

    stack.orientation = .vertical
    stack.alignment = .leading
    stack.translatesAutoresizingMaskIntoConstraints = false
    background.addSubview(stack)
    let titleWidth = titleField.widthAnchor.constraint(equalTo: stack.widthAnchor)
    self.titleWidth = titleWidth
    NSLayoutConstraint.activate([
      stack.leadingAnchor.constraint(equalTo: background.leadingAnchor),
      stack.trailingAnchor.constraint(equalTo: background.trailingAnchor),
      stack.topAnchor.constraint(equalTo: background.topAnchor),
      stack.bottomAnchor.constraint(equalTo: background.bottomAnchor),
      titleWidth,
      notesField.widthAnchor.constraint(equalTo: titleField.widthAnchor),
      separator.widthAnchor.constraint(equalTo: titleField.widthAnchor),
      footer.widthAnchor.constraint(equalTo: titleField.widthAnchor),
    ])
    applyTextScale()
  }

  /// Fonts and the space around them; the box itself follows in `fit`.
  private func applyTextScale() {
    let scale = textScale
    titleField.font = .systemFont(ofSize: 17 * scale)
    notesField.font = .systemFont(ofSize: 13 * scale)
    statusLabel.font = .systemFont(ofSize: 12 * scale)
    for button in [openButton, quitButton] {
      // Made for any height, unlike the inline style.
      button.bezelStyle = scale > 1 ? .regularSquare : .inline
      if let font = buttonFont {
        button.font =
          scale == 1 ? font : NSFont(descriptor: font.fontDescriptor, size: font.pointSize * scale)
      }
    }
    footer.spacing = 8 * scale
    stack.spacing = 8 * scale
    stack.edgeInsets = NSEdgeInsets(
      top: 16 * scale, left: 16 * scale, bottom: 12 * scale, right: 16 * scale)
    titleWidth?.constant = -32 * scale
  }

  /// Sizes the box for its text, keeping its top edge and centre in place.
  private func fit() {
    guard let contentView else { return }
    let size = NSSize(
      width: Self.baseSize.width * textScale,
      height: max(Self.baseSize.height * textScale, contentView.fittingSize.height))
    let old = frame
    let new = frameRect(forContentRect: NSRect(origin: .zero, size: size)).size
    guard new != old.size else { return }
    setFrame(
      NSRect(
        x: old.midX - new.width / 2, y: old.maxY - new.height,
        width: new.width, height: new.height),
      display: true)
  }

  func apply(_ strings: [String: String], textScale: CGFloat) {
    titleField.placeholderString = strings["placeholder"]
    notesField.placeholderString = strings["notes"]
    openButton.title = strings["open"] ?? ""
    quitButton.title = strings["quit"] ?? ""
    titleField.setAccessibilityLabel(strings["placeholder"])
    notesField.setAccessibilityLabel(strings["notes"])
    if textScale != self.textScale {
      self.textScale = textScale
      applyTextScale()
      fit()
    }
  }

  func focusTitle() {
    closeGeneration += 1
    statusLabel.stringValue = ""
    makeFirstResponder(titleField)
  }

  var hasText: Bool { !titleField.stringValue.isEmpty || !notesField.stringValue.isEmpty }

  func setTitle(_ text: String) { titleField.stringValue = text }

  func clear() {
    titleField.stringValue = ""
    notesField.stringValue = ""
  }

  func showStatus(_ text: String, success: Bool) {
    statusLabel.stringValue = success ? "✓ \(text)" : text
    statusLabel.textColor = success ? .secondaryLabelColor : .systemRed
  }

  /// Leaves the confirmation up briefly, unless the box is opened again.
  func closeSoon() {
    closeGeneration += 1
    let generation = closeGeneration
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { [weak self] in
      guard let self, self.closeGeneration == generation else { return }
      self.orderOut(nil)
    }
  }

  private func submit() {
    guard !saving else { return }
    let title = titleField.stringValue
    guard !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
      NSSound.beep()
      return
    }
    onSave?(title, notesField.stringValue)
  }

  @objc private func openApp() { onOpenApp?() }
  @objc private func quitApp() { onQuit?() }

  func control(
    _ control: NSControl, textView: NSTextView, doCommandBy selector: Selector
  ) -> Bool {
    switch selector {
    case #selector(NSResponder.insertNewline(_:)):
      submit()
      return true
    case #selector(NSResponder.cancelOperation(_:)):
      orderOut(nil)
      return true
    default:
      return false
    }
  }

  override func cancelOperation(_ sender: Any?) { orderOut(nil) }

  func windowDidResignKey(_ notification: Notification) {
    if !saving { orderOut(nil) }
  }

  /// The app is usually not active while the box is up, so edit commands
  /// are sent here rather than relying on the main menu.
  override func performKeyEquivalent(with event: NSEvent) -> Bool {
    let flags = event.modifierFlags.intersection(.deviceIndependentFlagsMask)
      .subtracting([.capsLock, .numericPad, .function])
    let key = event.charactersIgnoringModifiers?.lowercased() ?? ""
    var action: Selector?
    if flags == .command {
      switch key {
      case "x": action = #selector(NSText.cut(_:))
      case "c": action = #selector(NSText.copy(_:))
      case "v": action = #selector(NSText.paste(_:))
      case "a": action = #selector(NSText.selectAll(_:))
      case "z": action = Selector(("undo:"))
      case "w":
        orderOut(nil)
        return true
      default: break
      }
    } else if flags == [.command, .shift], key == "z" {
      action = Selector(("redo:"))
    }
    if let action, NSApp.sendAction(action, to: nil, from: self) { return true }
    return super.performKeyEquivalent(with: event)
  }
}
