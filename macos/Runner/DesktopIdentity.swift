import Foundation
import Security

/// The sandbox, MCP endpoint and update feed must agree on which copy owns the data.
enum DesktopIdentity {
  static let production = "app.cleartray.mac"
  static let team = "368WCFCZ65"

  static func group(for id: String) -> String {
    id == production ? "\(team).app.cleartray.assistants" : "\(team).\(id)"
  }

  /// The widget extension's bundle ID is the app's plus this.
  static let widgetSuffix = ".widgets"

  /// The app that owns this process: the app itself, or the one a widget
  /// extension is embedded in.
  static func app(for id: String) -> String {
    id.hasSuffix(widgetSuffix) ? String(id.dropLast(widgetSuffix.count)) : id
  }

  /// The team identifier in this process's code signature; nil when ad-hoc.
  static func signingTeam() -> String? {
    var code: SecCode?
    guard SecCodeCopySelf([], &code) == errSecSuccess, let code = code else { return nil }
    var staticCode: SecStaticCode?
    guard SecCodeCopyStaticCode(code, [], &staticCode) == errSecSuccess,
      let staticCode = staticCode
    else { return nil }
    var info: CFDictionary?
    guard
      SecCodeCopySigningInformation(
        staticCode, SecCSFlags(rawValue: kSecCSSigningInformation), &info) == errSecSuccess,
      let dict = info as? [String: Any]
    else { return nil }
    return dict[kSecCodeInfoTeamIdentifier as String] as? String
  }

  static func canUpdate(id: String?, team: String?, feed: String?) -> Bool {
    guard team == Self.team, let id = id, let feed = feed else { return false }
    if id == production { return feed == "https://trayzero.app/updates/appcast.xml" }
    // Only tool/sparkle_e2e.py uses a local test feed with its own throwaway key.
    guard id.hasPrefix("app.cleartray.sparkletest."), let url = URL(string: feed) else {
      return false
    }
    return url.scheme == "http" && url.host == "127.0.0.1"
  }
}
