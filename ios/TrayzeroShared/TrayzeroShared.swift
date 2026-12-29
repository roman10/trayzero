import Darwin
import Foundation

/// App Group storage shared by Runner, App Intents, and the extensions
/// (ADR 0009). Widget snapshots and launch links use App Group preferences.
/// Pending actions use files in the same App Group.
enum TrayzeroShared {
    /// Dev and QA builds have their own App Group (Flutter/Identity.xcconfig).
    static let appGroupId =
        Bundle.main.object(forInfoDictionaryKey: "AppGroupId") as? String ?? "group.app.cleartray"

    static let todaySnapshotKey = "today_snapshot"
    static let todayCompletionsKey = "today_completions"
    static let inboxWidgetKind = "CleartrayInboxWidget"
    static let inboxListWidgetKind = "TrayzeroInboxListWidget"
    static let inboxSnapshotKey = "inbox_snapshot"
    static let inboxActionsKey = "inbox_actions"
    static let inboxUndoWindow: TimeInterval = 30
    static let inboxCapturesKey = "inbox_captures"
    static let sharedTextKey = "shared_text_captures"
    static let pendingLaunchKey = "pending_launch_url"

    static var defaults: UserDefaults? { UserDefaults(suiteName: appGroupId) }

    /// Appearance › Widget text, written by the app through home_widget
    /// (`HomeWidgetBridgeImpl.widgetTextKey`). Missing or unknown is Standard.
    static let widgetTextKey = "widget_text"
    static var compactWidgetText: Bool { defaults?.string(forKey: widgetTextKey) == "compact" }

    static func readQueue(_ key: String) throws -> [[String: Any]] {
        try withQueueLock(key) { url in try loadQueue(key, at: url) }
    }

    static func composeSharedText(composer: String, attachments: [(text: String, isPlainText: Bool)]) -> String {
        let trimmedComposer = composer.trimmingCharacters(in: .whitespacesAndNewlines)
        // iOS can prefill the composer with the same text supplied by a provider.
        let composerMatchesAttachment = attachments.contains {
            $0.isPlainText && $0.text.trimmingCharacters(in: .whitespacesAndNewlines) == trimmedComposer
        }
        let parts = (composerMatchesAttachment ? [] : [composer]) + attachments.map { $0.text }
        return parts.filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
            .joined(separator: "\n\n")
    }

    static func enqueueSharedText(_ text: String) -> Bool {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return true }
        return append(["text": trimmed], to: sharedTextKey)
    }

    @discardableResult
    static func append(_ entry: [String: Any], to key: String) -> Bool {
        do {
            try withQueueLock(key) { url in
                var queue = try loadQueue(key, at: url)
                if key == todayCompletionsKey, let id = entry["id"] as? String,
                   queue.contains(where: { $0["id"] as? String == id }) {
                    return
                }
                var pending = entry
                pending["receipt"] = UUID().uuidString
                queue.append(pending)
                try saveQueue(queue, at: url)
            }
            return true
        } catch {
            NSLog("Trayzero external queue: could not save %@", key)
            return false
        }
    }

    /// The completion itself and its visual Undo state share the same file lock.
    /// Acknowledgment retires the command without cutting short the Undo window.
    static func queueInboxCompletion(id: String, position: Int) throws {
        try withQueueLock(inboxActionsKey) { url in
            var entries = pruneInboxFeedback(try loadQueue(inboxActionsKey, at: url))
            guard !entries.contains(where: { $0["id"] as? String == id }),
                  let snapshot = inboxSnapshot,
                  let item = snapshot.items.first(where: { $0.id == id }) else { return }
            let token = UUID().uuidString
            entries.append(["id": id, "title": item.title, "index": position,
                            "action": "complete", "token": token, "receipt": token, "at": nowMillis])
            try saveQueue(entries, at: url)
        }
    }

    static func queueInboxUndo(id: String, token: String) throws {
        try withQueueLock(inboxActionsKey) { url in
            var entries = try loadQueue(inboxActionsKey, at: url)
            let matching = entries.filter { $0["token"] as? String == token && $0["id"] as? String == id }
            // Honor even a late tap on a still-visible Undo button. WidgetKit can
            // display an old timeline until the next update.
            guard matching.contains(where: { $0["action"] as? String == "complete" }),
                  !matching.contains(where: { $0["action"] as? String == "undo" }) else { return }
            entries.append(["id": id, "token": token, "receipt": UUID().uuidString, "action": "undo", "at": nowMillis])
            try saveQueue(entries, at: url)
        }
    }

    struct InboxSnapshot: Decodable {
        struct Row: Decodable {
            let id: String
            let title: String
        }
        let v: Int
        let count: Int
        let items: [Row]
    }

    static var inboxSnapshot: InboxSnapshot? {
        guard let raw = defaults?.string(forKey: inboxSnapshotKey),
              let snapshot = try? JSONDecoder().decode(InboxSnapshot.self, from: Data(raw.utf8)),
              snapshot.v == 1 else { return nil }
        return snapshot
    }

    private static func pruneInboxFeedback(_ entries: [[String: Any]]) -> [[String: Any]] {
        // A queued Undo keeps its original position/title until the app acknowledges it.
        let restoring = Set(entries.filter { $0["action"] as? String == "undo" }.compactMap { $0["token"] as? String })
        let cutoff = nowMillis - Int64(inboxUndoWindow * 1000)
        return entries.filter { entry in
            guard let at = entry["acknowledgedAt"] as? NSNumber, let token = entry["token"] as? String else { return true }
            return restoring.contains(token) || at.int64Value > cutoff
        }
    }

    static func encodedQueue(_ key: String) throws -> String {
        try withQueueLock(key) { url in
            let entries = try loadQueue(key, at: url)
            let pending = key == inboxActionsKey ? entries.filter { $0["acknowledgedAt"] == nil } : entries
            let data = try JSONSerialization.data(withJSONObject: pending)
            return String(decoding: data, as: UTF8.self)
        }
    }

    static func acknowledge(_ receipts: Set<String>, in key: String, rejectedTokens: Set<String> = []) throws {
        try withQueueLock(key) { url in
            let queue = try loadQueue(key, at: url)
            if key == inboxActionsKey {
                let undone = Set(queue.compactMap { entry -> String? in
                    guard entry["action"] as? String == "undo", let receipt = entry["receipt"] as? String,
                          receipts.contains(receipt) else { return nil }
                    return entry["token"] as? String
                })
                let retained = queue.compactMap { entry -> [String: Any]? in
                    if let token = entry["token"] as? String {
                        if undone.contains(token) { return nil }
                        if rejectedTokens.contains(token), entry["action"] as? String == "complete" { return nil }
                    }
                    if let receipt = entry["receipt"] as? String, receipts.contains(receipt) {
                        var marked = entry
                        marked["acknowledgedAt"] = entry["acknowledgedAt"] ?? nowMillis
                        return marked
                    }
                    return entry
                }
                try saveQueue(pruneInboxFeedback(retained), at: url)
                return
            }
            let remaining = queue.filter { entry in
                guard let receipt = entry["receipt"] as? String else { return true }
                return !receipts.contains(receipt)
            }
            if remaining.count != queue.count {
                try saveQueue(remaining, at: url)
            }
        }
    }

    /// Preferences are cached per process. Coordinate the extension and app
    /// with a separate lock file and atomically replace the queue under it.
    private static func withQueueLock<T>(_ key: String, _ body: (URL) throws -> T) throws -> T {
        guard [todayCompletionsKey, inboxCapturesKey, inboxActionsKey, sharedTextKey].contains(key) else {
            throw CocoaError(.fileReadInvalidFileName)
        }
        let files = FileManager.default
        guard let group = files.containerURL(forSecurityApplicationGroupIdentifier: appGroupId) else {
            throw CocoaError(.fileNoSuchFile)
        }
        let folder = group.appendingPathComponent("external-queue", isDirectory: true)
        try files.createDirectory(at: folder, withIntermediateDirectories: true)
        let lockURL = folder.appendingPathComponent("\(key).lock")
        let fd = Darwin.open(lockURL.path, O_CREAT | O_RDWR, S_IRUSR | S_IWUSR)
        guard fd >= 0 else { throw NSError(domain: NSPOSIXErrorDomain, code: Int(errno)) }
        defer { close(fd) }
        guard flock(fd, LOCK_EX) == 0 else {
            throw NSError(domain: NSPOSIXErrorDomain, code: Int(errno))
        }
        return try body(folder.appendingPathComponent("\(key).json"))
    }

    private static func loadQueue(_ key: String, at url: URL) throws -> [[String: Any]] {
        if FileManager.default.fileExists(atPath: url.path) {
            let data = try Data(contentsOf: url)
            guard let queue = try JSONSerialization.jsonObject(with: data) as? [[String: Any]] else {
                throw CocoaError(.fileReadCorruptFile)
            }
            return queue
        }
        guard let raw = defaults?.string(forKey: key),
              let data = raw.data(using: .utf8),
              let legacy = (try? JSONSerialization.jsonObject(with: data)) as? [Any] else {
            return []
        }
        let migrated = legacy.compactMap { entry -> [String: Any]? in
            guard var values = entry as? [String: Any] else { return nil }
            values["receipt"] = UUID().uuidString
            return values
        }
        // Once this file exists the legacy array is never read again, even if
        // the last entry is acknowledged or the app exits during migration.
        try saveQueue(migrated, at: url)
        defaults?.removeObject(forKey: key)
        return migrated
    }

    private static func saveQueue(_ queue: [[String: Any]], at url: URL) throws {
        let data = try JSONSerialization.data(withJSONObject: queue)
        try data.write(to: url, options: .atomic)
    }

    static var nowMillis: Int64 { Int64(Date().timeIntervalSince1970 * 1000) }

    /// Asks the app to open [link]. The intent may run in the app or in the
    /// widget extension (the Control Center control), so the link goes
    /// through the App Group; the app picks it up via `LaunchLinkRelay`.
    static func requestLaunch(_ link: String) {
        defaults?.set(link, forKey: pendingLaunchKey)
        NotificationCenter.default.post(name: .trayzeroLaunchRequested, object: nil)
    }

    static func takePendingLaunch() -> String? {
        guard let link = defaults?.string(forKey: pendingLaunchKey) else { return nil }
        defaults?.removeObject(forKey: pendingLaunchKey)
        return link
    }
}

extension Notification.Name {
    /// Posted in-process after `TrayzeroShared.requestLaunch`.
    static let trayzeroLaunchRequested = Notification.Name("app.cleartray.launchRequested")
    /// Posted in-process after an intent queued work for the app to drain.
    static let trayzeroQueueChanged = Notification.Name("app.cleartray.queueChanged")
}
