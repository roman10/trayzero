import Cocoa
import FlutterMacOS
import ImageIO
import UniformTypeIdentifiers

class MainFlutterWindow: NSWindow {
  // Retained so the menu-label handler stays registered.
  private var desktopCommands: FlutterMethodChannel?
  private var imageChannel: FlutterMethodChannel?

  override func awakeFromNib() {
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
      guard call.method == "setLabels", let labels = call.arguments as? [String: String] else {
        result(FlutterMethodNotImplemented)
        return
      }
      self?.updateMenuLabels(labels, in: NSApp.mainMenu)
      result(nil)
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

    super.awakeFromNib()
    contentMinSize = NSSize(width: 480, height: 430)
    center()
    setFrameAutosaveName("TrayzeroMainWindow")
  }

  private func updateMenuLabels(_ labels: [String: String], in menu: NSMenu?) {
    for item in menu?.items ?? [] {
      if let label = labels[item.identifier?.rawValue ?? ""] {
        item.title = label
      }
      updateMenuLabels(labels, in: item.submenu)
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
