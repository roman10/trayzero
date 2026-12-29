import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/assistant/assistant_setup.dart';
import '../../infrastructure/assistant_setup_launcher.dart';
import '../../l10n/gen/app_localizations.dart';
import '../settings/settings_tiles.dart';
import 'assistant_guide.dart';

enum _App { claudeCode, codex, claudeDesktop, cursor, other }

/// How an install went, for the person.
typedef _InstallResult = ({String text, bool failed});

/// Mock screen 2: setup per app, built from the helper's path. Claude Desktop
/// and Cursor take it from a button; every app can be set up by hand.
class AssistantConnectApp extends ConsumerStatefulWidget {
  const AssistantConnectApp({required this.helperPath, super.key});

  final String? helperPath;

  @override
  ConsumerState<AssistantConnectApp> createState() =>
      _AssistantConnectAppState();
}

class _AssistantConnectAppState extends ConsumerState<AssistantConnectApp> {
  _App _app = _App.claudeCode;

  /// The save dialog or the other app is opening.
  bool _installing = false;

  /// For [_app]; cleared when another is picked.
  _InstallResult? _result;
  bool _byHand = false;

  static String _name(_App app, AppLocalizations l10n) => switch (app) {
    _App.claudeCode => 'Claude Code',
    _App.codex => 'Codex',
    _App.claudeDesktop => 'Claude Desktop',
    _App.cursor => 'Cursor',
    _App.other => l10n.assistantsOtherApp,
  };

  bool get _hasInstaller => switch (_app) {
    _App.claudeDesktop => claudeDesktopTakesBundles(defaultTargetPlatform),
    _App.cursor => true,
    _ => false,
  };

  Future<void> _install(String helper) async {
    final app = _app;
    final l10n = AppLocalizations.of(context);
    setState(() {
      _installing = true;
      _result = null;
    });
    final result = app == _App.cursor
        ? await _addToCursor(helper, l10n)
        : await _installInClaudeDesktop(helper, l10n);
    if (!mounted) return;
    setState(() {
      _installing = false;
      if (app != _app) return;
      _result = result;
      if (result != null && result.failed) _byHand = true;
    });
  }

  Future<_InstallResult> _addToCursor(
    String helper,
    AppLocalizations l10n,
  ) async {
    final name = _name(_App.cursor, l10n);
    final opened = await _succeeds(
      () => ref
          .read(assistantSetupLauncherProvider)
          .openLink(cursorInstallLink(helper)),
    );
    return opened
        ? (text: l10n.assistantsSetupFinish(name), failed: false)
        : (text: l10n.assistantsSetupNotFound(name), failed: true);
  }

  /// Null when the person cancels the save dialog.
  Future<_InstallResult?> _installInClaudeDesktop(
    String helper,
    AppLocalizations l10n,
  ) async {
    final launcher = ref.read(assistantSetupLauncherProvider);
    final name = _name(_App.claudeDesktop, l10n);
    if (!await _succeeds(launcher.claudeDesktopInstalled)) {
      return (text: l10n.assistantsSetupNotFound(name), failed: true);
    }
    final String? path;
    try {
      final info = await ref.read(packageInfoProvider.future);
      final icon = await rootBundle.load('assets/icon/trayzero-1024.png');
      path = await launcher.saveBundle(
        claudeDesktopBundle(
          helper: helper,
          version: info.version,
          platform: defaultTargetPlatform,
          icon: Uint8List.sublistView(icon),
        ),
        title: l10n.assistantsInstallClaudeDesktop,
      );
    } on Exception {
      return (text: l10n.assistantsSetupNotSaved, failed: true);
    }
    if (path == null) return null;
    final saved = path;
    return await _succeeds(() => launcher.openInClaudeDesktop(saved))
        ? (text: l10n.assistantsSetupFinish(name), failed: false)
        : (text: l10n.assistantsSetupNotOpened, failed: true);
  }

  /// A platform error counts as no.
  static Future<bool> _succeeds(Future<bool> Function() action) async {
    try {
      return await action();
    } on Exception {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final helper = widget.helperPath;
    final quiet = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );

    Widget step(int n, String title, Widget body) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 13,
            backgroundColor: scheme.primaryContainer,
            child: Text(
              '$n',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: scheme.onPrimaryContainer,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 3, bottom: 6),
                  child: Text(title, style: theme.textTheme.titleSmall),
                ),
                body,
              ],
            ),
          ),
        ],
      ),
    );

    return SettingsGroup(
      label: l10n.assistantsConnectHeading,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.assistantsConnectIntro),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final app in _App.values)
                    ChoiceChip(
                      key: ValueKey('assistant-app-${app.name}'),
                      label: Text(_name(app, l10n)),
                      selected: app == _app,
                      onSelected: (_) => setState(() {
                        if (app == _app) return;
                        _app = app;
                        _result = null;
                        _byHand = false;
                      }),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              step(
                1,
                _hasInstaller
                    ? l10n.assistantsSetupAdd(_name(_app, l10n))
                    : switch (_app) {
                        _App.claudeCode ||
                        _App.codex => l10n.assistantsStepRunInTerminal,
                        _ => l10n.assistantsStepAddConfig,
                      },
                helper == null
                    ? Text(l10n.assistantsNoHelper)
                    : _hasInstaller
                    ? _installer(helper, l10n, quiet)
                    : _manualSetup(helper, l10n, quiet),
              ),
              step(2, l10n.assistantsStepAsk, Text(l10n.assistantsStepAskBody)),
              step(
                3,
                l10n.assistantsStepApprove,
                Text(l10n.assistantsStepApproveBody),
              ),
              const SizedBox(height: 4),
              Text(l10n.assistantsSetupMoved, style: quiet),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: () => openAssistantsGuide(ref),
                  icon: const Icon(Icons.open_in_new, size: 16),
                  label: Text(l10n.assistantsSetupHelp),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// A button that hands the setup to the app, and the same setup by hand.
  Widget _installer(String helper, AppLocalizations l10n, TextStyle? quiet) {
    final theme = Theme.of(context);
    final (label, hint) = _app == _App.cursor
        ? (l10n.assistantsAddToCursor, l10n.assistantsAddToCursorHint)
        : (
            l10n.assistantsInstallClaudeDesktop,
            l10n.assistantsInstallClaudeDesktopHint,
          );
    final result = _result;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FilledButton(
          onPressed: _installing ? null : () => _install(helper),
          child: Text(label),
        ),
        const SizedBox(height: 6),
        Text(hint, style: quiet),
        if (result != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Semantics(
              liveRegion: true,
              child: Text(
                result.text,
                style: result.failed
                    ? TextStyle(color: theme.colorScheme.error)
                    : null,
              ),
            ),
          ),
        if (_byHand) ...[
          const SizedBox(height: 14),
          Text(l10n.assistantsSetupByHand, style: theme.textTheme.titleSmall),
          const SizedBox(height: 6),
          _manualSetup(helper, l10n, quiet),
        ] else
          TextButton(
            onPressed: () => setState(() => _byHand = true),
            child: Text(l10n.assistantsSetupByHand),
          ),
      ],
    );
  }

  /// A command or config entry to copy, and where it goes.
  Widget _manualSetup(String helper, AppLocalizations l10n, TextStyle? quiet) {
    final hint = switch (_app) {
      _App.claudeCode => l10n.assistantsHintClaudeCode,
      _App.codex => l10n.assistantsHintCodex,
      _App.claudeDesktop => l10n.assistantsHintClaudeDesktop,
      _App.cursor => l10n.assistantsHintCursor,
      _App.other => l10n.assistantsHintOther,
    };
    final command = switch (_app) {
      _App.claudeCode => claudeCodeCommand,
      _App.codex => codexCommand,
      _ => null,
    };
    // Shells that take the same command share one.
    final setups = <String, SetupShell?>{};
    if (command == null) {
      setups[mcpServersJson(helper)] = null;
    } else {
      for (final shell in SetupShell.of(defaultTargetPlatform)) {
        setups.putIfAbsent(command(helper, shell), () => shell);
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final MapEntry(key: text, value: shell) in setups.entries) ...[
          if (shell != null && setups.length > 1)
            Text(shell.label, style: quiet),
          _CopyableCode(text: text),
          const SizedBox(height: 6),
        ],
        Text(hint, style: quiet),
      ],
    );
  }
}

class _CopyableCode extends StatelessWidget {
  const _CopyableCode({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
            child: SelectableText(
              text,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12.5),
            ),
          ),
        ),
        const SizedBox(width: 8),
        OutlinedButton(
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: text));
            if (!context.mounted) return;
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(l10n.assistantsCopied)));
          },
          child: Text(l10n.assistantsCopy),
        ),
      ],
    );
  }
}
