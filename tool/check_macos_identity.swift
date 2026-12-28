// Run with DesktopIdentity.swift and WidgetStore.swift, outside any application or user sandbox.
import Foundation

@main
struct IdentityChecks {
  static func main() throws {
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
    precondition(DesktopIdentity.app(for: "\(production).widgets") == production)
    precondition(DesktopIdentity.app(for: production) == production)
    try checkWidgetStore()
    print("macOS identity checks passed")
  }

  /// In a folder of its own, never the app group.
  static func checkWidgetStore() throws {
    let folder = FileManager.default.temporaryDirectory
      .appendingPathComponent("trayzero-widgets-\(UUID().uuidString)", isDirectory: true)
    defer { try? FileManager.default.removeItem(at: folder) }
    let store = WidgetStore(folder: folder)
    precondition(store.read(.nextActions) == nil)
    let json = #"{"v":1,"count":12,"items":[{"id":"a","title":"Call Ada"}]}"#
    try store.write(json, to: .nextActions)
    precondition(store.read(.nextActions)?.count == 12)
    precondition(store.read(.nextActions)?.items.first?.title == "Call Ada")
    precondition(store.read(.inbox) == nil)

    let before = try store.completions()
    precondition(before.isEmpty)
    try store.complete("a", at: Date(timeIntervalSince1970: 1))
    try store.complete("a")
    try store.complete("b")
    let queue = try store.completions()
    precondition(queue.map(\.id) == ["a", "b"] && queue[0].at == 1000)
    try store.acknowledge([queue[0].receipt])
    let unapplied = try store.completions()
    precondition(unapplied == [queue[1]])

    // Ticks from several widgets at once are all kept.
    DispatchQueue.concurrentPerform(iterations: 40) { try? store.complete("many-\($0)") }
    let all = try store.completions()
    precondition(all.count == 41)
  }
}
