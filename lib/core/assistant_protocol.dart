/// What the desktop app's assistant server and the `trayzero` command agree
/// on beyond MCP itself (ADR 0028). Plain Dart: the command is compiled
/// without Flutter.
library;

/// The name the `trayzero` command reports in `initialize`.
const trayzeroCliName = 'trayzero-cli';

/// The `_meta` key of a failed tool result that holds an [AssistantErrorCode]
/// name, for a client that shows its own message. The text stays the
/// explanation for assistants.
const assistantErrorKey = 'app.trayzero/error';

enum AssistantErrorCode {
  /// The person did not allow the app, or took its access away.
  notAllowed,

  /// The app's access does not include this tool.
  accessTooLow,

  /// No visible context has the id or name given.
  unknownContext,
}
