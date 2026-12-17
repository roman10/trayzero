import Cocoa
import FlutterMacOS
import ImageIO
import UniformTypeIdentifiers

class MainFlutterWindow: NSWindow {
  // Retained so its handler stays registered.
  private var desktopCommands: FlutterMethodChannel?
  private var imageChannel: FlutterMethodChannel?
  private var syncFolderGrants: SyncFolderGrants?
  private var lanDiscovery: LanDiscoveryChannel?
  private var bluetoothSync: BluetoothSyncChannel?
  private var assistantSetup: AssistantSetupChannel?
  /// The menu-bar icon and global capture shortcut (ADR 0024).
  private(set) var quickCapture: QuickCaptureController?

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
    self.contentViewController = flutterViewController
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
      default:
        result(FlutterMethodNotImplemented)
      }
    }
    desktopCommands = channel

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
    contentMinSize = NSSize(width: 480, height: 430)
    center()
    setFrameAutosaveName("TrayzeroMainWindow")
    // The engine starts when its view first appears, which a hidden launch
    // never does; start it here.
    if assistant.isBackgroundLaunch {
      flutterViewController.engine.run(withEntrypoint: nil)
    }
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
