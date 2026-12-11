// What trayzero-mcp and the Linux and Windows runners agree on (ADR 0023,
// section 2). macOS has its own contract, shaped by the App Sandbox.
#ifndef TRAYZERO_MCP_APP_CONTRACT_H_
#define TRAYZERO_MCP_APP_CONTRACT_H_

#include <cstddef>

// The helper starts the app with this argument: run without a window, for an
// AI assistant.
#define TRAYZERO_BACKGROUND_FLAG "--assistant-background"

#define TRAYZERO_SOCKET_NAME "mcp.sock"

// Held by the one helper that is starting the app.
#define TRAYZERO_LAUNCH_LOCK_NAME "launch.lock"

// How a background start that does not become the running app ends. It ends
// before the app opens a window, its database or the Flutter engine.
enum TrayzeroExitCode {
  // AI assistants are turned off in Settings.
  kTrayzeroExitTurnedOff = 40,
  // Another copy has the data open: it is running, starting or quitting.
  kTrayzeroExitAlreadyRunning = 41,
  // No display to connect to (Linux).
  kTrayzeroExitNoDisplay = 42,
  // This copy of the app cannot offer AI assistants; Settings says why.
  kTrayzeroExitUnavailable = 43,
};

// Largest path `sockaddr_un.sun_path` holds on Linux and Windows, leaving
// room for the NUL.
constexpr size_t kTrayzeroMaxSocketPathBytes = 107;

#endif  // TRAYZERO_MCP_APP_CONTRACT_H_
