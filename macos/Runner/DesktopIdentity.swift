import Foundation

/// The sandbox, MCP endpoint and update feed must agree on which copy owns the data.
enum DesktopIdentity {
  static let production = "app.cleartray.mac"
  static let team = "368WCFCZ65"

  static func group(for id: String) -> String {
    id == production ? "\(team).app.cleartray.assistants" : "\(team).\(id)"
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
