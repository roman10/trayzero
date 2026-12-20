// trayzero-mcp (ADR 0023 §2): connects an MCP client's stdin/stdout to the
// Trayzero app's local socket. It holds no MCP logic: it sends one hello line,
// then copies bytes both ways. When the app is not running it starts it in
// the background and waits for the socket; when that fails it answers the
// client's first request with a JSON-RPC error that says why.
//
// Built, placed at Trayzero.app/Contents/Helpers/trayzero-mcp and signed by
// the Runner target's "Build trayzero-mcp" phase (build_helper.sh).
import AppKit
import Darwin
import Foundation
import Security

enum Shared {
  static let socketName = "mcp.sock"
  /// Written by this helper before a background launch; the app reads it
  /// because NSWorkspace drops launch arguments for a sandboxed caller.
  static let markerName = "background-launch"
  /// Written by the app when it declines a marker because AI assistants are
  /// turned off.
  static let offName = "assistants-off"
  /// Held by the one helper that is starting the app.
  static let launchLockName = "launch.lock"
}

let startTimeout: TimeInterval = 15
let startedAt = Date()

func log(_ message: String) {
  // Not FileHandle.write, which raises when the client closed our stderr.
  writeAll(STDERR_FILENO, Data("trayzero-mcp: \(message)\n".utf8))
}

/// Largest path `sockaddr_un.sun_path` holds, leaving room for the NUL.
let maxSocketPathBytes = MemoryLayout.size(ofValue: sockaddr_un().sun_path) - 1

enum StartFailure: Error {
  case couldNotStart
  case turnedOff
  case socketPathTooLong(String)
  case notInsideApp
  case noGroupContainer

  var message: String {
    switch self {
    case .couldNotStart:
      return "Trayzero couldn't start."
    case .turnedOff:
      return "AI assistants are turned off in Trayzero. Turn them on in "
        + "Settings › Data › AI assistants, then try again."
    case .socketPathTooLong(let path):
      return "Trayzero can't open its connection: the socket path is "
        + "\(path.utf8.count) bytes, over the macOS limit of "
        + "\(maxSocketPathBytes) (\(path))."
    case .notInsideApp:
      return "trayzero-mcp must be run from inside Trayzero.app."
    case .noGroupContainer:
      return "Trayzero couldn't start: the shared app group container is unavailable."
    }
  }
}

// MARK: - Socket

/// Connects to the app's Unix socket, or returns nil if nothing answers.
func connectSocket(_ path: String) -> Int32? {
  let fd = socket(AF_UNIX, SOCK_STREAM, 0)
  guard fd >= 0 else { return nil }
  var noSigPipe: Int32 = 1
  setsockopt(fd, SOL_SOCKET, SO_NOSIGPIPE, &noSigPipe, socklen_t(MemoryLayout<Int32>.size))
  var addr = sockaddr_un()
  addr.sun_family = sa_family_t(AF_UNIX)
  let capacity = MemoryLayout.size(ofValue: addr.sun_path)
  withUnsafeMutablePointer(to: &addr.sun_path) { p in
    p.withMemoryRebound(to: CChar.self, capacity: capacity) { _ = strlcpy($0, path, capacity) }
  }
  let rc = withUnsafePointer(to: &addr) {
    $0.withMemoryRebound(to: sockaddr.self, capacity: 1) {
      connect(fd, $0, socklen_t(MemoryLayout<sockaddr_un>.size))
    }
  }
  if rc != 0 {
    close(fd)
    return nil
  }
  return fd
}

/// After a failed read or write: true if it should be tried again. A client
/// may hand us non-blocking pipes; wait until [fd] is ready for [events].
func shouldRetry(_ fd: Int32, _ events: Int32) -> Bool {
  if errno == EINTR { return true }
  guard errno == EAGAIN else { return false }
  var p = pollfd(fd: fd, events: Int16(events), revents: 0)
  return poll(&p, 1, -1) >= 0 || errno == EINTR
}

/// Writes all of [data] to [fd]; false on error.
@discardableResult
func writeAll(_ fd: Int32, _ data: UnsafeRawBufferPointer) -> Bool {
  var offset = 0
  while offset < data.count {
    let n = write(fd, data.baseAddress! + offset, data.count - offset)
    if n < 0 && shouldRetry(fd, POLLOUT) { continue }
    if n <= 0 { return false }
    offset += n
  }
  return true
}

@discardableResult
func writeAll(_ fd: Int32, _ data: Data) -> Bool {
  data.withUnsafeBytes { writeAll(fd, $0) }
}

func jsonString(_ value: String) -> String {
  let data = try? JSONSerialization.data(
    withJSONObject: value, options: [.fragmentsAllowed, .withoutEscapingSlashes])
  return data.flatMap { String(data: $0, encoding: .utf8) } ?? "\"\""
}

/// The executable that started this helper (the MCP client), or "".
func parentExecutablePath() -> String {
  var buffer = [CChar](repeating: 0, count: Int(MAXPATHLEN) * 4)
  let n = proc_pidpath(getppid(), &buffer, UInt32(buffer.count))
  return n > 0 ? String(cString: buffer) : ""
}

/// First line on every connection (ADR 0023 §3): lets the app key a grant
/// on the client's executable as well as its MCP clientInfo name.
func helloLine() -> Data {
  Data("{\"trayzeroHelper\":1,\"parentPath\":\(jsonString(parentExecutablePath()))}\n".utf8)
}

// MARK: - Starting the app

/// Trayzero.app/Contents/Helpers/trayzero-mcp → Trayzero.app
func appBundleURL() -> URL? {
  let exe = (Bundle.main.executableURL ?? URL(fileURLWithPath: CommandLine.arguments[0]))
    .resolvingSymlinksInPath()
  let helpers = exe.deletingLastPathComponent()
  let contents = helpers.deletingLastPathComponent()
  let app = contents.deletingLastPathComponent()
  guard helpers.lastPathComponent == "Helpers", contents.lastPathComponent == "Contents",
    app.pathExtension == "app"
  else { return nil }
  return app
}

func runningApp(at url: URL) -> NSRunningApplication? {
  let target = url.standardizedFileURL.resolvingSymlinksInPath()
  let byPath = NSWorkspace.shared.runningApplications.first {
    $0.bundleURL?.standardizedFileURL.resolvingSymlinksInPath() == target
  }
  if let app = byPath { return app }
  // Launch Services reuses a running copy with the same bundle id.
  if let id = Bundle(url: url)?.bundleIdentifier {
    return NSRunningApplication.runningApplications(withBundleIdentifier: id).first
  }
  return nil
}

func modificationDate(_ url: URL) -> Date? {
  (try? FileManager.default.attributesOfItem(atPath: url.path))?[.modificationDate] as? Date
}

/// Asks Launch Services to start the app; false if it refused. No answer yet
/// counts as started: the caller waits for the socket anyway.
func launchInBackground(_ appURL: URL, marker: URL) -> Bool {
  // Launch arguments are dropped for a sandboxed caller; the marker carries
  // the background request instead.
  guard FileManager.default.createFile(atPath: marker.path, contents: Data("\(getpid())\n".utf8))
  else {
    log("could not write \(marker.path)")
    return false
  }
  let config = NSWorkspace.OpenConfiguration()
  config.activates = false
  config.hides = true
  config.addsToRecentItems = false
  config.createsNewApplicationInstance = false
  var refused = false
  let done = DispatchSemaphore(value: 0)
  log("starting \(appURL.path) in the background")
  NSWorkspace.shared.openApplication(at: appURL, configuration: config) { app, error in
    if let error = error {
      refused = true
      log("launch failed: \(error.localizedDescription)")
    } else {
      log("launched pid \(app?.processIdentifier ?? -1)")
    }
    done.signal()
  }
  guard done.wait(timeout: .now() + 10) == .success else { return true }
  return !refused
}

/// Connects to the app, starting it first if needed.
func connectToApp() -> Result<Int32, StartFailure> {
  guard let appURL = appBundleURL() else { return .failure(.notInsideApp) }
  // A standalone sandboxed executable need not have a Foundation bundle ID.
  // Its signed entitlement is the authority for the one group it can use.
  guard
    let task = SecTaskCreateFromSelf(nil),
    let groups = SecTaskCopyValueForEntitlement(
      task, "com.apple.security.application-groups" as CFString, nil) as? [String],
    groups.count == 1,
    let container = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: groups[0])
  else { return .failure(.noGroupContainer) }
  let path = container.appendingPathComponent(Shared.socketName).path
  guard path.utf8.count <= maxSocketPathBytes else {
    return .failure(.socketPathTooLong(path))
  }
  if let fd = connectSocket(path) { return .success(fd) }

  let marker = container.appendingPathComponent(Shared.markerName)
  let offFile = container.appendingPathComponent(Shared.offName)

  var deadline = startedAt.addingTimeInterval(startTimeout)
  var waitingOn = runningApp(at: appURL)
  if let running = waitingOn {
    // Running without a socket: either still starting, or assistants are
    // off. A running app does not read the marker, so do not launch.
    let launched = running.launchDate ?? .distantPast
    deadline = min(
      deadline,
      max(Date().addingTimeInterval(2), launched.addingTimeInterval(10)))
  }

  // One helper starts the app; the others wait for its socket. A second
  // launch request would reach the app as a reopen and show its window.
  let lockFd = open(
    container.appendingPathComponent(Shared.launchLockName).path,
    O_RDWR | O_CREAT | O_CLOEXEC, 0o600)
  var launchesLeft = 3
  var launched = false
  defer {
    if launchesLeft < 3 { try? FileManager.default.removeItem(at: marker) }
    if lockFd >= 0 { close(lockFd) }
  }

  while Date() < deadline {
    if let fd = connectSocket(path) { return .success(fd) }
    if let declined = modificationDate(offFile), declined >= startedAt.addingTimeInterval(-1) {
      return .failure(.turnedOff)
    }
    if let app = waitingOn, kill(app.processIdentifier, 0) != 0, errno == ESRCH {
      // It was on its way out (idle quit, or the person quit it): start a
      // new one instead of reporting assistants as off.
      waitingOn = nil
      deadline = startedAt.addingTimeInterval(startTimeout)
    }
    if waitingOn == nil, !launched, lockFd < 0 || flock(lockFd, LOCK_EX | LOCK_NB) == 0 {
      // The previous holder may have just finished.
      if let fd = connectSocket(path) { return .success(fd) }
      launched = launchInBackground(appURL, marker: marker)
      launchesLeft -= 1
      if !launched {
        // Launch Services refuses for a moment while an old copy exits.
        if launchesLeft == 0 { return .failure(.couldNotStart) }
        Thread.sleep(forTimeInterval: 0.8)
      }
    }
    Thread.sleep(forTimeInterval: 0.2)
  }
  if let fd = connectSocket(path) { return .success(fd) }
  log("no answer on \(path)")
  return .failure(runningApp(at: appURL) != nil ? .turnedOff : .couldNotStart)
}

// MARK: - Failing the client

/// Reads newline-delimited JSON-RPC from stdin until the first request and
/// answers it with [message], so the client shows why instead of timing out.
func failFirstRequest(_ message: String) -> Never {
  log(message)
  while let line = readLine(strippingNewline: true) {
    guard let data = line.data(using: .utf8),
      let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
      object["method"] != nil, let id = object["id"], !(id is NSNull)
    else { continue }
    let reply: [String: Any] = [
      "jsonrpc": "2.0",
      "id": id,
      "error": ["code": -32000, "message": message],
    ]
    if var out = try? JSONSerialization.data(withJSONObject: reply, options: [.withoutEscapingSlashes]) {
      out.append(0x0A)
      // Exiting either way; a client that closed the pipe needs no answer.
      writeAll(STDOUT_FILENO, out)
    }
    break
  }
  exit(1)
}

// MARK: - Pipe

func pump(from source: Int32, to destination: Int32, then: @escaping () -> Void) {
  Thread.detachNewThread {
    var buffer = [UInt8](repeating: 0, count: 64 * 1024)
    while true {
      let n = read(source, &buffer, buffer.count)
      if n < 0 && shouldRetry(source, POLLIN) { continue }
      if n <= 0 { break }
      let ok = buffer.withUnsafeBytes { writeAll(destination, UnsafeRawBufferPointer(rebasing: $0[0..<n])) }
      if !ok { break }
    }
    then()
  }
}

signal(SIGPIPE, SIG_IGN)

let sock: Int32
switch connectToApp() {
case .success(let fd):
  sock = fd
case .failure(let failure):
  failFirstRequest(failure.message)
}

guard writeAll(sock, helloLine()) else {
  failFirstRequest(StartFailure.couldNotStart.message)
}

// Client finished: tell the app, then give it a moment to flush replies.
pump(from: STDIN_FILENO, to: sock) {
  shutdown(sock, SHUT_WR)
  DispatchQueue.global().asyncAfter(deadline: .now() + 5) { exit(0) }
}
// App closed the connection (quit, or assistants turned off).
pump(from: sock, to: STDOUT_FILENO) { exit(0) }
dispatchMain()
