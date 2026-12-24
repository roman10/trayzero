import Cocoa
import FlutterMacOS
import ImageIO
import UniformTypeIdentifiers

class MainFlutterWindow: NSWindow {
  // Retained so its handler stays registered.
  private var desktopCommands: FlutterMethodChannel?
  private var iconChannel: FlutterMethodChannel?
  private var imageChannel: FlutterMethodChannel?
  private var syncFolderGrants: SyncFolderGrants?
  private var lanDiscovery: LanDiscoveryChannel?
  private var bluetoothSync: BluetoothSyncChannel?
  private var assistantSetup: AssistantSetupChannel?
  /// The menu-bar icon and global capture shortcut (ADR 0024).
  private(set) var quickCapture: QuickCaptureController?
  /// The title bar merged with the app's own bar (ADR 0029).
  private(set) var titleBar: TitleBar?

  override func sendEvent(_ event: NSEvent) {
    titleBar?.willSend(event)
    super.sendEvent(event)
  }

  override func performKeyEquivalent(with event: NSEvent) -> Bool {
    // AppKit can report ⌘K while Flutter's modifier state still says plain K.
    // In the wide Inbox that moves the selection before the View menu sees it.
    // Route this chord once, including when the open palette disables the
    // View menu. Flutter still decides whether a modal route blocks it.
    if event.type == .keyDown,
      event.modifierFlags.intersection([.command, .control, .option, .shift]) == .command,
      event.charactersIgnoringModifiers?.lowercased() == "k",
      let channel = desktopCommands
    {
      if !event.isARepeat { channel.invokeMethod("commandPalette", arguments: nil) }
      return true
    }
    return super.performKeyEquivalent(with: event)
  }

  override func awakeFromNib() {
    // Before the engine opens the database: may hand off to a running copy
    // and exit, or mark this as a windowless launch for an AI assistant.
    let assistant = AssistantHost.shared
    assistant.prepareLaunch()
    if assistant.isBackgroundLaunch { alphaValue = 0 }

    // Single-window app: drop the View menu's "Show Tab Bar"/"Show All Tabs".
    NSWindow.allowsAutomaticWindowTabbing = false
    tabbingMode = .disallowed

    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    // The whole window, as the content will fill it: 480 x 430 under an
    // ordinary title bar, as before the two were merged.
    let smallest = frameRect(forContentRect: NSRect(x: 0, y: 0, width: 480, height: 430)).size
    self.contentViewController = flutterViewController
    titleBar = TitleBar(window: self, flutter: flutterViewController)
    self.setFrame(windowFrame, display: true)

    RegisterGeneratedPlugins(registry: flutterViewController)

    let channel = FlutterMethodChannel(
      name: "app.trayzero/desktop_commands",
      binaryMessenger: flutterViewController.engine.binaryMessenger)
    channel.setMethodCallHandler { [weak self] call, result in
      switch call.method {
      case "closeWindow":
        self?.performClose(nil)
        result(nil)
      case "showWindow":
        self?.showIfHidden()
        result(nil)
      case "raiseWindow":
        self?.raise()
        result(nil)
      case "quitAccepted", "quitCancelled":
        (NSApp.delegate as? AppDelegate)?.quitAnswered(call.method == "quitAccepted")
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
    desktopCommands = channel

    let icons = FlutterMethodChannel(
      name: "app.cleartray/app_icon",
      binaryMessenger: flutterViewController.engine.binaryMessenger)
    icons.setMethodCallHandler(DockIcon.handle)
    iconChannel = icons

    let images = FlutterMethodChannel(
      name: "app.trayzero/image_downscale",
      binaryMessenger: flutterViewController.engine.binaryMessenger)
    images.setMethodCallHandler { call, result in
      guard call.method == "downscale",
        let args = call.arguments as? [String: Any],
        let path = args["path"] as? String,
        let maxPixel = args["maxPixel"] as? Int
      else {
        result(FlutterMethodNotImplemented)
        return
      }
      DispatchQueue.global(qos: .userInitiated).async {
        let output = AttachmentImageDownscaler.downscale(path: path, maxPixel: maxPixel)
        DispatchQueue.main.async { result(output) }
      }
    }
    imageChannel = images

    syncFolderGrants = SyncFolderGrants(
      messenger: flutterViewController.engine.binaryMessenger)

    lanDiscovery = LanDiscoveryChannel(messenger: flutterViewController.engine.binaryMessenger)
    bluetoothSync = BluetoothSyncChannel(messenger: flutterViewController.engine.binaryMessenger)
    assistantSetup = AssistantSetupChannel(messenger: flutterViewController.engine.binaryMessenger)
    quickCapture = QuickCaptureController(messenger: flutterViewController.engine.binaryMessenger)
    assistant.attach(messenger: flutterViewController.engine.binaryMessenger, window: self)
    AppUpdater.shared.attach(messenger: flutterViewController.engine.binaryMessenger)

    super.awakeFromNib()
    minSize = smallest
    // AppKit adds the toolbar's height, though the content lies under it.
    let added = minSize.height - smallest.height
    if added > 0 { minSize.height = smallest.height - added }
    center()
    setFrameAutosaveName("TrayzeroMainWindow")
    // The engine starts when its view first appears, which a hidden launch
    // never does; start it here.
    if assistant.isBackgroundLaunch {
      flutterViewController.engine.run(withEntrypoint: nil)
    }
  }

  /// Puts the window in front of everything for a question Flutter asks
  /// while the app may be hidden, minimized or behind other apps (a quit
  /// that needs an answer).
  func raise() {
    if AssistantHost.shared.isInBackgroundMode {
      AssistantHost.shared.showWindow()
      return
    }
    if isMiniaturized { deminiaturize(nil) }
    NSApp.activate(ignoringOtherApps: true)
    makeKeyAndOrderFront(nil)
  }

  /// Brings back a window that closing it hid (ADR 0024), or that a
  /// background launch never showed (ADR 0023).
  func showIfHidden() {
    if AssistantHost.shared.isInBackgroundMode {
      AssistantHost.shared.showWindow()
    } else if !isVisible && !isMiniaturized {
      makeKeyAndOrderFront(nil)
    }
  }
}

/// Shrinks a picked photo with ImageIO, which reads HEIC, RAW and TIFF that
/// Flutter cannot decode and that image_picker_macos copies at full size.
enum AttachmentImageDownscaler {
  /// Returns the path of a resized copy, or nil to keep the original: when it
  /// is already small, upright and in a format Flutter displays, or on failure.
  static func downscale(path: String, maxPixel: Int) -> String? {
    let url = URL(fileURLWithPath: path)
    guard maxPixel > 0,
      let source = CGImageSourceCreateWithURL(url as CFURL, nil),
      let type = CGImageSourceGetType(source) as String?,
      let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil)
        as? [CFString: Any],
      let width = properties[kCGImagePropertyPixelWidth] as? Int,
      let height = properties[kCGImagePropertyPixelHeight] as? Int
    else { return nil }

    let longest = max(width, height)
    let orientation = properties[kCGImagePropertyOrientation] as? Int ?? 1
    let displayable: Set<String> = [
      UTType.jpeg.identifier, UTType.png.identifier,
      UTType.gif.identifier, UTType.webP.identifier,
    ]
    if displayable.contains(type) && longest <= maxPixel && orientation == 1 {
      return nil
    }

    let options: [CFString: Any] = [
      kCGImageSourceCreateThumbnailFromImageAlways: true,
      kCGImageSourceCreateThumbnailWithTransform: true,
      kCGImageSourceThumbnailMaxPixelSize: min(maxPixel, longest),
    ]
    guard let image = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary)
    else { return nil }

    // JPEG has no alpha channel; keep transparent images (screenshots with
    // window shadows) as PNG so their background does not turn black.
    let hasAlpha = properties[kCGImagePropertyHasAlpha] as? Bool ?? false
    let outputType = hasAlpha ? UTType.png : UTType.jpeg
    let directory = FileManager.default.temporaryDirectory
      .appendingPathComponent("attachment-\(UUID().uuidString)", isDirectory: true)
    do {
      try FileManager.default.createDirectory(
        at: directory, withIntermediateDirectories: true)
    } catch {
      return nil
    }
    let output = directory
      .appendingPathComponent(url.deletingPathExtension().lastPathComponent)
      .appendingPathExtension(hasAlpha ? "png" : "jpg")
    guard
      let destination = CGImageDestinationCreateWithURL(
        output as CFURL, outputType.identifier as CFString, 1, nil)
    else { return nil }
    CGImageDestinationAddImage(
      destination, image,
      [kCGImageDestinationLossyCompressionQuality: 0.85] as CFDictionary)
    return CGImageDestinationFinalize(destination) ? output.path : nil
  }
}

/// Only change the running app. Finder owns the signed bundle's on-disk icon.
enum DockIcon {
  private static let key = "trayzero.dockIcon"
  private static let palettes = ["amber", "blue", "cyan", "teal", "green", "violet", "rose"]

  private static func artwork(_ id: String) -> NSImage? {
    guard palettes.contains(id) else { return nil }
    return NSImage(named: "Dock-\(id)")
  }

  private static var selection: String {
    guard let id = UserDefaults.standard.string(forKey: key), artwork(id) != nil
    else { return "system" }
    return id
  }

  static func restore() {
    // Respect Finder customizations until the user explicitly picks a Dock icon.
    if let image = artwork(selection) {
      NSApp.applicationIconImage = image
    }
  }

  static func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "getState":
      break
    case "setIcon":
      guard let args = call.arguments as? [String: Any], let id = args["icon"] as? String,
        let image = artwork(id)
      else {
        result(FlutterError(code: "icon_unavailable", message: nil, details: nil))
        return
      }
      NSApp.applicationIconImage = image
      UserDefaults.standard.set(id, forKey: key)
    case "resetDockIcon":
      UserDefaults.standard.removeObject(forKey: key)
      NSApp.applicationIconImage = nil
    case "copyIcon":
      guard let image = artwork(selection), let data = image.tiffRepresentation else {
        result(false)
        return
      }
      let board = NSPasteboard.general
      board.clearContents()
      guard board.setData(data, forType: .tiff) else {
        result(false)
        return
      }
      NSWorkspace.shared.activateFileViewerSelecting([Bundle.main.bundleURL])
      result(true)
      return
    default:
      result(FlutterMethodNotImplemented)
      return
    }
    result(["supported": true, "icon": selection])
  }
}
