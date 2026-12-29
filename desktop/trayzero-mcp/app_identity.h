// The names that keep the everyday app and test builds apart. One of
// TRAYZERO_IDENTITY_{PRODUCTION,DEV,QA} is set by ../app_identity.cmake. Also
// read by the Windows resource compiler, so preprocessor lines only.
#ifndef TRAYZERO_MCP_APP_IDENTITY_H_
#define TRAYZERO_MCP_APP_IDENTITY_H_

#if defined(TRAYZERO_IDENTITY_PRODUCTION)
#define TRAYZERO_APP_NAME "Trayzero"
#define TRAYZERO_APP_ID "app.cleartray"
#define TRAYZERO_RUNTIME_DIR "trayzero"
#define TRAYZERO_HELPER_NAME "trayzero-mcp"
#elif defined(TRAYZERO_IDENTITY_DEV)
#define TRAYZERO_APP_NAME "Trayzero Dev"
#define TRAYZERO_APP_ID "app.cleartray.dev"
#define TRAYZERO_RUNTIME_DIR "trayzero-dev"
#define TRAYZERO_HELPER_NAME "trayzero-mcp-qa"
#elif defined(TRAYZERO_IDENTITY_QA)
#define TRAYZERO_APP_NAME "Trayzero QA"
#define TRAYZERO_APP_ID "app.cleartray.qa"
#define TRAYZERO_RUNTIME_DIR "trayzero-qa"
#define TRAYZERO_HELPER_NAME "trayzero-mcp-qa"
#else
#error Call trayzero_use_identity for this target
#endif

#define TRAYZERO_WIDEN_(text) L##text
#define TRAYZERO_WIDEN(text) TRAYZERO_WIDEN_(text)

#endif  // TRAYZERO_MCP_APP_IDENTITY_H_
