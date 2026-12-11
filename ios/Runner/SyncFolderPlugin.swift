import Flutter
import UIKit

/// Folder transport for device sync (ADR 0020). The handle is the base64
/// bookmark returned by FolderBackupPlugin's `chooseFolder`; the Dart side
/// addresses files by relative '/'-separated paths inside that folder.
final class SyncFolderPlugin: NSObject, FlutterPlugin {
  private let worker = DispatchQueue(label: "app.cleartray.sync-folder")
  /// Resolved, security-scoped folders by handle. Touched only on `worker`.
  /// Access stays open for the process lifetime because sync calls are frequent.
  private var folders: [String: URL] = [:]

  static func register(with registrar: FlutterPluginRegistrar) {
    registrar.addMethodCallDelegate(SyncFolderPlugin(), channel: FlutterMethodChannel(
      name: "app.cleartray/sync_folder", binaryMessenger: registrar.messenger()))
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard ["list", "read", "write", "delete", "release"].contains(call.method) else {
      result(FlutterMethodNotImplemented)
      return
    }
    guard let args = call.arguments as? [String: Any],
          let handle = args["handle"] as? String else {
      result(FlutterError(code: "path", message: "Invalid sync folder arguments", details: nil))
      return
    }
    if call.method == "release" {
      // Ends the folder's security scope once the device leaves sync.
      worker.async {
        self.folders.removeValue(forKey: handle)?.stopAccessingSecurityScopedResource()
        DispatchQueue.main.async { result(nil) }
      }
      return
    }
    let mutating = call.method == "write" || call.method == "delete"
    // Let a write that is already under way finish after the user leaves.
    var task: UIBackgroundTaskIdentifier = .invalid
    if mutating {
      task = UIApplication.shared.beginBackgroundTask(withName: "Sync folder") {
        if task != .invalid { UIApplication.shared.endBackgroundTask(task); task = .invalid }
      }
    }
    worker.async {
      let outcome: Result<Any?, Error> = Result { () throws -> Any? in
        let root = try self.folder(for: handle)
        switch call.method {
        case "list":
          return try SyncFolderStorage.list(in: root, folder: args["folder"] as? String ?? "")
        case "read":
          guard let path = args["path"] as? String else { throw SyncFolderError.path }
          return try SyncFolderStorage.read(in: root, path: path).map { FlutterStandardTypedData(bytes: $0) }
        case "write":
          guard let path = args["path"] as? String,
                let bytes = args["bytes"] as? FlutterStandardTypedData else { throw SyncFolderError.path }
          try SyncFolderStorage.write(in: root, path: path, data: bytes.data)
          return nil
        default:
          guard let path = args["path"] as? String else { throw SyncFolderError.path }
          try SyncFolderStorage.delete(in: root, path: path)
          return nil
        }
      }
      DispatchQueue.main.async {
        if task != .invalid { UIApplication.shared.endBackgroundTask(task); task = .invalid }
        switch outcome {
        case .success(let value): result(value)
        case .failure(let error): result(SyncFolderStorage.flutterError(error))
        }
      }
    }
  }

  /// Resolves the bookmark once per handle. A stale bookmark that still
  /// resolves is used as is; only a folder that is gone is re-resolved.
  private func folder(for handle: String) throws -> URL {
    if let cached = folders[handle] {
      if SyncFolderStorage.isDirectory(cached) { return cached }
      cached.stopAccessingSecurityScopedResource()
      folders[handle] = nil
    }
    guard let data = Data(base64Encoded: handle) else { throw SyncFolderError.unavailable }
    var stale = false
    guard let url = try? URL(resolvingBookmarkData: data, bookmarkDataIsStale: &stale),
          url.startAccessingSecurityScopedResource() else {
      throw SyncFolderError.unavailable
    }
    guard SyncFolderStorage.isDirectory(url) else {
      url.stopAccessingSecurityScopedResource()
      throw SyncFolderError.unavailable
    }
    folders[handle] = url
    return url
  }
}

enum SyncFolderError: Error {
  case path
  case unavailable
}

/// File operations on an already-resolved folder, kept free of bookmarks so
/// native tests can run them against temp directories.
enum SyncFolderStorage {
  private static let segmentPattern = "^[A-Za-z0-9][A-Za-z0-9._-]*$"

  static func flutterError(_ error: Error) -> FlutterError {
    switch error {
    case SyncFolderError.path:
      return FlutterError(code: "path", message: "Invalid sync path", details: nil)
    case SyncFolderError.unavailable:
      return FlutterError(code: "unavailable", message: "Sync folder is unavailable", details: nil)
    default:
      return FlutterError(code: "io", message: error.localizedDescription, details: nil)
    }
  }

  /// Splits a relative path, rejecting anything that could leave the folder
  /// or name a hidden file. "" is the root only when `allowRoot`.
  static func segments(of path: String, allowRoot: Bool) throws -> [String] {
    if path.isEmpty {
      if allowRoot { return [] }
      throw SyncFolderError.path
    }
    let parts = path.split(separator: "/", omittingEmptySubsequences: false).map(String.init)
    for part in parts where part.range(of: segmentPattern, options: .regularExpression) == nil {
      throw SyncFolderError.path
    }
    return parts
  }

  static func isDirectory(_ url: URL) -> Bool {
    var directory: ObjCBool = false
    return FileManager.default.fileExists(atPath: url.path, isDirectory: &directory) && directory.boolValue
  }

  private static func url(in root: URL, _ parts: [String]) -> URL {
    parts.enumerated().reduce(root) { url, part in
      url.appendingPathComponent(part.element, isDirectory: part.offset < parts.count - 1)
    }
  }

  /// iCloud Drive stands in ".<name>.icloud" for an item not downloaded yet.
  private static func placeholder(for url: URL) -> URL {
    url.deletingLastPathComponent().appendingPathComponent(".\(url.lastPathComponent).icloud")
  }

  static func realName(of fileName: String) -> String? {
    guard fileName.hasPrefix(".") else { return fileName }
    guard fileName.hasSuffix(".icloud") else { return nil }
    let name = String(fileName.dropFirst().dropLast(".icloud".count))
    return name.isEmpty || name.hasPrefix(".") ? nil : name
  }

  private static func isMissing(_ error: Error) -> Bool {
    let ns = error as NSError
    if ns.domain == NSCocoaErrorDomain {
      return ns.code == NSFileReadNoSuchFileError || ns.code == NSFileNoSuchFileError
    }
    return ns.domain == NSPOSIXErrorDomain && ns.code == Int(ENOENT)
  }

  /// Direct children of `folder` (files and directories), hidden names
  /// excluded except iCloud placeholders, which report their real name.
  static func list(in root: URL, folder: String) throws -> [String] {
    let target = url(in: root, try segments(of: folder, allowRoot: true))
    guard isDirectory(target) else { return [] }
    var coordinationError: NSError?
    var failure: Error?
    var names = Set<String>()
    NSFileCoordinator().coordinate(readingItemAt: target, options: [], error: &coordinationError) { directory in
      do {
        for name in try FileManager.default.contentsOfDirectory(atPath: directory.path) {
          if let real = realName(of: name) { names.insert(real) }
        }
      } catch { if !isMissing(error) { failure = error } }
    }
    if let error = coordinationError ?? (failure as NSError?) {
      if isMissing(error) { return [] }
      throw error
    }
    return names.sorted()
  }

  /// File bytes, or nil when neither the file nor its iCloud placeholder
  /// exists. The coordinated read downloads an evicted iCloud item.
  static func read(in root: URL, path: String) throws -> Data? {
    let target = url(in: root, try segments(of: path, allowRoot: false))
    let files = FileManager.default
    var evicted = false
    if !files.fileExists(atPath: target.path) {
      guard files.fileExists(atPath: placeholder(for: target).path) else { return nil }
      evicted = true
      try? files.startDownloadingUbiquitousItem(at: target)
    }
    var coordinationError: NSError?
    var failure: Error?
    var contents: Data?
    NSFileCoordinator().coordinate(readingItemAt: target, options: [], error: &coordinationError) { url in
      do { contents = try Data(contentsOf: url) } catch { failure = error }
    }
    if let error = coordinationError ?? (failure as NSError?) {
      // An evicted file still downloading is not missing: report an error,
      // so the sync is retried instead of treating the file as absent.
      if isMissing(error) && !evicted { return nil }
      throw error
    }
    return contents
  }

  /// Writes a hidden sibling first, then swaps it in so readers on other
  /// devices never see a partially written file.
  static func write(in root: URL, path: String, data: Data) throws {
    let target = url(in: root, try segments(of: path, allowRoot: false))
    var coordinationError: NSError?
    var failure: Error?
    NSFileCoordinator().coordinate(writingItemAt: target, options: .forReplacing,
                                   error: &coordinationError) { url in
      let files = FileManager.default
      let directory = url.deletingLastPathComponent()
      let partial = directory.appendingPathComponent(
        ".\(url.lastPathComponent).\(UUID().uuidString.lowercased()).partial")
      do {
        try files.createDirectory(at: directory, withIntermediateDirectories: true)
        try data.write(to: partial)
        if files.fileExists(atPath: url.path) {
          _ = try files.replaceItemAt(url, withItemAt: partial)
        } else {
          try files.moveItem(at: partial, to: url)
        }
      } catch {
        try? files.removeItem(at: partial)
        failure = error
      }
    }
    if let error = coordinationError ?? (failure as NSError?) { throw error }
  }

  /// Removes the file (or its iCloud placeholder); already missing is fine.
  static func delete(in root: URL, path: String) throws {
    let target = url(in: root, try segments(of: path, allowRoot: false))
    var coordinationError: NSError?
    var failure: Error?
    NSFileCoordinator().coordinate(writingItemAt: target, options: .forDeleting,
                                   error: &coordinationError) { url in
      let files = FileManager.default
      let stub = placeholder(for: url)
      do {
        // Both can exist while iCloud catches up; either would bring the
        // file back in list or read.
        if files.fileExists(atPath: url.path) { try files.removeItem(at: url) }
        if files.fileExists(atPath: stub.path) { try files.removeItem(at: stub) }
      } catch { if !isMissing(error) { failure = error } }
    }
    if let error = coordinationError ?? (failure as NSError?) {
      if isMissing(error) { return }
      throw error
    }
  }
}
