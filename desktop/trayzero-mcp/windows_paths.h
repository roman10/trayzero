// Where the Windows app puts its socket, for the runner and trayzero-mcp,
// which must agree (ADR 0023, section 2).
#ifndef TRAYZERO_MCP_WINDOWS_PATHS_H_
#define TRAYZERO_MCP_WINDOWS_PATHS_H_

#include <string>

// `Trayzero\mcp` (test builds: their own name) in this user's local app data, made if needed. Its access
// list names this user only, and the socket inherits it: connecting to a Unix
// socket on Windows takes write access to its file. Unlike a named pipe it
// cannot be reached over the network. Returns "" if there is none.
std::wstring TrayzeroSocketDir();

std::string ToUtf8(const std::wstring& text);

// The folder of the running executable, with a trailing backslash, or "".
std::wstring OwnFolder();

#endif  // TRAYZERO_MCP_WINDOWS_PATHS_H_
