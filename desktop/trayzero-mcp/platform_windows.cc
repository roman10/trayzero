// Standard input and output are used as raw handles, so nothing translates
// line ends or encodings.
#include "platform.h"

#include <winsock2.h>
#include <windows.h>

#include <afunix.h>
#include <tlhelp32.h>

#include <cstring>
#include <vector>

#include "app_contract.h"
#include "windows_paths.h"

namespace {

std::wstring g_app_path;
std::wstring g_app_folder;
std::wstring g_lock_path;
std::string g_socket_path;
SOCKET g_socket = INVALID_SOCKET;
HANDLE g_lock = INVALID_HANDLE_VALUE;
HANDLE g_app = nullptr;

// Larger transfers are done in parts.
DWORD PartSize(size_t size) {
  constexpr size_t kMax = 1 << 20;
  return static_cast<DWORD>(size < kMax ? size : kMax);
}

bool WriteAll(HANDLE file, const char* data, size_t size) {
  while (size > 0) {
    DWORD written = 0;
    if (!WriteFile(file, data, PartSize(size), &written, nullptr)) return false;
    data += written;
    size -= written;
  }
  return true;
}

// The process that started this one, or 0.
DWORD ParentProcessId() {
  const HANDLE snapshot = CreateToolhelp32Snapshot(TH32CS_SNAPPROCESS, 0);
  if (snapshot == INVALID_HANDLE_VALUE) return 0;
  PROCESSENTRY32W entry = {};
  entry.dwSize = sizeof(entry);
  DWORD parent = 0;
  for (BOOL more = Process32FirstW(snapshot, &entry); more;
       more = Process32NextW(snapshot, &entry)) {
    if (entry.th32ProcessID == GetCurrentProcessId()) {
      parent = entry.th32ParentProcessID;
      break;
    }
  }
  CloseHandle(snapshot);
  return parent;
}

ULONGLONG StartTime(HANDLE process) {
  FILETIME created = {}, ended = {}, kernel = {}, user = {};
  if (!GetProcessTimes(process, &created, &ended, &kernel, &user)) return 0;
  return (static_cast<ULONGLONG>(created.dwHighDateTime) << 32) |
         created.dwLowDateTime;
}

}  // namespace

std::string PlatformInit() {
  WSADATA data;
  if (WSAStartup(MAKEWORD(2, 2), &data) != 0) {
    return "Trayzero can't open its connection: Windows Sockets is missing.";
  }
  g_app_folder = OwnFolder();
  g_app_path = g_app_folder + L"Trayzero.exe";
  if (GetFileAttributesW(g_app_path.c_str()) == INVALID_FILE_ATTRIBUTES) {
    return "trayzero-mcp must be run from Trayzero's own folder.";
  }
  const std::wstring folder = TrayzeroSocketDir();
  if (folder.empty()) {
    return "Trayzero can't open its connection: there is no private folder "
           "for it.";
  }
  g_socket_path = ToUtf8(folder) + "\\" TRAYZERO_SOCKET_NAME;
  g_lock_path = folder + L"\\" TEXT(TRAYZERO_LAUNCH_LOCK_NAME);
  if (g_socket_path.size() > kTrayzeroMaxSocketPathBytes) {
    return "Trayzero can't open its connection: the socket path is too long (" +
           g_socket_path + ").";
  }
  return "";
}

bool ConnectToSocket() {
  const SOCKET s = WSASocketW(AF_UNIX, SOCK_STREAM, 0, nullptr, 0,
                              WSA_FLAG_OVERLAPPED | WSA_FLAG_NO_HANDLE_INHERIT);
  if (s == INVALID_SOCKET) return false;
  sockaddr_un address = {};
  address.sun_family = AF_UNIX;
  memcpy(address.sun_path, g_socket_path.c_str(), g_socket_path.size() + 1);
  if (connect(s, reinterpret_cast<sockaddr*>(&address), sizeof(address)) != 0) {
    closesocket(s);
    return false;
  }
  if (g_socket != INVALID_SOCKET) closesocket(g_socket);
  g_socket = s;
  return true;
}

bool TryLaunchLock() {
  if (g_lock != INVALID_HANDLE_VALUE) return true;
  // Not shared: opening it is the lock, which ends with this process.
  g_lock = CreateFileW(g_lock_path.c_str(), GENERIC_WRITE, 0, nullptr,
                       OPEN_ALWAYS, FILE_ATTRIBUTE_NORMAL, nullptr);
  return g_lock != INVALID_HANDLE_VALUE ||
         GetLastError() != ERROR_SHARING_VIOLATION;
}

void ReleaseLaunchLock() {
  if (g_lock != INVALID_HANDLE_VALUE) CloseHandle(g_lock);
  g_lock = INVALID_HANDLE_VALUE;
}

bool StartApp() {
  Log("starting " + ToUtf8(g_app_path) + " in the background");
  if (g_app != nullptr) CloseHandle(g_app);
  g_app = nullptr;
  // Quoted: the path may hold spaces. It cannot hold quotes.
  const std::wstring command =
      L"\"" + g_app_path + L"\" " TEXT(TRAYZERO_BACKGROUND_FLAG);
  // Out of the client's job if it allows that, so the app and its database
  // outlive the client. No inherited handles: a client waiting for our output
  // to end would wait for the app.
  for (const DWORD flags : {static_cast<DWORD>(CREATE_BREAKAWAY_FROM_JOB),
                            static_cast<DWORD>(0)}) {
    std::vector<wchar_t> line(command.begin(), command.end());
    line.push_back(L'\0');
    STARTUPINFOW startup = {};
    startup.cb = sizeof(startup);
    PROCESS_INFORMATION process = {};
    if (CreateProcessW(g_app_path.c_str(), line.data(), nullptr, nullptr, FALSE,
                       flags, nullptr, g_app_folder.c_str(), &startup,
                       &process)) {
      CloseHandle(process.hThread);
      g_app = process.hProcess;
      return true;
    }
  }
  Log("Windows error " + std::to_string(GetLastError()));
  return false;
}

bool StartedAppEnded(int* exit_code) {
  if (WaitForSingleObject(g_app, 0) != WAIT_OBJECT_0) return false;
  DWORD code = 0;
  *exit_code = GetExitCodeProcess(g_app, &code) ? static_cast<int>(code) : -1;
  return true;
}

std::string ParentExecutablePath() {
  const HANDLE parent = OpenProcess(PROCESS_QUERY_LIMITED_INFORMATION, FALSE,
                                    ParentProcessId());
  if (parent == nullptr) return "";
  std::vector<wchar_t> buffer(32768);
  DWORD size = static_cast<DWORD>(buffer.size());
  std::string path;
  // A process younger than this one got the id of a parent that has ended.
  if (StartTime(parent) <= StartTime(GetCurrentProcess()) &&
      QueryFullProcessImageNameW(parent, 0, buffer.data(), &size)) {
    path = ToUtf8(std::wstring(buffer.data(), size));
  }
  CloseHandle(parent);
  return path;
}

size_t ReadClient(char* buffer, size_t size) {
  const HANDLE input = GetStdHandle(STD_INPUT_HANDLE);
  for (;;) {
    DWORD read = 0;
    if (!ReadFile(input, buffer, PartSize(size), &read, nullptr)) return 0;
    // A pipe ends with an error; nothing read means an empty write.
    if (read > 0 || GetFileType(input) != FILE_TYPE_PIPE) return read;
  }
}

size_t ReadApp(char* buffer, size_t size) {
  const int n = recv(g_socket, buffer, static_cast<int>(PartSize(size)), 0);
  return n > 0 ? static_cast<size_t>(n) : 0;
}

bool WriteClient(const char* data, size_t size) {
  return WriteAll(GetStdHandle(STD_OUTPUT_HANDLE), data, size);
}

bool WriteApp(const char* data, size_t size) {
  while (size > 0) {
    const int n = send(g_socket, data, static_cast<int>(PartSize(size)), 0);
    if (n <= 0) return false;
    data += n;
    size -= static_cast<size_t>(n);
  }
  return true;
}

void FinishApp() { shutdown(g_socket, SD_SEND); }

void Log(const std::string& message) {
  const std::string line = "trayzero-mcp: " + message + "\n";
  WriteAll(GetStdHandle(STD_ERROR_HANDLE), line.data(), line.size());
}

void ExitNow(int code) {
  // Not ExitProcess, which can wait for a thread blocked in a read.
  TerminateProcess(GetCurrentProcess(), static_cast<UINT>(code));
  for (;;) Sleep(INFINITE);
}

int WINAPI WinMain(HINSTANCE, HINSTANCE, LPSTR, int) { RunHelper(); }
