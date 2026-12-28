import Cocoa
import FlutterMacOS
import WidgetKit

/// The app's side of its desktop and Notification Center widgets (ADR 0036),
/// over the `app.cleartray/launch_link` channel the phones use too: writes
/// what the widgets show, hands their ticks to Dart, and passes on links.
final class WidgetHost {
  static let shared = WidgetHost()

  private var channel: FlutterMethodChannel?
  /// A link that arrived before Dart asked for one.
  private var pendingLink: String?
  private var dartReady = false

  /// Nil when this copy has no widgets: macOS before 14, a build the team did
  /// not sign, or one without the extension. Such a copy leaves the app
  /// group alone.
  private lazy var store: WidgetStore? = {
    guard #available(macOS 14.0, *),
      let plugIns = Bundle.main.builtInPlugInsURL,
      FileManager.default.fileExists(
        atPath: plugIns.appendingPathComponent("TrayzeroWidgets.appex").path)
    else { return nil }
    return WidgetStore.shared()
  }()

  static func isWidgetLink(_ url: URL) -> Bool { url.scheme == "cleartray" }

  func attach(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(
      name: "app.cleartray/launch_link", binaryMessenger: messenger)
    channel.setMethodCallHandler { [weak self] call, result in
      self?.handle(call, result: result)
    }
    self.channel = channel
    // A new engine asks again before links are pushed to it.
    dartReady = false
    guard store != nil else { return }
    WidgetStore.onTick { [weak self] in
      guard let self = self, self.dartReady else { return }
      self.channel?.invokeMethod("queueChanged", arguments: nil)
    }
  }

  func open(_ link: URL) {
    if dartReady, let channel = channel {
      channel.invokeMethod("open", arguments: link.absoluteString)
    } else {
      pendingLink = link.absoluteString
    }
  }

  private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    let arguments = call.arguments as? [String: Any]
    do {
      switch call.method {
      case "takePending":
        dartReady = true
        result(pendingLink)
        pendingLink = nil
      case "publishWidget":
        guard let store = store,
          let snapshot = (arguments?["widget"] as? String).flatMap(WidgetStore.Snapshot.init),
          let json = arguments?["json"] as? String
        else { return result(false) }
        try store.write(json, to: snapshot)
        WidgetCenter.shared.reloadTimelines(ofKind: snapshot.rawValue)
        result(true)
      case "readExternalQueue":
        guard let store = store, call.arguments as? String == WidgetStore.completionsKey else {
          return result("[]")
        }
        let queue = try JSONEncoder().encode(store.completions())
        result(String(decoding: queue, as: UTF8.self))
      case "acknowledgeExternalQueue":
        if let store = store, arguments?["key"] as? String == WidgetStore.completionsKey {
          try store.acknowledge(Set(arguments?["receipts"] as? [String] ?? []))
          // Also when the snapshot did not change: a tick on an item that was
          // already done still has to lose its mark.
          WidgetCenter.shared.reloadTimelines(ofKind: WidgetStore.Snapshot.nextActions.rawValue)
        }
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    } catch {
      result(
        FlutterError(code: "widget_store_failed", message: error.localizedDescription, details: nil)
      )
    }
  }
}
