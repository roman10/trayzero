import AppIntents
import SwiftUI
import WidgetKit

@main
struct TrayzeroWidgets: WidgetBundle {
  var body: some Widget {
    NextActionsWidget()
    InboxWidget()
  }
}

/// A `cleartray://` link, which macOS hands to the app holding the widget.
enum WidgetLink {
  static let nextActions = URL(string: "cleartray://next")!
  static let capture = URL(string: "cleartray://capture")!

  static func item(_ id: String) -> URL {
    var link = URLComponents()
    link.scheme = "cleartray"
    link.host = "item"
    link.queryItems = [
      URLQueryItem(name: "id", value: id), URLQueryItem(name: "source", value: "next"),
    ]
    return link.url ?? nextActions
  }
}

extension Color {
  /// Brand accent, lighter in dark mode (matches the phone widgets).
  static let trayzero = Color(
    nsColor: NSColor(name: nil) { appearance in
      appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
        ? NSColor(srgbRed: 0.941, green: 0.541, blue: 0.294, alpha: 1)  // #F08A4B
        : NSColor(srgbRed: 0.761, green: 0.325, blue: 0.106, alpha: 1)  // #C2531B
    })
}

// MARK: - Next actions

struct NextActionsEntry: TimelineEntry {
  struct Row: Identifiable {
    let id: String
    let title: String
    /// Ticked here, and not yet completed by the app.
    var ticked = false
  }

  let date: Date
  /// Nil until the app has published a list.
  var rows: [Row]?
  /// Open actions, listed or not, without the ticked ones.
  var count = 0
  var isPreview = false

  static func current() -> NextActionsEntry {
    guard let store = WidgetStore.shared(), let content = store.read(.nextActions) else {
      return NextActionsEntry(date: Date())
    }
    let ticked = Set(((try? store.completions()) ?? []).map(\.id))
    let rows = content.items.map { Row(id: $0.id, title: $0.title, ticked: ticked.contains($0.id)) }
    return NextActionsEntry(
      date: Date(), rows: rows, count: max(0, content.count - rows.filter(\.ticked).count))
  }

  static func preview() -> NextActionsEntry {
    let titles = [
      String(localized: "Review notes"), String(localized: "Send the agenda"),
      String(localized: "Water the plants"), String(localized: "Plan tomorrow"),
    ]
    return NextActionsEntry(
      date: Date(), rows: titles.map { Row(id: $0, title: $0) }, count: titles.count,
      isPreview: true)
  }
}

struct NextActionsProvider: TimelineProvider {
  func placeholder(in context: Context) -> NextActionsEntry { .preview() }

  func getSnapshot(in context: Context, completion: @escaping (NextActionsEntry) -> Void) {
    completion(context.isPreview ? .preview() : .current())
  }

  /// The app reloads the widget whenever the list changes.
  func getTimeline(
    in context: Context, completion: @escaping (Timeline<NextActionsEntry>) -> Void
  ) {
    completion(Timeline(entries: [.current()], policy: .never))
  }
}

/// Ticks an action off. Runs in the extension: it queues the tick, and the
/// app completes the action, at once if it is running. WidgetKit redraws the
/// widget after `perform`.
struct CompleteActionIntent: AppIntent {
  static var title: LocalizedStringResource = "Complete Item"
  static var isDiscoverable = false

  @Parameter(title: "Item")
  var itemId: String

  init() {}

  init(itemId: String) {
    self.itemId = itemId
  }

  func perform() async throws -> some IntentResult {
    try WidgetStore.shared()?.complete(itemId)
    WidgetStore.announceTick()
    return .result()
  }
}

struct NextActionsView: View {
  let entry: NextActionsEntry

  /// A small widget is one link; links inside it do nothing.
  @Environment(\.widgetFamily) private var family

  var body: some View {
    Group {
      if let rows = entry.rows, !rows.isEmpty {
        ViewThatFits(in: .vertical) {
          ForEach((0...rows.count).reversed(), id: \.self) { shown in
            list(rows, showing: shown)
          }
        }
      } else {
        VStack(alignment: .leading, spacing: 6) {
          header
          Text(entry.rows == nil ? "Open Trayzero to fill this list" : "No next actions")
            .font(.callout)
            .foregroundStyle(.secondary)
        }
      }
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    .widgetURL(WidgetLink.nextActions)
  }

  private var header: some View {
    HStack(alignment: .firstTextBaseline, spacing: 6) {
      link(to: WidgetLink.nextActions) {
        Text("Next actions")
          .font(.headline)
          .foregroundStyle(Color.trayzero)
          .lineLimit(1)
          .minimumScaleFactor(0.75)
      }
      Spacer(minLength: 0)
      if entry.count > 0 {
        Text(entry.count, format: .number)
          .font(.subheadline)
          .foregroundStyle(.secondary)
      }
      if family != .systemSmall {
        link(to: WidgetLink.capture) {
          Image(systemName: "plus.circle.fill")
            .font(.title3)
            .foregroundStyle(Color.trayzero)
        }
        .accessibilityLabel(Text("Capture"))
      }
    }
  }

  private func list(_ rows: [NextActionsEntry.Row], showing shown: Int) -> some View {
    VStack(alignment: .leading, spacing: 4) {
      header
      ForEach(rows.prefix(shown), content: row)
      let hidden = entry.count - rows.prefix(shown).filter { !$0.ticked }.count
      if hidden > 0 {
        link(to: WidgetLink.nextActions) {
          Text("+\(hidden) more")
            .font(.caption)
            .foregroundStyle(.secondary)
        }
      }
    }
  }

  private func row(_ row: NextActionsEntry.Row) -> some View {
    HStack(spacing: 6) {
      if entry.isPreview {
        circle(ticked: false)
      } else if row.ticked {
        circle(ticked: true)
          .accessibilityLabel(Text("Completion pending for \(row.title)"))
      } else {
        Button(intent: CompleteActionIntent(itemId: row.id)) { circle(ticked: false) }
          .buttonStyle(.plain)
          .accessibilityLabel(Text("Complete \(row.title)"))
      }
      link(to: WidgetLink.item(row.id)) {
        Text(row.title)
          .font(.callout)
          .lineLimit(1)
          .strikethrough(row.ticked)
          .foregroundStyle(row.ticked ? .secondary : .primary)
          .frame(maxWidth: .infinity, alignment: .leading)
          .contentShape(Rectangle())
      }
    }
  }

  private func circle(ticked: Bool) -> some View {
    Image(systemName: ticked ? "checkmark.circle.fill" : "circle")
      .font(.title3)
      .foregroundStyle(Color.trayzero.opacity(ticked ? 0.6 : 1))
      .frame(width: 22, height: 22)
      .contentShape(Rectangle())
  }

  @ViewBuilder
  private func link<Label: View>(to url: URL, @ViewBuilder label: () -> Label) -> some View {
    if entry.isPreview || family == .systemSmall {
      label()
    } else {
      Link(destination: url, label: label)
    }
  }
}

struct NextActionsWidget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(
      kind: WidgetStore.Snapshot.nextActions.rawValue, provider: NextActionsProvider()
    ) { entry in
      NextActionsView(entry: entry)
        .containerBackground(.background, for: .widget)
    }
    .configurationDisplayName("Next actions")
    .description("What you can do now. Click a circle to complete an action.")
    .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
  }
}

// MARK: - Inbox

struct InboxEntry: TimelineEntry {
  let date: Date
  /// Nil until the app has published it.
  let count: Int?
}

struct InboxProvider: TimelineProvider {
  func placeholder(in context: Context) -> InboxEntry { InboxEntry(date: Date(), count: 3) }

  func getSnapshot(in context: Context, completion: @escaping (InboxEntry) -> Void) {
    completion(context.isPreview ? placeholder(in: context) : current())
  }

  func getTimeline(in context: Context, completion: @escaping (Timeline<InboxEntry>) -> Void) {
    completion(Timeline(entries: [current()], policy: .never))
  }

  private func current() -> InboxEntry {
    InboxEntry(date: Date(), count: WidgetStore.shared()?.read(.inbox)?.count)
  }
}

struct InboxView: View {
  let entry: InboxEntry

  var body: some View {
    VStack(alignment: .leading, spacing: 4) {
      Text("Inbox")
        .font(.headline)
        .foregroundStyle(Color.trayzero)
      if let count = entry.count {
        if count > 0 {
          Text(count, format: .number)
            .font(.system(size: 40, weight: .semibold, design: .rounded))
            .lineLimit(1)
            .minimumScaleFactor(0.5)
        } else {
          Text("Inbox clear")
            .font(.callout)
            .foregroundStyle(.secondary)
        }
      }
      Spacer(minLength: 0)
      Label("Capture", systemImage: "plus")
        .font(.subheadline.weight(.semibold))
        .foregroundStyle(Color.trayzero)
        .lineLimit(1)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    .widgetURL(WidgetLink.capture)
  }
}

struct InboxWidget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: WidgetStore.Snapshot.inbox.rawValue, provider: InboxProvider()) {
      entry in
      InboxView(entry: entry)
        .containerBackground(.background, for: .widget)
    }
    .configurationDisplayName("Inbox")
    .description("How much is waiting in your Inbox. Click to capture.")
    .supportedFamilies([.systemSmall])
  }
}
