// The little JSON trayzero-mcp needs: quoting a path for the hello line, and
// finding a request's id so an error can answer it.
#ifndef TRAYZERO_MCP_JSON_RPC_H_
#define TRAYZERO_MCP_JSON_RPC_H_

#include <string>

// [utf8] as a JSON string, quotes included. Bytes that are not valid UTF-8
// become U+FFFD, since JSON text must be UTF-8.
std::string JsonString(const std::string& utf8);

// The id of the JSON-RPC request in [line], as written there (`7`, `"a"`), or
// "" if [line] is not a request: a notification, a response, or not JSON.
std::string RequestId(const std::string& line);

// The error response to request [id], with its newline.
std::string ErrorReply(const std::string& id, const std::string& message);

#endif  // TRAYZERO_MCP_JSON_RPC_H_
