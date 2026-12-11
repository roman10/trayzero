import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/backup_service.dart';
import '../../application/sync/join_sync_space.dart';
import '../../application/sync/request_to_join.dart';
import '../../application/sync/safety_backup.dart';
import '../../application/sync/sync_providers.dart';
import '../../core/platform_capabilities.dart';
import '../../core/sync_location.dart';
import '../../domain/sync/sync_key.dart';
import '../../domain/sync/sync_problem.dart';
import '../../l10n/gen/app_localizations.dart';
import '../settings/backup_io.dart';
import 'pairing_code_text.dart';
import 'sync_key_scan_screen.dart';

/// Asks the devices already syncing through [location] to let this one in
/// (ADR 0020 §7), or takes the sync key instead. A device that holds data of
/// its own first chooses what happens to it (§9): merge it with the others',
/// or replace it with theirs after a backup. Pops `true` once joined.
class SyncJoinScreen extends ConsumerStatefulWidget {
  const SyncJoinScreen({
    super.key,
    required this.location,
    required this.deviceName,
  });

  final FolderLocation location;
  final String deviceName;

  @override
  ConsumerState<SyncJoinScreen> createState() => _SyncJoinScreenState();
}

/// Why joining stopped, when something specific can be said about it.
enum _Failure {
  generic,
  nothingToReplaceWith,
  notReadyYet,
  backupNotSaved,
  dataChanged,
}

_Failure _failureOf(Object error) => switch (error) {
  NothingToReplaceWith() => _Failure.nothingToReplaceWith,
  SpaceNotReadyYet() => _Failure.notReadyYet,
  BackupNotSaved() => _Failure.backupNotSaved,
  LocalDataChanged() => _Failure.dataChanged,
  _ => _Failure.generic,
};

class _SyncJoinScreenState extends ConsumerState<SyncJoinScreen> {
  static const _pollEvery = Duration(seconds: 2);

  JoinRequest? _request;
  JoinProgress? _progress;
  Timer? _timer;
  bool _joined = false;
  _Failure? _failure;

  /// Whether this device holds data of its own, once known.
  bool? _holdsData;

  /// Whether the person chose to replace it, rather than merge.
  bool _replace = false;
  bool _decided = false;

  /// Where the backup made before replacing went.
  BackupPlace? _backedUpTo;

  @override
  void initState() {
    super.initState();
    unawaited(_begin());
  }

  @override
  void dispose() {
    _timer?.cancel();
    if (!_joined) unawaited(_request?.cancel());
    super.dispose();
  }

  /// Nothing to decide for a device without data of its own; else the person
  /// chooses first, and no request is made until they have.
  Future<void> _begin() async {
    var holds = true; // Ask when it cannot be told.
    try {
      holds = await ref.read(syncStoreProvider).holdsData();
    } on Object {
      // Asking is the safe answer.
    }
    if (!mounted) return;
    setState(() {
      _holdsData = holds;
      _decided = !holds;
    });
    if (!holds) await _start();
  }

  Future<void> _decide() async {
    if (_replace && !await _confirmReplace()) return;
    if (!mounted) return;
    setState(() => _decided = true);
    await _start();
  }

  Future<bool> _confirmReplace() async {
    final l10n = AppLocalizations.of(context);
    final folder = ref.read(safetyBackupProvider).folder;
    final where = folder != null
        ? l10n.syncReplaceBackupFolder(folder.label)
        : isDesktop
        ? l10n.syncReplaceBackupFile
        : l10n.syncReplaceBackupShare;
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            scrollable: true,
            title: Text(l10n.syncReplaceTitle),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.syncReplaceBody),
                const SizedBox(height: 12),
                Text(where),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(l10n.cancel),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.error,
                  foregroundColor: Theme.of(context).colorScheme.onError,
                ),
                onPressed: () => Navigator.pop(context, true),
                child: Text(l10n.syncReplaceAction),
              ),
            ],
          ),
        ) ??
        false;
  }

  /// What joining does with this device's data: nothing special to merge it
  /// (the default), or the backup then replacing.
  JoinMode get _mode => _holdsData == true && _replace
      ? JoinMode.replace(backUp: _backUp)
      : const JoinMode.merge();

  /// Saves this device's data before it is replaced: to the backup folder
  /// when there is one, else where the person chooses. Throws when that did
  /// not happen, so nothing is replaced.
  Future<void> _backUp() async {
    if (!mounted) throw const BackupNotSaved();
    final place = await ref.read(safetyBackupProvider)(
      saveAsFile: () async {
        if (isDesktop) {
          return saveDesktopBackup(context, ref, includeTrash: true);
        }
        final box = context.findRenderObject() as RenderBox?;
        final origin = box != null && box.hasSize
            ? box.localToGlobal(Offset.zero) & box.size
            : null;
        return ref
            .read(backupServiceProvider)
            .shareBackup(sharePositionOrigin: origin, includeTrash: true);
      },
      confirmSaved: isDesktop ? null : _confirmSaved,
    );
    _backedUpTo = place;
  }

  /// Asks whether the shared backup really was saved: the share sheet
  /// cannot tell, and what follows removes the only other copy.
  Future<bool> _confirmSaved() async {
    if (!mounted) return false;
    final l10n = AppLocalizations.of(context);
    return await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            scrollable: true,
            title: Text(l10n.syncReplaceSavedTitle),
            content: Text(l10n.syncReplaceSavedBody),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(l10n.syncReplaceSavedNo),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(l10n.syncReplaceSavedYes),
              ),
            ],
          ),
        ) ??
        false;
  }

  /// Withdraws the current request. True when this device joined anyway.
  Future<bool> _withdraw() async {
    _timer?.cancel();
    final request = _request;
    _request = null;
    return await request?.cancel() ?? false;
  }

  Future<void> _start() async {
    setState(() {
      _progress = null;
      _failure = null;
    });
    try {
      if (await _withdraw()) return _done();
      final request = await ref.read(requestToJoinProvider)(
        widget.location,
        deviceName: widget.deviceName,
        mode: _mode,
      );
      if (!mounted) {
        unawaited(request.cancel());
        return;
      }
      _request = request;
      _timer = Timer.periodic(_pollEvery, (_) => unawaited(_poll()));
      await _poll();
    } on Object {
      if (mounted) setState(() => _failure = _Failure.generic);
    }
  }

  /// Tries again: the same request when the key was already granted and only
  /// something about this device stopped it, else a new one.
  Future<void> _retry() async {
    if (_request != null && _failure != _Failure.generic) {
      setState(() => _failure = null);
      _timer = Timer.periodic(_pollEvery, (_) => unawaited(_poll()));
      await _poll();
    } else {
      await _start();
    }
  }

  void _done() {
    _joined = true;
    if (mounted) Navigator.pop(context, true);
  }

  Future<void> _poll() async {
    final request = _request;
    if (request == null) return;
    try {
      final progress = await request.poll();
      if (!mounted) return;
      if (progress is JoinedSpaceNow || progress is JoinDeclined) {
        _timer?.cancel();
      }
      setState(() {
        _progress = progress;
        _joined = progress is JoinedSpaceNow;
      });
    } on Object catch (error) {
      _timer?.cancel();
      if (mounted) setState(() => _failure = _failureOf(error));
    }
  }

  Future<void> _useKey() async {
    // One way in at a time: the request goes before the key is tried.
    if (await _withdraw()) return _done();
    if (!mounted) return;
    final mode = _mode;
    final joined = await showDialog<bool>(
      context: context,
      builder: (_) => _KeyDialog(
        join: (key) async {
          await ref.read(joinSyncSpaceProvider)(
            widget.location,
            key,
            deviceName: widget.deviceName,
            mode: mode,
          );
        },
      ),
    );
    if (joined == true) {
      // Replacing says where the backup went before it lets the person go.
      if (_backedUpTo == null) return _done();
      setState(() {
        _joined = true;
        _progress = const JoinedSpaceNow();
      });
    } else if (mounted) {
      unawaited(_start());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    if (!_decided) return _buildChoice(context);
    final progress = _progress;
    final failure = _failure;
    final Widget body = switch (progress) {
      _ when failure != null => Text(switch (failure) {
        _Failure.generic => l10n.syncActionFailed,
        _Failure.nothingToReplaceWith => l10n.syncReplaceNothing,
        _Failure.notReadyYet => l10n.syncReplaceNotReady,
        _Failure.backupNotSaved => l10n.syncReplaceNoBackup,
        _Failure.dataChanged => l10n.syncReplaceChanged,
      }, style: theme.textTheme.bodyLarge),
      null || WaitingForMember() => Column(
        children: [
          const LinearProgressIndicator(),
          const SizedBox(height: 24),
          Text(l10n.syncJoinWaiting, style: theme.textTheme.bodyLarge),
        ],
      ),
      ConfirmCodeOnMember(:final code) => Column(
        children: [
          PairingCodeText(code),
          const SizedBox(height: 16),
          Text(l10n.syncJoinCompareCode, style: theme.textTheme.bodyLarge),
        ],
      ),
      JoinDeclined() => Text(
        l10n.syncJoinDeclined,
        style: theme.textTheme.bodyLarge,
      ),
      JoinedSpaceNow() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.syncJoined, style: theme.textTheme.bodyLarge),
          if (_backedUpTo case final place?) ...[
            const SizedBox(height: 16),
            Text(switch (place) {
              BackupInFolder(:final label) => l10n.syncReplacedInFolder(label),
              BackupSavedByPerson() => l10n.syncReplacedSaved,
            }, style: theme.textTheme.bodyLarge),
          ],
        ],
      ),
    };
    final settled = failure != null || progress is JoinDeclined;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.syncJoinTitle)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          body,
          const SizedBox(height: 32),
          if (_joined)
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.done),
            )
          else ...[
            if (settled)
              FilledButton(onPressed: _retry, child: Text(l10n.retry)),
            TextButton(onPressed: _useKey, child: Text(l10n.syncJoinWithKey)),
          ],
        ],
      ),
    );
  }

  /// Merge or replace: asked before any request is made, because the answer
  /// decides what happens the moment the key arrives.
  Widget _buildChoice(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.syncJoinTitle)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          if (_holdsData == null)
            const LinearProgressIndicator()
          else ...[
            Text(l10n.syncJoinHasData, style: theme.textTheme.bodyLarge),
            const SizedBox(height: 16),
            RadioGroup<bool>(
              groupValue: _replace,
              onChanged: (value) => setState(() => _replace = value ?? false),
              child: Column(
                children: [
                  RadioListTile<bool>(
                    dense: isDesktop,
                    contentPadding: EdgeInsets.zero,
                    value: false,
                    title: Text(l10n.syncJoinMerge),
                    subtitle: Text(l10n.syncJoinMergeHelp),
                  ),
                  RadioListTile<bool>(
                    dense: isDesktop,
                    contentPadding: EdgeInsets.zero,
                    value: true,
                    title: Text(l10n.syncJoinReplace),
                    subtitle: Text(l10n.syncJoinReplaceHelp),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: _decide, child: Text(l10n.next)),
          ],
        ],
      ),
    );
  }
}

class _KeyDialog extends ConsumerStatefulWidget {
  const _KeyDialog({required this.join});
  final Future<void> Function(SyncKey key) join;

  @override
  ConsumerState<_KeyDialog> createState() => _KeyDialogState();
}

class _KeyDialogState extends ConsumerState<_KeyDialog> {
  final _text = TextEditingController();
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _joinTyped() {
    if (_busy) return;
    final SyncKey key;
    try {
      key = SyncKey.parse(_text.text);
    } on FormatException {
      setState(() => _error = AppLocalizations.of(context).syncKeyInvalid);
      return;
    }
    unawaited(_join(key));
  }

  /// A scanned key goes the way a typed one does.
  Future<void> _scan(SyncKeyScanner scanner) async {
    if (_busy) return;
    final key = await scanner(context);
    if (key != null && mounted) await _join(key);
  }

  Future<void> _join(SyncKey key) async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.join(key);
      if (mounted) Navigator.pop(context, true);
    } on WrongSyncKey {
      if (mounted) setState(() => _error = l10n.syncKeyWrong);
    } on NewerSyncFormat {
      if (mounted) setState(() => _error = l10n.syncNewerFormat);
    } on Object catch (error) {
      if (mounted) {
        setState(
          () => _error = switch (_failureOf(error)) {
            _Failure.nothingToReplaceWith => l10n.syncReplaceNothing,
            _Failure.notReadyYet => l10n.syncReplaceNotReady,
            _Failure.backupNotSaved => l10n.syncReplaceNoBackup,
            _Failure.dataChanged => l10n.syncReplaceChanged,
            _Failure.generic => l10n.syncActionFailed,
          },
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scanner = ref.watch(syncKeyScannerProvider);
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.syncJoinWithKey),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _text,
            enabled: !_busy,
            autofocus: true,
            autocorrect: false,
            enableSuggestions: false,
            textCapitalization: TextCapitalization.characters,
            maxLines: 3,
            minLines: 1,
            decoration: InputDecoration(
              labelText: l10n.syncKeyFieldLabel,
              errorText: _error,
              errorMaxLines: 3,
            ),
            onSubmitted: (_) => _joinTyped(),
          ),
          if (scanner != null)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: _busy ? null : () => _scan(scanner),
                icon: const Icon(Icons.qr_code_scanner),
                label: Text(l10n.syncScanKey),
              ),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.pop(context, false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _busy ? null : _joinTyped,
          child: Text(l10n.syncJoinAction),
        ),
      ],
    );
  }
}
