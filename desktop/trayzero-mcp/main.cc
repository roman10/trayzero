// trayzero-mcp for Linux and Windows (ADR 0023, section 2): connects an MCP
// client's stdin/stdout to the Trayzero app's local socket. It holds no MCP
// logic: it sends one hello line, then copies bytes both ways. When the app is
// not running it starts it in the background and waits for the socket; when
// that fails it answers the client's first request with a JSON-RPC error that
// says why. macOS has its own helper (macos/Helpers/trayzero-mcp).
#include <chrono>
#include <mutex>
#include <string>
#include <thread>

#include "app_contract.h"
#include "json_rpc.h"
#include "platform.h"

namespace {

using Clock = std::chrono::steady_clock;
using std::chrono::milliseconds;
using std::chrono::seconds;

constexpr seconds kStartTimeout(15);
// How long a copy that is starting may take to listen: one this helper
// started and that still runs, or one another helper is starting (it holds
// the launch lock). A first start after an install or update loads files the
// system has not seen yet: Windows scans them, and on a busy computer that
// alone can pass 15 s. A copy that hangs is given up on then, before MCP
// clients that wait about half a minute give up themselves.
constexpr seconds kSlowStartTimeout(30);
// How long the app gets to flush its replies once the client has finished.
constexpr seconds kLinger(5);
// Starts that end for no known reason before giving up.
constexpr int kMaxFailures = 3;
// Connections the app closes without a word before giving up.
constexpr int kMaxConnections = 3;
constexpr size_t kBufferSize = 64 * 1024;

constexpr char kCouldNotRun[] =
    "Trayzero couldn't start: its program couldn't be run.";
constexpr char kTooSlow[] =
    "Trayzero couldn't start: it didn't answer in time.";
constexpr char kKeepsClosing[] =
    "Trayzero couldn't start: it kept closing the connection.";
constexpr char kTurnedOff[] =
    "AI assistants are turned off in Trayzero. Turn them on in "
    "Settings \xE2\x80\xBA Data \xE2\x80\xBA AI assistants, then try again.";
constexpr char kNotAnswering[] =
    "Trayzero is open but isn't answering. Quit Trayzero, then try again.";
constexpr char kNoDisplay[] =
    "Trayzero couldn't start: no desktop session was found. Sign in to the "
    "desktop, then try again.";
constexpr char kUnavailable[] =
    "This copy of Trayzero can't connect AI assistants. Settings \xE2\x80\xBA "
    "Data \xE2\x80\xBA AI assistants says why.";

// Connects to the app, starting it first if needed. Returns "" or why it
// failed. The app decides what a start means: it exits with a
// TrayzeroExitCode when assistants are off or another copy is running.
std::string ConnectToApp() {
  const auto began = Clock::now();
  auto next_start = began;
  bool starting = false;
  bool already_running = false;
  bool locked_out = false;  // Another helper is starting a copy.
  int failures = 0;

  for (;;) {
    // Past kStartTimeout, only a copy that is starting gets more time.
    const auto waited = Clock::now() - began;
    if (waited >= kSlowStartTimeout ||
        (waited >= kStartTimeout && !starting && !locked_out)) {
      break;
    }
    if (ConnectToSocket()) return "";
    int code = 0;
    if (starting && StartedAppEnded(&code)) {
      starting = false;
      already_running = code == kTrayzeroExitAlreadyRunning;
      if (code == kTrayzeroExitTurnedOff) return kTurnedOff;
      if (code == kTrayzeroExitNoDisplay) return kNoDisplay;
      if (code == kTrayzeroExitUnavailable) return kUnavailable;
      if (!already_running) {
        Log("Trayzero ended with code " + std::to_string(code));
        if (++failures == kMaxFailures) {
          return "Trayzero couldn't start: it ended with code " +
                 std::to_string(code) + ".";
        }
      }
      // A copy that is running answers soon, or is on its way out and leaves
      // room for a new one. Ask again until one of them happens.
      next_start = Clock::now() + milliseconds(already_running ? 400 : 800);
    }
    if (!starting && Clock::now() >= next_start) {
      locked_out = !TryLaunchLock();
      if (!locked_out) {
        // The helper that held the lock may have just finished.
        if (ConnectToSocket()) return "";
        if (!StartApp()) return kCouldNotRun;
        starting = true;
      }
    }
    std::this_thread::sleep_for(milliseconds(100));
  }
  return already_running ? kNotAnswering : kTooSlow;
}

// Writes the error [message] for the first request among the complete lines
// of [pending], which it uses up. False if none is a request.
bool FailRequestIn(std::string* pending, const std::string& message) {
  size_t end;
  while ((end = pending->find('\n')) != std::string::npos) {
    const std::string id = RequestId(pending->substr(0, end));
    pending->erase(0, end + 1);
    if (id.empty()) continue;
    const std::string reply = ErrorReply(id, message);
    WriteClient(reply.data(), reply.size());
    return true;
  }
  return false;
}

// Answers the client's first request with [message], so it shows why instead
// of timing out.
[[noreturn]] void FailFirstRequest(const std::string& message) {
  Log(message);
  std::string pending;
  char buffer[4096];
  while (const size_t n = ReadClient(buffer, sizeof(buffer))) {
    pending.append(buffer, n);
    if (FailRequestIn(&pending, message)) break;
  }
  ExitNow(1);
}

// Guards writing to the app, and what the client sent while the app has not
// answered anything: the app can take a connection in the moment it quits,
// and then all of it goes to the next one.
std::mutex g_mutex;
std::string g_unanswered;
bool g_answered = false;
bool g_client_done = false;

void SendHello() {
  const std::string hello = "{\"trayzeroHelper\":1,\"parentPath\":" +
                            JsonString(ParentExecutablePath()) + "}\n";
  WriteApp(hello.data(), hello.size());
}

// Copies until the client finishes, then gives the app time to finish too.
void CopyClientToApp() {
  std::string buffer(kBufferSize, '\0');
  while (const size_t n = ReadClient(&buffer[0], buffer.size())) {
    std::lock_guard<std::mutex> lock(g_mutex);
    if (!g_answered) g_unanswered.append(buffer, 0, n);
    // If this fails, CopyAppToClient sees the connection end.
    WriteApp(buffer.data(), n);
  }
  {
    std::lock_guard<std::mutex> lock(g_mutex);
    g_client_done = true;
    FinishApp();
  }
  std::this_thread::sleep_for(kLinger);
  ExitNow(0);
}

// Copies until the app closes the connection. False if it did so without
// having sent anything.
bool CopyAppToClient() {
  std::string buffer(kBufferSize, '\0');
  while (const size_t n = ReadApp(&buffer[0], buffer.size())) {
    if (!g_answered) {
      std::lock_guard<std::mutex> lock(g_mutex);
      g_answered = true;
      g_unanswered = std::string();
    }
    if (!WriteClient(buffer.data(), n)) break;
  }
  return g_answered;
}

// Connects again and repeats what the client sent.
void ConnectAgain() {
  std::lock_guard<std::mutex> lock(g_mutex);
  Log("Trayzero closed the connection; connecting again");
  const std::string problem = ConnectToApp();
  ReleaseLaunchLock();
  if (!problem.empty()) {
    Log(problem);
    FailRequestIn(&g_unanswered, problem);
    ExitNow(1);
  }
  SendHello();
  WriteApp(g_unanswered.data(), g_unanswered.size());
  if (g_client_done) FinishApp();
}

}  // namespace

void RunHelper() {
  std::string problem = PlatformInit();
  if (problem.empty()) problem = ConnectToApp();
  ReleaseLaunchLock();
  if (!problem.empty()) FailFirstRequest(problem);

  SendHello();
  std::thread(CopyClientToApp).detach();
  // The app closes the connection when it quits, when assistants are turned
  // off, or when it has finished after the client did.
  for (int connections = 1; !CopyAppToClient(); connections++) {
    if (connections == kMaxConnections) {
      std::lock_guard<std::mutex> lock(g_mutex);
      FailRequestIn(&g_unanswered, kKeepsClosing);
      ExitNow(1);
    }
    ConnectAgain();
  }
  ExitNow(0);
}
