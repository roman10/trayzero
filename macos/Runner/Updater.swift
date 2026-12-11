import Cocoa
import FlutterMacOS
import Security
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

  private static let teamIdentifier = "368WCFCZ65"
  private static let releasesURL = URL(string: "https://github.com/roman10/trayzero/releases")!

  /// Whether this copy is signed by the Trayzero team, as release builds
  /// are. A build made from the public source is ad-hoc signed: updating it
  /// to the official build would open that build's data under a different
  /// signature, which hangs at launch, so it never runs Sparkle.
  static let isTeamSigned: Bool = {
    var code: SecCode?
    guard SecCodeCopySelf([], &code) == errSecSuccess, let code = code else { return false }
    var staticCode: SecStaticCode?
    guard SecCodeCopyStaticCode(code, [], &staticCode) == errSecSuccess,
      let staticCode = staticCode
    else { return false }
    var info: CFDictionary?
    guard
      SecCodeCopySigningInformation(
        staticCode, SecCSFlags(rawValue: kSecCSSigningInformation), &info) == errSecSuccess,
      let dict = info as? [String: Any]
    else { return false }
    return dict[kSecCodeInfoTeamIdentifier as String] as? String == teamIdentifier
  }()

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
        result(AppUpdater.isTeamSigned && self.updater.automaticallyChecksForUpdates)
      case "setAutomaticChecks":
        guard let on = call.arguments as? Bool else {
          result(FlutterError(code: "bad_args", message: "Expected a bool", details: nil))
          return
        }
        if AppUpdater.isTeamSigned {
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
  /// background launch, nor in a build not signed by the team; safe to call
  /// more than once.
  func start() {
    guard !started, AppUpdater.isTeamSigned, !AssistantHost.shared.isInBackgroundMode
    else { return }
    started = true
    controller.startUpdater()
  }

  /// Check for Updates…: shows Sparkle's window with the result.
  func checkNow() {
    guard AppUpdater.isTeamSigned else {
      NSWorkspace.shared.open(AppUpdater.releasesURL)
      return
    }
    start()
    guard started else { return }
    NSApp.activate(ignoringOtherApps: true)
    controller.checkForUpdates(nil)
  }

  // MARK: - SPUUpdaterDelegate

  #if DEBUG
    /// Debug builds are not signed like releases and never update over
    /// themselves in the background; Check for Updates… still works.
    func updater(_ updater: SPUUpdater, mayPerform updateCheck: SPUUpdateCheck) throws {
      if updateCheck == .updatesInBackground {
        throw NSError(
          domain: "app.trayzero.updates", code: 1,
          userInfo: [NSLocalizedDescriptionKey: "Debug builds do not check in the background"])
      }
    }
  #endif
}
