import '../../core/assistant_protocol.dart';

/// What an approved AI assistant app may do (ADR 0023 §3). Ordered: each
/// level includes the ones before it.
enum AssistantAccess {
  /// The read tools.
  read,

  /// The read tools and `capture` into the Inbox. The default.
  capture,

  /// The above, and the change tools. The person reviews every change,
  /// unless they chose otherwise for the app.
  change;

  /// Whether this level includes [needed].
  bool allows(AssistantAccess needed) => index >= needed.index;
}

/// Identifies an approved assistant app: the MCP `clientInfo.name` and,
/// when the `trayzero-mcp` helper reports it, the executable path of the
/// process that started the helper, with version numbers replaced by `*`
/// (ADR 0023 §3).
final class AssistantClientKey {
  const AssistantClientKey(this.name, [this.parentPath]);

  /// The key for a name as a client reports it: one line, of bounded length,
  /// since it is stored and shown to the person.
  factory AssistantClientKey.reported(String name, [String? parentPath]) {
    final line = name.replaceAll(RegExp(r'\s+'), ' ').trim();
    final short = String.fromCharCodes(line.runes.take(80));
    return AssistantClientKey(
      short.isEmpty ? 'Unknown app' : short,
      // Windows paths have backslashes.
      parentPath?.replaceAllMapped(
        RegExp(r'[^/\\]+'),
        (part) => _withoutVersion(part[0]!),
      ),
    );
  }

  /// Apps that install each version in its own folder or file
  /// (`…/claude/versions/2.1.339`) stay approved when they update.
  static String _withoutVersion(String part) =>
      RegExp(r'^v?\d+\.\d+[\w.+-]*$').hasMatch(part) ? '*' : part;

  final String name;
  final String? parentPath;

  /// The name people know the app by. MCP clients report technical names.
  String get displayName =>
      const {
        'claude-code': 'Claude Code',
        'claude-ai': 'Claude Desktop',
        'codex-mcp-client': 'Codex',
        'cursor-vscode': 'Cursor',
        'gemini-cli-mcp-client': 'Gemini CLI',
        trayzeroCliName: 'Trayzero CLI',
      }[name] ??
      name;

  /// The stored form: the name, then the path on a second line.
  String get value => parentPath == null ? name : '$name\n$parentPath';

  @override
  bool operator ==(Object other) =>
      other is AssistantClientKey && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => value;
}

/// An assistant app the person approved on this device.
final class AssistantClient {
  const AssistantClient({
    required this.key,
    required this.access,
    required this.approvedAt,
    this.lastUsedAt,
    this.asksFirst = true,
  });

  final AssistantClientKey key;
  final AssistantAccess access;
  final DateTime approvedAt;
  final DateTime? lastUsedAt;

  /// Whether the person reviews this app's changes before they are made. On
  /// with every approval, until they turn it off.
  final bool asksFirst;

  /// Whether this app's changes are made at once.
  bool get changesUnattended =>
      access.allows(AssistantAccess.change) && !asksFirst;

  String get name => key.displayName;
}
