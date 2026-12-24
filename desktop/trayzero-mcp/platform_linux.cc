#include "platform.h"

#include <errno.h>
#include <fcntl.h>
#include <limits.h>
#include <poll.h>
#include <signal.h>
#include <stdlib.h>
#include <string.h>
#include <sys/file.h>
#include <sys/socket.h>
#include <sys/time.h>
#include <sys/un.h>
#include <sys/wait.h>
#include <unistd.h>

#include "app_contract.h"
#include "linux_paths.h"

namespace {

std::string g_app_path;
std::string g_socket_path;
std::string g_lock_path;
int g_socket = -1;
int g_lock = -1;
pid_t g_app = -1;

std::string LinkTarget(const std::string& link) {
  char buffer[PATH_MAX];
  const ssize_t n = readlink(link.c_str(), buffer, sizeof(buffer));
  if (n <= 0) return "";
  std::string target(buffer, static_cast<size_t>(n));
  // An executable replaced by an update while it runs.
  const std::string deleted = " (deleted)";
  if (target.size() > deleted.size() &&
      target.compare(target.size() - deleted.size(), deleted.size(),
                     deleted) == 0) {
    target.resize(target.size() - deleted.size());
  }
  return target;
}

// After a failed read or write: true if it should be tried again. A client
// may hand us non-blocking pipes; wait until [fd] is ready for [events].
bool ShouldRetry(int fd, short events) {
  if (errno == EINTR) return true;
  if (errno != EAGAIN) return false;
  struct pollfd p = {fd, events, 0};
  return poll(&p, 1, -1) >= 0 || errno == EINTR;
}

size_t ReadSome(int fd, char* buffer, size_t size) {
  for (;;) {
    const ssize_t n = read(fd, buffer, size);
    if (n >= 0) return static_cast<size_t>(n);
    if (!ShouldRetry(fd, POLLIN)) return 0;
  }
}

bool WriteAll(int fd, const char* data, size_t size) {
  while (size > 0) {
    const ssize_t n = write(fd, data, size);
    if (n < 0 && ShouldRetry(fd, POLLOUT)) continue;
    if (n <= 0) return false;
    data += n;
    size -= static_cast<size_t>(n);
  }
  return true;
}

// Variables a packaged client (an AppImage, a snap) sets for its own
// libraries and folders. Trayzero must start as it does from the app menu.
void DropClientEnvironment() {
  for (const char* name :
       {"LD_LIBRARY_PATH", "LD_PRELOAD", "GTK_PATH", "GTK_EXE_PREFIX",
        "GTK_DATA_PREFIX", "GTK_IM_MODULE_FILE", "GDK_PIXBUF_MODULE_FILE",
        "GDK_PIXBUF_MODULEDIR", "GIO_MODULE_DIR", "GSETTINGS_SCHEMA_DIR",
        "GST_PLUGIN_SYSTEM_PATH", "GST_PLUGIN_SYSTEM_PATH_1_0", "LOCPATH"}) {
    unsetenv(name);
  }
  const char* data = getenv("XDG_DATA_HOME");
  if (data != nullptr && strstr(data, "/snap/") != nullptr) {
    unsetenv("XDG_DATA_HOME");
  }
}

[[noreturn]] void ExecApp() {
  // Its own session, so a client that ends its process group leaves the app
  // and its database alone. None of our descriptors: a client waiting for our
  // output to end would wait for the app.
  setsid();
  signal(SIGPIPE, SIG_DFL);
  const int null = open("/dev/null", O_RDWR);
  if (null >= 0) {
    dup2(null, STDIN_FILENO);
    dup2(null, STDOUT_FILENO);
    dup2(null, STDERR_FILENO);
  }
  const long open_max = sysconf(_SC_OPEN_MAX);
  const int limit = open_max > 0 && open_max < 65536 ? int(open_max) : 65536;
  for (int fd = STDERR_FILENO + 1; fd < limit; fd++) close(fd);
  if (chdir("/") != 0) _exit(127);
  execl(g_app_path.c_str(), g_app_path.c_str(), TRAYZERO_BACKGROUND_FLAG,
        static_cast<char*>(nullptr));
  _exit(127);
}

}  // namespace

std::string PlatformInit() {
  signal(SIGPIPE, SIG_IGN);
  DropClientEnvironment();
  const std::string self = LinkTarget("/proc/self/exe");
  g_app_path = self.substr(0, self.rfind('/') + 1) + "trayzero";
  if (access(g_app_path.c_str(), X_OK) != 0) {
    return "trayzero-mcp must be run from Trayzero's own folder.";
  }
  const std::string dir = TrayzeroSocketDir();
  if (dir.empty()) {
    return "Trayzero can't open its connection: there is no private folder "
           "for it.";
  }
  g_socket_path = dir + "/" TRAYZERO_SOCKET_NAME;
  g_lock_path = dir + "/" TRAYZERO_LAUNCH_LOCK_NAME;
  if (g_socket_path.size() > kTrayzeroMaxSocketPathBytes) {
    return "Trayzero can't open its connection: the socket path is too long (" +
           g_socket_path + ").";
  }
  return "";
}

bool ConnectToSocket() {
  const int fd = socket(AF_UNIX, SOCK_STREAM | SOCK_CLOEXEC, 0);
  if (fd < 0) return false;
  // Connecting blocks while an app that hangs has a full queue.
  struct timeval limit = {1, 0};
  setsockopt(fd, SOL_SOCKET, SO_SNDTIMEO, &limit, sizeof(limit));
  struct sockaddr_un address = {};
  address.sun_family = AF_UNIX;
  memcpy(address.sun_path, g_socket_path.c_str(), g_socket_path.size() + 1);
  struct ucred peer = {};
  socklen_t size = sizeof(peer);
  if (connect(fd, reinterpret_cast<struct sockaddr*>(&address),
              sizeof(address)) != 0 ||
      getsockopt(fd, SOL_SOCKET, SO_PEERCRED, &peer, &size) != 0 ||
      peer.uid != geteuid()) {
    close(fd);
    return false;
  }
  limit.tv_sec = 0;
  setsockopt(fd, SOL_SOCKET, SO_SNDTIMEO, &limit, sizeof(limit));
  if (g_socket >= 0) close(g_socket);
  g_socket = fd;
  return true;
}

bool TryLaunchLock() {
  if (g_lock < 0) {
    g_lock = open(g_lock_path.c_str(), O_RDWR | O_CREAT | O_CLOEXEC, 0600);
    if (g_lock < 0) return true;
  }
  return flock(g_lock, LOCK_EX | LOCK_NB) == 0 || errno != EWOULDBLOCK;
}

void ReleaseLaunchLock() {
  if (g_lock >= 0) close(g_lock);
  g_lock = -1;
}

bool StartApp() {
  Log("starting " + g_app_path + " in the background");
  g_app = fork();
  if (g_app == 0) ExecApp();
  return g_app > 0;
}

bool StartedAppEnded(int* exit_code) {
  int status = 0;
  const pid_t ended = waitpid(g_app, &status, WNOHANG);
  if (ended == 0 || (ended < 0 && errno == EINTR)) return false;
  if (ended != g_app) {
    *exit_code = -1;
  } else if (WIFSIGNALED(status)) {
    *exit_code = 128 + WTERMSIG(status);  // As a shell reports a crash.
  } else {
    *exit_code = WEXITSTATUS(status);
  }
  return true;
}

std::string ParentExecutablePath() {
  return LinkTarget("/proc/" + std::to_string(getppid()) + "/exe");
}

size_t ReadClient(char* buffer, size_t size) {
  return ReadSome(STDIN_FILENO, buffer, size);
}

size_t ReadApp(char* buffer, size_t size) {
  return ReadSome(g_socket, buffer, size);
}

bool WriteClient(const char* data, size_t size) {
  return WriteAll(STDOUT_FILENO, data, size);
}

bool WriteApp(const char* data, size_t size) {
  return WriteAll(g_socket, data, size);
}

void FinishApp() { shutdown(g_socket, SHUT_WR); }

void Log(const std::string& message) {
  const std::string line = "trayzero-mcp: " + message + "\n";
  WriteAll(STDERR_FILENO, line.data(), line.size());
}

void ExitNow(int code) { _exit(code); }

int main() { RunHelper(); }
