import Flutter
import UIKit
import WidgetKit

/// Delivers widget links, Universal Links and App Intent launches to Dart
/// over `app.cleartray/launch_link` at cold and warm start (ADRs 0009 and 0018).
///
/// A link that arrives before Dart asks (`takePending`) is held; later links
/// are pushed with `open`. Flutter's own deep linking is disabled in
/// Info.plist, so go_router never sees the raw URL.
final class LaunchLinkRelay: NSObject, FlutterSceneLifeCycleDelegate {
    static let shared = LaunchLinkRelay()

    private var channel: FlutterMethodChannel?
    private var pending: String?
    private var dartReady = false

    private override init() {
        super.init()
        let center = NotificationCenter.default
        center.addObserver(forName: .trayzeroLaunchRequested, object: nil, queue: .main) { [weak self] _ in
            if let link = TrayzeroShared.takePendingLaunch() { self?.deliver(link) }
        }
        center.addObserver(forName: .trayzeroQueueChanged, object: nil, queue: .main) { [weak self] _ in
            guard let self = self, self.dartReady else { return }
            self.channel?.invokeMethod("queueChanged", arguments: nil)
        }
    }

    func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(name: "app.cleartray/launch_link", binaryMessenger: registrar.messenger())
        self.channel = channel
        // A new engine (e.g. hot restart) must ask again before links are pushed.
        dartReady = false
        channel.setMethodCallHandler { [weak self] call, result in
            guard let self = self else { return result(nil) }
            switch call.method {
            case "takePending":
                self.dartReady = true
                let link = self.pending ?? TrayzeroShared.takePendingLaunch()
                self.pending = nil
                result(link)
            case "readExternalQueue":
                do {
                    result(try TrayzeroShared.encodedQueue(call.arguments as? String ?? ""))
                } catch {
                    result(FlutterError(code: "external_queue_failed", message: error.localizedDescription, details: nil))
                }
            case "acknowledgeExternalQueue":
                do {
                    let args = call.arguments as? [String: Any]
                    let key = args?["key"] as? String ?? ""
                    let receipts = args?["receipts"] as? [String] ?? []
                    let rejected = Set(args?["rejectedTokens"] as? [String] ?? [])
                    try TrayzeroShared.acknowledge(Set(receipts), in: key, rejectedTokens: rejected)
                    if key == TrayzeroShared.inboxCapturesKey || key == TrayzeroShared.inboxActionsKey {
                        WidgetCenter.shared.reloadTimelines(ofKind: TrayzeroShared.inboxWidgetKind)
                        WidgetCenter.shared.reloadTimelines(ofKind: TrayzeroShared.inboxListWidgetKind)
                    }
                    result(nil)
                } catch {
                    result(FlutterError(code: "external_queue_failed", message: error.localizedDescription, details: nil))
                }
            default:
                result(FlutterMethodNotImplemented)
            }
        }
        registrar.addSceneDelegate(self)
    }

    private static func isCustomSchemeLink(_ url: URL) -> Bool { url.scheme == "cleartray" }

    static func shareURL(from activity: NSUserActivity) -> URL? {
        guard activity.activityType == NSUserActivityTypeBrowsingWeb,
              let url = activity.webpageURL,
              url.scheme?.lowercased() == "https",
              let host = url.host?.lowercased(),
              host == "trayzero.app" || host == "www.trayzero.app",
              url.path == "/s" else { return nil }
        return url
    }

    func deliver(_ link: String) {
        if dartReady, let channel = channel {
            channel.invokeMethod("open", arguments: link)
        } else {
            pending = link
        }
    }

    // MARK: FlutterSceneLifeCycleDelegate

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions?
    ) -> Bool {
        guard let connectionOptions else { return false }
        let customLinks = connectionOptions.urlContexts.map(\.url).filter(Self.isCustomSchemeLink)
        let universalLinks = connectionOptions.userActivities.compactMap(Self.shareURL(from:))
        let links = customLinks + universalLinks
        for url in links { deliver(url.absoluteString) }
        return !links.isEmpty
    }

    func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) -> Bool {
        let links = URLContexts.map(\.url).filter(Self.isCustomSchemeLink)
        links.forEach { deliver($0.absoluteString) }
        return !links.isEmpty
    }

    func scene(_ scene: UIScene, continue userActivity: NSUserActivity) -> Bool {
        guard let url = Self.shareURL(from: userActivity) else { return false }
        deliver(url.absoluteString)
        return true
    }
}
