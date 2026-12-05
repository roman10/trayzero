import AppIntents
import SwiftUI
import WidgetKit

private struct InboxListRow: Identifiable {
    let id: String
    let title: String
    var token: String?
    var undoPending = false
}

private struct InboxListEntry: TimelineEntry {
    let date: Date
    let count: Int
    let captured: Int?
    let rows: [InboxListRow]
    var hasSnapshot = true
    var isPreview = false
    /// Appearance › Widget text is Compact: smaller text and shorter rows.
    var compact = TrayzeroShared.compactWidgetText
}

private struct InboxListProvider: TimelineProvider {
    func placeholder(in context: Context) -> InboxListEntry {
        let titles = [String(localized: "Review notes"), String(localized: "Send the agenda"),
                      String(localized: "Water the plants")]
        return InboxListEntry(date: Date(), count: titles.count, captured: 0,
                              rows: titles.enumerated().map { InboxListRow(id: "preview-\($0.offset)", title: $0.element) },
                              isPreview: true)
    }

    func getSnapshot(in context: Context, completion: @escaping (InboxListEntry) -> Void) {
        completion(context.isPreview ? placeholder(in: context) : timelineEntries()[0])
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<InboxListEntry>) -> Void) {
        let entries = timelineEntries()
        completion(Timeline(entries: entries, policy: .after(Date().addingTimeInterval(3600))))
    }

    private func timelineEntries() -> [InboxListEntry] {
        let now = Date()
        let snapshot = TrayzeroShared.inboxSnapshot
        let count = snapshot?.count ?? TrayzeroShared.defaults?.integer(forKey: "inbox_count") ?? 0
        let snapshotIds = Set(snapshot?.items.map(\.id) ?? [])
        let captured = try? TrayzeroShared.readQueue(TrayzeroShared.inboxCapturesKey).count
        let commands = (try? TrayzeroShared.readQueue(TrayzeroShared.inboxActionsKey)) ?? []
        let undoTokens = Set(commands.filter { $0["action"] as? String == "undo" }.compactMap { $0["token"] as? String })
        // Also render already-applied rows until their Undo window expires.
        // Future entries let WidgetKit clear them without waking the app.
        var dates: Set<Date> = [now]
        var overlays: [(index: Int, row: InboxListRow, expiry: Date?)] = []
        for command in commands where command["action"] as? String == "complete" {
            guard let id = command["id"] as? String, let title = command["title"] as? String,
                  let index = command["index"] as? Int, let token = command["token"] as? String else { continue }
            let restoring = undoTokens.contains(token)
            var expiry: Date?
            if let at = command["acknowledgedAt"] as? NSNumber, !restoring {
                let end = Date(timeIntervalSince1970: at.doubleValue / 1000 + TrayzeroShared.inboxUndoWindow)
                guard end > now else { continue }
                dates.insert(end)
                expiry = end
            }
            overlays.append((index, InboxListRow(id: id, title: title, token: token, undoPending: restoring), expiry))
        }
        return dates.sorted().map { date in
            let visible = overlays.filter { $0.expiry.map { $0 > date } ?? true }
            let retainedIds = Set(visible.map { $0.row.id })
            var rows = (snapshot?.items ?? []).filter { !retainedIds.contains($0.id) }.map {
                InboxListRow(id: $0.id, title: $0.title)
            }
            for overlay in visible.sorted(by: { $0.index < $1.index }) {
                rows.insert(overlay.row, at: min(max(0, overlay.index), rows.count))
            }
            // The app can publish the changed count before it acknowledges the
            // action. Adjust only rows whose effect is absent from the snapshot.
            let pending = visible.filter { !$0.row.undoPending && snapshotIds.contains($0.row.id) }.count
            let restoring = visible.filter { $0.row.undoPending && !snapshotIds.contains($0.row.id) }.count
            return InboxListEntry(date: date, count: max(0, count - pending + restoring),
                                  captured: captured, rows: Array(rows.prefix(8)),
                                  hasSnapshot: snapshot != nil)
        }
    }
}

@available(iOS 17.0, *)
struct CompleteInboxItemIntent: AppIntent {
    static var title: LocalizedStringResource = "Complete Item"
    static var isDiscoverable = false

    @Parameter(title: "Item") var itemId: String
    @Parameter(title: "Item") var position: Int

    init() {}
    init(_ itemId: String, position: Int) {
        self.itemId = itemId
        self.position = position
    }

    func perform() async throws -> some IntentResult {
        try TrayzeroShared.queueInboxCompletion(id: itemId, position: position)
        NotificationCenter.default.post(name: .trayzeroQueueChanged, object: nil)
        return .result()
    }
}

@available(iOS 17.0, *)
struct UndoInboxItemIntent: AppIntent {
    static var title: LocalizedStringResource = "Undo"
    static var isDiscoverable = false

    @Parameter(title: "Item") var itemId: String
    @Parameter(title: "Undo") var token: String

    init() {}
    init(_ itemId: String, token: String) {
        self.itemId = itemId
        self.token = token
    }

    func perform() async throws -> some IntentResult {
        try TrayzeroShared.queueInboxUndo(id: itemId, token: token)
        NotificationCenter.default.post(name: .trayzeroQueueChanged, object: nil)
        return .result()
    }
}

private struct InboxListView: View {
    let entry: InboxListEntry
    private let inboxURL = URL(string: "cleartray://inbox")!
    private let captureURL = URL(string: "cleartray://capture")!
    private let processURL = URL(string: "cleartray://process")!
    /// Compact rows are 25% shorter. Header controls and checkbox widths keep 44pt.
    private var rowHeight: CGFloat { entry.compact ? 33 : 44 }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
            if let captured = entry.captured, captured > 0 {
                Text("\(captured) captured").font(.caption).foregroundStyle(.secondary)
            }
            if entry.rows.isEmpty {
                if entry.count == 0 && entry.captured == 0 && entry.hasSnapshot {
                    Text("Inbox clear").font(.subheadline)
                } else if !entry.hasSnapshot {
                    Link("Open Inbox", destination: inboxURL)
                }
            } else {
                ViewThatFits(in: .vertical) {
                    ForEach((0...entry.rows.count).reversed(), id: \.self) { visible in
                        VStack(alignment: .leading, spacing: 0) {
                            ForEach(Array(entry.rows.prefix(visible).enumerated()), id: \.element.id) { index, row in
                                rowView(row, position: index)
                            }
                        }
                        .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .widgetURL(inboxURL)
    }

    private var header: some View {
        HStack(spacing: 6) {
            Link(destination: inboxURL) {
                HStack(spacing: 4) {
                    Text("Inbox").font(entry.compact ? .subheadline.weight(.semibold) : .headline)
                    Text(entry.count.formatted()).font(entry.compact ? .footnote : .subheadline)
                }
                .frame(minHeight: 44)
            }
            Spacer(minLength: 0)
            ViewThatFits(in: .horizontal) {
                if entry.count > 0 || (entry.captured ?? 0) > 0 {
                    HStack(spacing: 8) {
                        Link(destination: processURL) {
                            Text("Process Inbox")
                                .font(.caption)
                                .frame(minHeight: 44)
                                .contentShape(Rectangle())
                        }
                        captureLabel
                    }
                    .fixedSize(horizontal: true, vertical: false)
                }
                captureLabel.fixedSize(horizontal: true, vertical: false)
                Link(destination: captureURL) {
                    Image(systemName: "plus").frame(width: 44, height: 44)
                }
                .accessibilityLabel(Text("Capture"))
            }
        }
        .lineLimit(1)
    }

    private var captureLabel: some View {
        Link(destination: captureURL) {
            Label("Capture", systemImage: "plus")
                .font(entry.compact ? .footnote.weight(.semibold) : .subheadline.weight(.semibold))
                .frame(minHeight: 44)
        }
    }

    private func rowView(_ row: InboxListRow, position: Int) -> some View {
        HStack(spacing: 4) {
            if #available(iOS 17.0, *) {
                if entry.isPreview || row.token != nil {
                    checkmark(checked: row.token != nil && !row.undoPending)
                        .accessibilityHidden(true)
                } else {
                    Button(intent: CompleteInboxItemIntent(row.id, position: position)) { checkmark(checked: false) }
                        .buttonStyle(.plain)
                        .accessibilityLabel(Text("Complete \(row.title)"))
                }
            }
            Link(destination: itemURL(row.id)) {
                Text(row.title)
                    .font(entry.compact ? .footnote : .subheadline)
                    .lineLimit(1)
                    .strikethrough(row.token != nil && !row.undoPending)
                    .privacySensitive()
                    .frame(maxWidth: .infinity, minHeight: rowHeight, alignment: .leading)
                    .contentShape(Rectangle())
            }
            if #available(iOS 17.0, *), let token = row.token, !row.undoPending {
                Button(intent: UndoInboxItemIntent(row.id, token: token)) {
                    Text("Undo").font(entry.compact ? .footnote.weight(.semibold) : .subheadline.weight(.semibold))
                        .frame(minWidth: 44, minHeight: rowHeight)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Text("Undo completion of \(row.title)"))
            }
        }
    }

    private func checkmark(checked: Bool) -> some View {
        Image(systemName: checked ? "checkmark.circle.fill" : "circle")
            .font(entry.compact ? .body : .title3)
            .frame(width: 44, height: rowHeight)
            .contentShape(Rectangle())
    }

    private func itemURL(_ id: String) -> URL {
        var components = URLComponents()
        components.scheme = "cleartray"
        components.host = "item"
        components.queryItems = [URLQueryItem(name: "id", value: id), URLQueryItem(name: "source", value: "inbox")]
        // Dart decodes query parameters as form data, where a literal "+" means space.
        components.percentEncodedQuery = components.percentEncodedQuery?.replacingOccurrences(of: "+", with: "%2B")
        return components.url ?? inboxURL
    }
}

struct TrayzeroInboxListWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: TrayzeroShared.inboxListWidgetKind, provider: InboxListProvider()) { entry in
            if #available(iOSApplicationExtension 17.0, *) {
                InboxListView(entry: entry).containerBackground(.background, for: .widget)
            } else {
                InboxListView(entry: entry).padding(12)
            }
        }
        .configurationDisplayName("Inbox list")
        .description("See your inbox items and capture new ones.")
        .supportedFamilies([.systemMedium, .systemLarge])
    }
}
