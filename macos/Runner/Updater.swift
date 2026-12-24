import Cocoa
import FlutterMacOS
import Sparkle

/// In-app updates on macOS with Sparkle 2 (ADR 0026).
///
/// The feed, its public key and the daily schedule are in Info.plist.
/// Sparkle keeps the "check automatically" choice in the app's defaults.
///
/// A background launch for an AI assistant (ADR 0023) never starts the
/// updater, so it cannot show Sparkle's windows while no window of ours is
/// open: [AssistantHost] starts it when the person opens the window.
///
/// Flutter talks to it over `app.trayzero/updates`:
/// - `getAutomaticChecks` → Bool
/// - `setAutomaticChecks(Bool)`
/// - `checkNow` — a check the person asked for, with Sparkle's own UI
/// - `canCheck` → Bool
final class AppUpdater: NSObject, SPUUpdaterDelegate {
  static let shared = AppUpdater()

  private var channel: FlutterMethodChannel?

  private lazy var controller = SPUStandardUpdaterController(
    startingUpdater: false, updaterDelegate: self, userDriverDelegate: nil)

  private var updater: SPUUpdater { controller.updater }
  private var started = false

  private static let releasesURL = URL(string: "https://github.com/roman10/trayzero/releases")!

  private static let canUpdate = DesktopIdentity.canUpdate(
    id: Bundle.main.bundleIdentifier, team: AssistantHost.signingTeam(),
    feed: Bundle.main.object(forInfoDictionaryKey: "SUFeedURL") as? String)

  private override init() {}

  func attach(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "app.trayzero/updates", binaryMessenger: messenger)
    channel.setMethodCallHandler { [weak self] call, result in
      guard let self = self else {
        result(nil)
        return
      }
      switch call.method {
      case "getAutomaticChecks":
        result(AppUpdater.canUpdate && self.updater.automaticallyChecksForUpdates)
      case "setAutomaticChecks":
        guard let on = call.arguments as? Bool else {
          result(FlutterError(code: "bad_args", message: "Expected a bool", details: nil))
          return
        }
        if AppUpdater.canUpdate {
          self.updater.automaticallyChecksForUpdates = on
        }
        result(nil)
      case "checkNow":
        self.checkNow()
        result(nil)
      case "canCheck":
        result(self.started && self.updater.canCheckForUpdates)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
    self.channel = channel
  }

  /// Starts the updater, and with it the scheduled checks. Not during a
  /// background launch, nor outside the signed update channel; safe to call
  /// more than once.
  func start() {
    guard !started, AppUpdater.canUpdate, !AssistantHost.shared.isInBackgroundMode
    else { return }
    started = true
    controller.startUpdater()
  }

  /// Check for Updates…: shows Sparkle's window with the result.
  func checkNow() {
    guard AppUpdater.canUpdate else {
      NSWorkspace.shared.open(AppUpdater.releasesURL)
      return
    }
    start()
    guard started else { return }
    NSApp.activate(ignoringOtherApps: true)
    controller.checkForUpdates(nil)
  }
}
