// What trayzero-mcp needs from the operating system, implemented in
// platform_linux.cc and platform_windows.cc. The rest is shared (main.cc).
#ifndef TRAYZERO_MCP_PLATFORM_H_
#define TRAYZERO_MCP_PLATFORM_H_

#include <cstddef>
#include <string>

// Finds the app and the socket. Returns "" or why that failed, for the person.
std::string PlatformInit();

// Connects to the running app, in place of an earlier connection; false if
// nothing answers.
bool ConnectToSocket();

// Takes the lock that lets one helper at a time start the app. True once
// held, also on later calls, or if no lock can be made.
bool TryLaunchLock();
void ReleaseLaunchLock();

// Starts the app in the background; false if it could not be started.
bool StartApp();
// Whether the app StartApp() started has ended, and its exit code.
bool StartedAppEnded(int* exit_code);

// The executable that started this helper (the MCP client), or "".
std::string ParentExecutablePath();

// Blocking reads: the bytes read, or 0 at the end of the stream or on error.
size_t ReadClient(char* buffer, size_t size);
size_t ReadApp(char* buffer, size_t size);

// Write everything; false on error.
bool WriteClient(const char* data, size_t size);
bool WriteApp(const char* data, size_t size);

// Tells the app the client finished; its replies can still arrive.
void FinishApp();

// Diagnostics for the client's log.
void Log(const std::string& message);

// Ends the process at once, whatever other threads do.
[[noreturn]] void ExitNow(int code);

// The helper itself (main.cc), for each platform's entry point.
[[noreturn]] void RunHelper();

#endif  // TRAYZERO_MCP_PLATFORM_H_
