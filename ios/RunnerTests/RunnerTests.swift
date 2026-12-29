import EventKit
import Flutter
import UIKit
import XCTest
import receive_sharing_intent
@testable import Runner

class RunnerTests: XCTestCase {

  func testUniversalShareActivityPreservesTheFragment() {
    let activity = NSUserActivity(activityType: NSUserActivityTypeBrowsingWeb)
    for host in ["trayzero.app", "www.trayzero.app"] {
      let url = "https://\(host)/s#v1.a_b-c"
      activity.webpageURL = URL(string: url)
      XCTAssertEqual(LaunchLinkRelay.shareURL(from: activity)?.absoluteString, url)
    }
    for url in ["http://trayzero.app/s", "https://example.com/s", "https://trayzero.app/settings"] {
      activity.webpageURL = URL(string: url)
      XCTAssertNil(LaunchLinkRelay.shareURL(from: activity))
    }
    let handoff = NSUserActivity(activityType: "app.cleartray.handoff")
    handoff.webpageURL = URL(string: "https://trayzero.app/s#v1.a_b-c")
    XCTAssertNil(LaunchLinkRelay.shareURL(from: handoff))
  }

  func testShareComposerDoesNotRepeatPrefilledPlainText() {
    let shared = "Read this 👩🏽‍💻\n\nSecond line 日本語"
    XCTAssertEqual(
      TrayzeroShared.composeSharedText(composer: shared, attachments: [(shared, true)]),
      shared
    )
  }

  func testShareComposerKeepsDistinctCommentsAndOriginalAttachments() {
    let shared = "Read this 👩🏽‍💻\n\nSecond line 日本語"
    let url = "https://example.test/?query=one#fragment"
    XCTAssertEqual(
      TrayzeroShared.composeSharedText(composer: "Read this later", attachments: [(shared, true), (url, false)]),
      "Read this later\n\n" + shared + "\n\n" + url
    )
  }

  func testShareQueueKeepsEachPostUntilItsOwnAcknowledgment() throws {
    let key = TrayzeroShared.sharedTextKey
    let marker = UUID().uuidString
    let first = "Read this 👩🏽‍💻\n\nhttps://example.com/?share=" + marker
    let second = "https://example.com/next?share=" + marker
    func testEntries() throws -> [[String: Any]] {
      try TrayzeroShared.readQueue(key).filter { ($0["text"] as? String)?.hasSuffix(marker) == true }
    }
    defer {
      if let entries = try? testEntries() {
        try? TrayzeroShared.acknowledge(Set(entries.compactMap { $0["receipt"] as? String }), in: key)
      }
    }

    XCTAssertTrue(TrayzeroShared.enqueueSharedText("  " + first + "\n"))
    XCTAssertTrue(TrayzeroShared.enqueueSharedText(second))
    let entries = try testEntries()
    XCTAssertEqual(entries.compactMap { $0["text"] as? String }, [first, second])
    let receipts = entries.compactMap { $0["receipt"] as? String }
    XCTAssertEqual(Set(receipts).count, 2)
    try TrayzeroShared.acknowledge([try XCTUnwrap(receipts.first)], in: key)
    XCTAssertEqual(try testEntries().compactMap { $0["text"] as? String }, [second])
  }

  func testSharingURLIsRegisteredAndDeliveredOnColdAndWarmLaunch() throws {
    let schemes = (Bundle.main.object(forInfoDictionaryKey: "CFBundleURLTypes") as! [[String: Any]])
      .flatMap { $0["CFBundleURLSchemes"] as? [String] ?? [] }
    let bundleID = try XCTUnwrap(Bundle.main.bundleIdentifier)
    XCTAssertEqual(TrayzeroShared.appGroupId, "group.\(bundleID)")
    XCTAssertTrue(schemes.contains("ShareMedia-\(bundleID)"))
    let defaults = UserDefaults(suiteName: TrayzeroShared.appGroupId)!
    let old = defaults.object(forKey: "ShareKey")
    let plugin = SwiftReceiveSharingIntentPlugin.instance
    defer {
      defaults.set(old, forKey: "ShareKey")
      _ = plugin.onCancel(withArguments: nil)
      plugin.handle(FlutterMethodCall(methodName: "reset", arguments: nil)) { _ in }
    }
    let url = URL(string: "ShareMedia-\(bundleID)://dataUrl=ShareKey")!
    defaults.set(try JSONSerialization.data(withJSONObject: [["path": "cold-share", "type": "text"]]),
                 forKey: "ShareKey")
    XCTAssertTrue(SceneDelegate.handleShareURL(url, initial: true))
    var initial: String?
    plugin.handle(FlutterMethodCall(methodName: "getInitialMedia", arguments: nil)) {
      initial = $0 as? String
    }
    XCTAssertTrue(try XCTUnwrap(initial).contains("cold-share"))
    var received: String?
    _ = plugin.onListen(withArguments: nil) { received = $0 as? String }
    defaults.set(try JSONSerialization.data(withJSONObject: [["path": "warm-share", "type": "text"]]),
                 forKey: "ShareKey")
    XCTAssertTrue(SceneDelegate.handleShareURL(url, initial: false))
    XCTAssertTrue(try XCTUnwrap(received).contains("warm-share"))
    XCTAssertFalse(SceneDelegate.handleShareURL(URL(string: "cleartray://inbox")!, initial: false))
  }

  func testFolderBackupsRetainOnlyOwnHistoryAndKeepLatestSnapshot() throws {
    let files = FileManager.default
    let root = files.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try files.createDirectory(at: root, withIntermediateDirectories: true)
    defer { try? files.removeItem(at: root) }
    let unrelated = root.appendingPathComponent("personal.json")
    try Data("personal".utf8).write(to: unrelated)
    let otherDevice = root.appendingPathComponent(
      "trayzero-auto-ffffffffffffffffffffffffffffffff-20260101T000000000Z-aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa.json")
    try Data("other device".utf8).write(to: otherDevice)
    let id = "0123456789abcdef0123456789abcdef"
    for i in 0..<12 {
      XCTAssertTrue(try FolderBackupStorage.publish(in: root,
        contents: "{\"version\":6,\"iteration\":\(i)}", installationId: id))
    }
    let all = try files.contentsOfDirectory(at: root, includingPropertiesForKeys: nil)
    let snapshots = all.filter { $0.lastPathComponent.hasPrefix("trayzero-auto-\(id)-") }
    XCTAssertEqual(snapshots.count, 10)
    XCTAssertEqual(all.count, 12)
    XCTAssertEqual(try String(contentsOf: unrelated, encoding: .utf8), "personal")
    XCTAssertEqual(try String(contentsOf: otherDevice, encoding: .utf8), "other device")
    let decoded = try snapshots.map {
      try JSONSerialization.jsonObject(with: Data(contentsOf: $0)) as! [String: Int]
    }
    XCTAssertTrue(decoded.contains { $0["iteration"] == 11 })
    XCTAssertFalse(all.contains { $0.lastPathComponent.contains("partial") })
    XCTAssertThrowsError(try FolderBackupStorage.publish(
      in: root.appendingPathComponent("missing"), contents: "{}", installationId: id))
    XCTAssertEqual(try files.contentsOfDirectory(atPath: root.path).count, 12)
  }

  func testFolderBackupListsAndReadsOnlyTrayzeroSnapshots() throws {
    let files = FileManager.default
    let root = files.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try files.createDirectory(at: root, withIntermediateDirectories: true)
    defer { try? files.removeItem(at: root) }
    try Data("personal".utf8).write(to: root.appendingPathComponent("personal.json"))
    try Data("{}".utf8).write(to: root.appendingPathComponent(".trayzero-auto-x.json.partial"))
    try Data("{\"version\":6}".utf8).write(to: root.appendingPathComponent("trayzero-backup-2026-10-16T12-34-56.json"))
    XCTAssertTrue(try FolderBackupStorage.publish(in: root, contents: "{\"version\":6,\"n\":1}",
      installationId: "0123456789abcdef0123456789abcdef"))
    let listed = try FolderBackupStorage.list(in: root)
    XCTAssertEqual(listed.count, 2)
    let names = listed.map { $0["name"] as! String }
    XCTAssertTrue(names.contains("trayzero-backup-2026-10-16T12-34-56.json"))
    XCTAssertEqual(try FolderBackupStorage.read(in: root, name: "trayzero-backup-2026-10-16T12-34-56.json"),
                   "{\"version\":6}")
    XCTAssertThrowsError(try FolderBackupStorage.read(in: root, name: "personal.json"))
    XCTAssertThrowsError(try FolderBackupStorage.read(in: root, name: "../trayzero-backup-x.json"))
  }

  func testSyncFolderRejectsPathsThatCouldLeaveTheFolder() throws {
    XCTAssertEqual(try SyncFolderStorage.segments(of: "", allowRoot: true), [])
    XCTAssertEqual(try SyncFolderStorage.segments(of: "ops/dev-1/0001.bin", allowRoot: false),
                   ["ops", "dev-1", "0001.bin"])
    for bad in ["", "/a", "a/", "a//b", "..", "a/../b", ".hidden", "a/.b", "a b", "a\\b", "-x"] {
      XCTAssertThrowsError(try SyncFolderStorage.segments(of: bad, allowRoot: false), bad)
    }
    let error = SyncFolderStorage.flutterError(SyncFolderError.path)
    XCTAssertEqual(error.code, "path")
    XCTAssertEqual(SyncFolderStorage.flutterError(SyncFolderError.unavailable).code, "unavailable")
    XCTAssertEqual(SyncFolderStorage.flutterError(CocoaError(.fileWriteUnknown)).code, "io")
  }

  func testSyncFolderWritesReadsListsAndDeletes() throws {
    let files = FileManager.default
    let root = files.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try files.createDirectory(at: root, withIntermediateDirectories: true)
    defer { try? files.removeItem(at: root) }

    XCTAssertEqual(try SyncFolderStorage.list(in: root, folder: "missing"), [])
    XCTAssertNil(try SyncFolderStorage.read(in: root, path: "ops/a.bin"))
    try SyncFolderStorage.write(in: root, path: "ops/dev/a.bin", data: Data([1, 2, 3]))
    XCTAssertEqual(try SyncFolderStorage.read(in: root, path: "ops/dev/a.bin"), Data([1, 2, 3]))
    try SyncFolderStorage.write(in: root, path: "ops/dev/a.bin", data: Data([9]))
    XCTAssertEqual(try SyncFolderStorage.read(in: root, path: "ops/dev/a.bin"), Data([9]))
    XCTAssertEqual(try files.contentsOfDirectory(atPath: root.appendingPathComponent("ops/dev").path),
                   ["a.bin"])

    try Data().write(to: root.appendingPathComponent(".DS_Store"))
    try Data().write(to: root.appendingPathComponent(".evicted.bin.icloud"))
    XCTAssertEqual(try SyncFolderStorage.list(in: root, folder: ""), ["evicted.bin", "ops"])
    XCTAssertEqual(try SyncFolderStorage.list(in: root, folder: "ops"), ["dev"])
    XCTAssertThrowsError(try SyncFolderStorage.list(in: root, folder: "../x"))
    XCTAssertEqual(SyncFolderStorage.realName(of: ".a.json.icloud"), "a.json")
    XCTAssertNil(SyncFolderStorage.realName(of: ".partial"))
    XCTAssertNil(SyncFolderStorage.realName(of: ".icloud"))

    try SyncFolderStorage.delete(in: root, path: "ops/dev/a.bin")
    XCTAssertNil(try SyncFolderStorage.read(in: root, path: "ops/dev/a.bin"))
    try SyncFolderStorage.delete(in: root, path: "ops/dev/a.bin")
    try SyncFolderStorage.delete(in: root, path: "evicted.bin")
    XCTAssertEqual(try SyncFolderStorage.list(in: root, folder: ""), ["ops"])
  }

  func testAppleRemindersDatesKeepDateOnlyAndTimedMidnightDistinct() {
    let zone = TimeZone(secondsFromGMT: 8 * 3600)!
    var allDay = DateComponents()
    allDay.calendar = Calendar(identifier: .gregorian)
    allDay.timeZone = zone
    allDay.year = 2026
    allDay.month = 11
    allDay.day = 5
    XCTAssertEqual(AppleRemindersSnapshot.dateText(allDay), "2026-11-05")
    var timed = allDay
    timed.hour = 0
    timed.minute = 0
    XCTAssertEqual(AppleRemindersSnapshot.dateText(timed), "2026-11-04T16:00:00Z")
    XCTAssertNil(AppleRemindersSnapshot.dateText(nil))
  }

  func testAppleRemindersSnapshotIncludesSourceFieldsWithoutSaving() {
    let store = EKEventStore()
    let reminder = EKReminder(eventStore: store)
    reminder.calendar = EKCalendar(for: .reminder, eventStore: store)
    reminder.title = "Call Mum 日本語"
    reminder.notes = "Bring photos"
    reminder.url = URL(string: "https://example.com")
    reminder.priority = 1
    reminder.addAlarm(EKAlarm(relativeOffset: -600))
    reminder.dueDateComponents = DateComponents(year: 2026, month: 11, day: 5)
    reminder.addRecurrenceRule(EKRecurrenceRule(recurrenceWith: .weekly, interval: 2, end: nil))
    let snapshot = AppleRemindersSnapshot.encode(reminder)
    XCTAssertEqual(snapshot["title"] as? String, "Call Mum 日本語")
    XCTAssertEqual(snapshot["notes"] as? String, "Bring photos")
    XCTAssertEqual(snapshot["url"] as? String, "https://example.com")
    XCTAssertEqual(snapshot["due"] as? String, "2026-11-05")
    XCTAssertEqual(snapshot["dueIsDateOnly"] as? Bool, true)
    XCTAssertEqual(snapshot["hasAlarms"] as? Bool, true)
    XCTAssertEqual(snapshot["priority"] as? Int, 1)
    XCTAssertEqual(snapshot["completed"] as? Bool, false)
    let rules = snapshot["recurrenceRules"] as? [String]
    XCTAssertEqual(rules?.count, 1)
    XCTAssertTrue(rules?.first?.hasPrefix("FREQ=WEEKLY;INTERVAL=2") == true)
    XCTAssertFalse(reminder.isCompleted)
    XCTAssertTrue(reminder.hasChanges) // No writes to the source store.
  }

  func testAppleReminderComplexRecurrenceRetainsEveryQualifier() {
    let rule = EKRecurrenceRule(recurrenceWith: .monthly, interval: 2,
      daysOfTheWeek: [EKRecurrenceDayOfWeek(.tuesday, weekNumber: 2)],
      daysOfTheMonth: nil, monthsOfTheYear: nil, weeksOfTheYear: nil,
      daysOfTheYear: nil, setPositions: [1, -1], end: EKRecurrenceEnd(occurrenceCount: 10))
    let text = AppleRemindersSnapshot.recurrenceText(rule)
    XCTAssertTrue(text.contains("FREQ=MONTHLY;INTERVAL=2"))
    XCTAssertTrue(text.contains("BYDAY=2TU"))
    XCTAssertTrue(text.contains("BYSETPOS=1,-1"))
    XCTAssertTrue(text.contains("COUNT=10"))
  }

  func testAppleRemindersEmptySelectionNeverReadsAllLists() {
    let plugin = AppleRemindersPlugin()
    var replies = 0
    let invalidArguments: [Any] = [["listIds": [String]()], ["listIds": "wrong type"], [:]]
    for arguments in invalidArguments {
      plugin.handle(FlutterMethodCall(methodName: "readReminders", arguments: arguments)) { response in
        replies += 1
        XCTAssertEqual((response as? FlutterError)?.code, "lists_changed")
      }
    }
    XCTAssertEqual(replies, 3)
  }

  func testDeniedReminderPermissionWithAnErrorStillOffersSettingsRecovery() {
    let error = NSError(domain: EKErrorDomain, code: 29)
    XCTAssertEqual(AppleRemindersPlugin.accessFailureCode(status: .denied, error: error),
      "permission_denied")
    XCTAssertEqual(AppleRemindersPlugin.accessFailureCode(status: .restricted, error: error),
      "permission_denied")
    XCTAssertEqual(AppleRemindersPlugin.accessFailureCode(status: .notDetermined, error: error),
      "read_failed")
    XCTAssertEqual(AppleRemindersPlugin.accessFailureCode(status: .denied, error: nil),
      "permission_denied")
  }

}
