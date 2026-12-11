import Cocoa
import FlutterMacOS

/// Lasting access to folders the person chose for device sync (ADR 0020).
/// The sandbox grants a chosen folder only until the app quits, so the grant
/// is kept as a security-scoped bookmark and resolved again at each launch.
/// File access itself happens in Dart (`IoSyncStorage`) once access starts.
final class SyncFolderGrants {
  private let channel: FlutterMethodChannel
  /// Folders whose access has started, by bookmark: kept for the process's
  /// life because sync reads them often.
  private var accessing: [String: URL] = [:]

  init(messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(name: "app.cleartray/folder_grant", binaryMessenger: messenger)
    channel.setMethodCallHandler { [weak self] call, result in
      self?.handle(call, result: result)
    }
  }

  private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    let handle = (call.arguments as? [String: Any])?["handle"] as? String
    switch call.method {
    case "chooseFolder":
      chooseFolder(result: result)
    case "access":
      guard let handle else { return result(Self.error("Missing folder handle")) }
      do {
        result(try access(handle).path)
      } catch {
        result(Self.error(error.localizedDescription))
      }
    case "release":
      if let handle, let url = accessing.removeValue(forKey: handle) {
        url.stopAccessingSecurityScopedResource()
      }
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func chooseFolder(result: @escaping FlutterResult) {
    let panel = NSOpenPanel()
    panel.canChooseDirectories = true
    panel.canChooseFiles = false
    panel.canCreateDirectories = true
    panel.allowsMultipleSelection = false
    panel.prompt = NSLocalizedString("Choose", comment: "Choose a sync folder")
    let finish: (NSApplication.ModalResponse) -> Void = { response in
      guard response == .OK, let url = panel.url else { return result(nil) }
      do {
        let bookmark = try url.bookmarkData(
          options: .withSecurityScope, includingResourceValuesForKeys: nil, relativeTo: nil)
        result(["handle": bookmark.base64EncodedString(), "label": url.lastPathComponent])
      } catch {
        result(FlutterError(code: "folder", message: error.localizedDescription, details: nil))
      }
    }
    if let window = NSApp.keyWindow ?? NSApp.mainWindow {
      panel.beginSheetModal(for: window, completionHandler: finish)
    } else {
      finish(panel.runModal())
    }
  }

  /// Resolves [handle] and starts access once. A stale bookmark that still
  /// resolves is fine: the folder was renamed or moved, and is still granted.
  private func access(_ handle: String) throws -> URL {
    if let url = accessing[handle] {
      var isFolder: ObjCBool = false
      if FileManager.default.fileExists(atPath: url.path, isDirectory: &isFolder), isFolder.boolValue {
        return url
      }
      // Gone from where it was: resolve the bookmark again, it may have moved.
      url.stopAccessingSecurityScopedResource()
      accessing[handle] = nil
    }
    guard let data = Data(base64Encoded: handle) else { throw CocoaError(.fileReadCorruptFile) }
    var stale = false
    let url = try URL(
      resolvingBookmarkData: data, options: .withSecurityScope,
      relativeTo: nil, bookmarkDataIsStale: &stale)
    guard url.startAccessingSecurityScopedResource() else {
      throw CocoaError(.fileReadNoPermission)
    }
    accessing[handle] = url
    return url
  }

  private static func error(_ message: String) -> FlutterError {
    FlutterError(code: "unavailable", message: message, details: nil)
  }
}
