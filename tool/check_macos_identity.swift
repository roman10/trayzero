// Run with DesktopIdentity.swift, outside any application or user sandbox.
import Foundation

@main
struct IdentityChecks {
  static func main() {
    let feed = "https://trayzero.app/updates/appcast.xml"
    let team = "368WCFCZ65"
    let production = "app.cleartray.mac"
    let smoke = "app.cleartray.sparkletest.123"
    let local = "http://127.0.0.1:9010/123/appcast.xml"
    precondition(DesktopIdentity.canUpdate(id: production, team: team, feed: feed))
    precondition(!DesktopIdentity.canUpdate(id: production, team: nil, feed: feed))
    precondition(!DesktopIdentity.canUpdate(id: production, team: team, feed: local))
    precondition(DesktopIdentity.canUpdate(id: smoke, team: team, feed: local))
    precondition(!DesktopIdentity.canUpdate(id: smoke, team: team, feed: feed))
    precondition(DesktopIdentity.group(for: production) == "\(team).app.cleartray.assistants")
    for id in ["app.cleartray.mac.dev", "app.cleartray.mac.qa", "app.cleartray.mac.assist1"] {
      precondition(!DesktopIdentity.canUpdate(id: id, team: team, feed: feed))
      precondition(!DesktopIdentity.canUpdate(id: id, team: team, feed: local))
      precondition(DesktopIdentity.group(for: id) == "\(team).\(id)")
    }
    print("macOS identity checks passed")
  }
}
