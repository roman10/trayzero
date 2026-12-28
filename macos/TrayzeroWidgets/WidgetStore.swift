import Darwin
import Foundation

/// What the app and its widgets share (ADR 0036): one snapshot file per
/// widget, written by the app, and a queue of ticks, written by the widget
/// and emptied by the app. Compiled into both.
struct WidgetStore {
  /// Raw values are the names Dart publishes under.
  enum Snapshot: String {
    case nextActions = "next_actions"
    case inbox
  }

  struct Content: Decodable {
    struct Row: Decodable {
      let id: String
      let title: String
    }
    let v: Int
    let count: Int
    let items: [Row]
  }

  /// `receipt` names this tick, so the app removes only what it has applied.
  struct Completion: Codable, Equatable {
    let receipt: String
    let id: String
    let at: Int64
  }

  /// Dart's name for the queue, shared with the phone widgets.
  static let completionsKey = "today_completions"

  let folder: URL

  /// The store in the app group. Nil unless the Trayzero team signed this
  /// copy: macOS asks "access data from other apps?" when any other build
  /// touches the container.
  static func shared() -> WidgetStore? {
    guard DesktopIdentity.signingTeam() == DesktopIdentity.team,
      let container = FileManager.default.containerURL(
        forSecurityApplicationGroupIdentifier: group)
    else { return nil }
    return WidgetStore(folder: container.appendingPathComponent("widgets", isDirectory: true))
  }

  private static var group: String {
    DesktopIdentity.group(for: DesktopIdentity.app(for: Bundle.main.bundleIdentifier ?? ""))
  }

  // MARK: - Snapshots

  func write(_ json: String, to snapshot: Snapshot) throws {
    try createFolder()
    try Data(json.utf8).write(to: file(snapshot.rawValue), options: .atomic)
  }

  /// Nil until the app has published one.
  func read(_ snapshot: Snapshot) -> Content? {
    guard let data = try? Data(contentsOf: file(snapshot.rawValue)),
      let content = try? JSONDecoder().decode(Content.self, from: data), content.v == 1
    else { return nil }
    return content
  }

  // MARK: - Ticks

  func completions() throws -> [Completion] {
    try locked { try load() }
  }

  /// A second tick of the same item before the app has applied the first
  /// changes nothing.
  func complete(_ id: String, at date: Date = Date()) throws {
    try locked {
      var queue = try load()
      guard !queue.contains(where: { $0.id == id }) else { return }
      queue.append(
        Completion(
          receipt: UUID().uuidString, id: id, at: Int64(date.timeIntervalSince1970 * 1000)))
      try save(queue)
    }
  }

  func acknowledge(_ receipts: Set<String>) throws {
    try locked {
      let queue = try load()
      let remaining = queue.filter { !receipts.contains($0.receipt) }
      if remaining.count != queue.count { try save(remaining) }
    }
  }

  /// The app and the extension are separate processes. The lock has its own
  /// file, because each write replaces the queue's.
  private func locked<T>(_ body: () throws -> T) throws -> T {
    try createFolder()
    let descriptor = open(
      folder.appendingPathComponent("completions.lock").path, O_CREAT | O_RDWR, S_IRUSR | S_IWUSR)
    guard descriptor >= 0 else { throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO) }
    defer { close(descriptor) }
    guard flock(descriptor, LOCK_EX) == 0 else {
      throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO)
    }
    return try body()
  }

  private func load() throws -> [Completion] {
    let url = file("completions")
    guard FileManager.default.fileExists(atPath: url.path) else { return [] }
    // A queue nobody can decode would block every later tick.
    return (try? JSONDecoder().decode([Completion].self, from: Data(contentsOf: url))) ?? []
  }

  private func save(_ queue: [Completion]) throws {
    try JSONEncoder().encode(queue).write(to: file("completions"), options: .atomic)
  }

  private func createFolder() throws {
    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
  }

  private func file(_ name: String) -> URL {
    folder.appendingPathComponent("\(name).json")
  }

  // MARK: - Telling the app

  /// Darwin notifications cross the two sandboxes, and carry nothing but
  /// their name. The group keeps a test build from waking the everyday app.
  private static var tickName: CFString { "\(group).widget-tick" as CFString }

  static func announceTick() {
    CFNotificationCenterPostNotification(
      CFNotificationCenterGetDarwinNotifyCenter(), CFNotificationName(tickName), nil, nil, true)
  }

  /// Calls `handler` on the main queue after each tick, for as long as the
  /// process lives.
  static func onTick(_ handler: @escaping () -> Void) {
    tickHandler = handler
    CFNotificationCenterAddObserver(
      CFNotificationCenterGetDarwinNotifyCenter(), nil,
      { _, _, _, _, _ in DispatchQueue.main.async { WidgetStore.tickHandler?() } },
      tickName, nil, .deliverImmediately)
  }

  private static var tickHandler: (() -> Void)?
}
