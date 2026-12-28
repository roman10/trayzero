import Flutter
import UIKit

/// Keeps the app running for a moment after it leaves the screen, so a device
/// sync can finish (ADR 0020 §8). `begin` returns a task for `end`; iOS ends
/// tasks that take too long.
final class BackgroundTimePlugin: NSObject, FlutterPlugin {
  /// Touched only on the main thread.
  private var tasks: Set<UIBackgroundTaskIdentifier> = []

  static func register(with registrar: FlutterPluginRegistrar) {
    registrar.addMethodCallDelegate(BackgroundTimePlugin(), channel: FlutterMethodChannel(
      name: "app.cleartray/background_time", binaryMessenger: registrar.messenger()))
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "begin":
      var task: UIBackgroundTaskIdentifier = .invalid
      task = UIApplication.shared.beginBackgroundTask(withName: "Device sync") { [weak self] in
        self?.end(task)
      }
      guard task != .invalid else { return result(nil) }
      tasks.insert(task)
      result(task.rawValue)
    case "end":
      if let id = call.arguments as? Int { end(UIBackgroundTaskIdentifier(rawValue: id)) }
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func end(_ task: UIBackgroundTaskIdentifier) {
    if tasks.remove(task) != nil { UIApplication.shared.endBackgroundTask(task) }
  }
}
