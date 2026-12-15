// Appended to AppDelegate.swift only inside the isolated test checkout.
import SQLite3
import Sparkle

private enum SparkleSmoke {
  static func run() {
    guard let id = Bundle.main.bundleIdentifier, id.hasPrefix("app.cleartray.sparkletest."),
      NSHomeDirectory().contains("/Containers/\(id)/Data"),
      let raw = Bundle.main.infoDictionary?["SUFeedURL"] as? String,
      let feed = URL(string: raw), feed.host == "127.0.0.1",
      let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String,
      let target = Bundle.main.infoDictionary?["SmokeTarget"] as? String
    else { exit(2) }
    func report(_ event: String, then: @escaping () -> Void = {}) {
      let url = feed.deletingLastPathComponent().appendingPathComponent(event)
      URLSession.shared.dataTask(with: url) { _, _, _ in
        DispatchQueue.main.async { then() }
      }.resume()
    }
    report("started-\(build)")
    let end = Date().addingTimeInterval(90)
    var checking = false
    let sparkle = Bundle(for: SPUUpdater.self)
    let actions = ["Install Update", "Install and Relaunch"].map {
      sparkle.localizedString(forKey: $0, value: $0, table: "Sparkle")
    }
    func button(in view: NSView) -> NSButton? {
      if let b = view as? NSButton, b.isEnabled, !b.isHiddenOrHasHiddenAncestor,
        actions.contains(b.title) { return b }
      for child in view.subviews {
        if let b = button(in: child) { return b }
      }
      return nil
    }
    Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { timer in
      if Date() > end {
        timer.invalidate()
        report("timeout") { NSApp.terminate(nil) }
      } else if checking {
        for window in NSApp.windows where window.isVisible {
          if let view = window.contentView, let b = button(in: view) {
            b.performClick(nil)
            return
          }
        }
      } else if databaseReady(id, seed: build != target) {
        if build == target {
          timer.invalidate()
          report("verified") { NSApp.terminate(nil) }
        } else {
          checking = true
          report("seeded") { AppUpdater.shared.checkNow() }
        }
      }
    }
  }

  // Read only the database the Flutter app created in this new sandbox.
  private static func databaseReady(_ id: String, seed: Bool) -> Bool {
    let support = NSHomeDirectory() + "/Library/Application Support"
    let path = support + "/" + id + "/cleartray.sqlite"
    var db: OpaquePointer?
    defer { sqlite3_close(db) }
    guard sqlite3_open_v2(path, &db, SQLITE_OPEN_READWRITE, nil) == SQLITE_OK else { return false }
    if seed {
      let insert = """
        INSERT OR IGNORE INTO items (id, title, status, created_at, updated_at)
        VALUES ('sparkle-test', 'Verify Sparkle upgrade', 'inbox', 1700000000, 1700000000)
        """
      guard sqlite3_exec(db, insert, nil, nil, nil) == SQLITE_OK else { return false }
    }
    var statement: OpaquePointer?
    defer { sqlite3_finalize(statement) }
    let select = """
      SELECT 1 FROM items WHERE id='sparkle-test' AND title='Verify Sparkle upgrade'
      AND status='inbox' AND created_at=1700000000
      """
    return sqlite3_prepare_v2(db, select, -1, &statement, nil) == SQLITE_OK
      && sqlite3_step(statement) == SQLITE_ROW
  }
}
