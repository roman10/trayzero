// Where the Linux app keeps its data and its socket, for the runner and
// trayzero-mcp, which must agree (ADR 0023, section 2).
#ifndef TRAYZERO_MCP_LINUX_PATHS_H_
#define TRAYZERO_MCP_LINUX_PATHS_H_

#include <string>

// The folder with the database, as path_provider_linux chooses it; "" if this
// user has no home. Not created here.
std::string TrayzeroDataDir();

// Makes [path] and its parents, for this user only.
bool MakePrivateDirs(const std::string& path);

// The folder for the socket, made if needed: `trayzero` (test builds: their own name) in the runtime folder
// of this login, or `run` in the data folder without one. Only a folder that
// is this user's and closed to others is used, so nobody can wait there in
// the app's place. Returns "" if there is none.
std::string TrayzeroSocketDir();

#endif  // TRAYZERO_MCP_LINUX_PATHS_H_
