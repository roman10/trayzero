#include "linux_paths.h"

#include <errno.h>
#include <pwd.h>
#include <stdlib.h>
#include <sys/stat.h>
#include <unistd.h>

#include "app_identity.h"

namespace {

std::string Env(const char* name) {
  const char* value = getenv(name);
  return value == nullptr ? "" : value;
}

// The XDG spec says to ignore relative paths.
bool IsAbsolute(const std::string& path) {
  return !path.empty() && path[0] == '/';
}

bool Exists(const std::string& path) {
  struct stat info;
  return stat(path.c_str(), &info) == 0;
}

// A real folder, not a link, owned by this user and closed to others.
bool IsPrivateDir(const std::string& path) {
  struct stat info;
  return lstat(path.c_str(), &info) == 0 && S_ISDIR(info.st_mode) &&
         info.st_uid == geteuid() && (info.st_mode & 077) == 0;
}

std::string PrivateSubdir(const std::string& parent, const char* name) {
  const std::string path = parent + "/" + name;
  if (mkdir(path.c_str(), 0700) != 0 && errno != EEXIST) return "";
  return IsPrivateDir(path) ? path : "";
}

}  // namespace

std::string TrayzeroDataDir() {
  std::string base = Env("XDG_DATA_HOME");
  if (!IsAbsolute(base)) {
    std::string home = Env("HOME");
    if (!IsAbsolute(home)) {
      const struct passwd* user = getpwuid(geteuid());
      if (user == nullptr) return "";
      home = user->pw_dir;
    }
    base = home + "/.local/share";
  }
  const std::string current = base + "/" TRAYZERO_APP_ID;
#ifdef TRAYZERO_IDENTITY_PRODUCTION
  const std::string legacy = base + "/trayzero";
  if (!Exists(current) && Exists(legacy)) return legacy;
#endif
  return current;
}

bool MakePrivateDirs(const std::string& path) {
  for (size_t end = path.find('/', 1);; end = path.find('/', end + 1)) {
    const std::string part = path.substr(0, end);
    if (!Exists(part) && mkdir(part.c_str(), 0700) != 0 && errno != EEXIST) {
      return false;
    }
    if (end == std::string::npos) return true;
  }
}

std::string TrayzeroSocketDir() {
  // A client may start the helper with a bare environment, so look where
  // systemd and elogind put the folder too.
  const std::string candidates[] = {
      Env("XDG_RUNTIME_DIR"), "/run/user/" + std::to_string(geteuid())};
  for (const std::string& runtime : candidates) {
    if (!IsAbsolute(runtime) || !IsPrivateDir(runtime)) continue;
    const std::string dir = PrivateSubdir(runtime, TRAYZERO_RUNTIME_DIR);
    if (!dir.empty()) return dir;
  }
  const std::string data = TrayzeroDataDir();
  if (data.empty() || !MakePrivateDirs(data)) return "";
  return PrivateSubdir(data, "run");
}
