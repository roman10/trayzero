import WidgetKit
import SwiftUI

struct InboxEntry: TimelineEntry {
    let date: Date
    let count: Int
    let captured: Int
    /// Appearance › Widget text is Compact: smaller text.
    var compact = TrayzeroShared.compactWidgetText
}

struct InboxProvider: TimelineProvider {
    func placeholder(in context: Context) -> InboxEntry {
        InboxEntry(date: Date(), count: 3, captured: 0)
    }

    func getSnapshot(in context: Context, completion: @escaping (InboxEntry) -> Void) {
        completion(context.isPreview ? placeholder(in: context) : currentEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<InboxEntry>) -> Void) {
        let entry = currentEntry()
        // Capture, acknowledgment, and Inbox count changes also request a reload.
        let next = Calendar.current.date(byAdding: .hour, value: 1, to: entry.date) ?? entry.date
        completion(Timeline(entries: [entry], policy: .after(next)))
    }

    private func currentEntry() -> InboxEntry {
        InboxEntry(
            date: Date(),
            count: TrayzeroShared.defaults?.integer(forKey: "inbox_count") ?? 0,
            captured: (try? TrayzeroShared.readQueue(TrayzeroShared.inboxCapturesKey).count) ?? 0
        )
    }
}

struct CleartrayInboxWidgetEntryView: View {
    @Environment(\.widgetFamily) private var family
    var entry: InboxEntry

    private static let surface = Color(red: 146 / 255, green: 61 / 255, blue: 17 / 255)

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            VStack(alignment: .leading, spacing: 2) {
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        count
                        inbox
                    }
                    VStack(alignment: .leading, spacing: 0) {
                        count
                        inbox
                    }
                }
                if entry.captured > 0 {
                    Text("\(entry.captured) captured")
                        .font(.caption)
                        .lineLimit(1)
                }
            }
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isLink)
            .accessibilityHint(Text("Open Inbox"))

            Spacer(minLength: 0)

            if family == .systemMedium {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 8) {
                        capture(fitsWidth: true)
                        Link(destination: URL(string: "cleartray://process")!) {
                            Text("Process Inbox")
                                .font(buttonFont)
                                .fixedSize(horizontal: true, vertical: false)
                                .padding(.horizontal, 10)
                                .frame(maxWidth: .infinity, minHeight: 44)
                                .contentShape(Rectangle())
                                .background {
                                    Capsule().strokeBorder(.white.opacity(0.65))
                                }
                        }
                    }
                    capture()
                }
            } else {
                capture()
            }
        }
        .foregroundStyle(.white)
        .padding(Self.contentPadding)
        .inboxWidgetBackground(Self.surface)
        .widgetURL(URL(string: "cleartray://inbox"))
    }

    private func capture(fitsWidth: Bool = false) -> some View {
        Link(destination: URL(string: "cleartray://capture")!) {
            Label("Capture", systemImage: "plus")
                .font(buttonFont)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .fixedSize(horizontal: fitsWidth, vertical: false)
                .padding(.horizontal, fitsWidth ? 10 : 0)
                .frame(maxWidth: .infinity, minHeight: 44)
                .contentShape(Rectangle())
                .background(.black.opacity(0.22), in: Capsule())
        }
        .widgetAccentable()
    }

    private var count: some View {
        Text(entry.count.formatted())
            .font(entry.compact ? .title2.weight(.bold) : .title.weight(.bold))
            .lineLimit(1)
            .minimumScaleFactor(0.6)
    }

    private var inbox: some View {
        Text("Inbox")
            .font(entry.compact ? .footnote : .subheadline)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
    }

    private var buttonFont: Font {
        entry.compact ? .footnote.weight(.semibold) : .subheadline.weight(.semibold)
    }

    private static var contentPadding: CGFloat {
        if #available(iOSApplicationExtension 17.0, *) { return 0 }
        return 14
    }
}

private extension View {
    @ViewBuilder
    func inboxWidgetBackground(_ color: Color) -> some View {
        if #available(iOSApplicationExtension 17.0, *) {
            containerBackground(for: .widget) { color }
        } else {
            background(color)
        }
    }
}

struct CleartrayInboxWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: TrayzeroShared.inboxWidgetKind, provider: InboxProvider()) { entry in
            CleartrayInboxWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Trayzero Inbox")
        .description("See your unprocessed inbox count and capture in one tap.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
