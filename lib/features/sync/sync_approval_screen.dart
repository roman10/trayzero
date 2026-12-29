import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/sync/answer_join_request.dart';
import '../../application/sync/sync_providers.dart';
import '../../domain/sync/pairing.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/window_title_bar.dart';
import 'pairing_code_text.dart';

/// Answers another device's request to join (ADR 0020 §7): both show a
/// code, and the key goes over only when the person sees they match.
class SyncApprovalScreen extends ConsumerStatefulWidget {
  const SyncApprovalScreen({super.key, required this.request});
  final PairingRequest request;

  @override
  ConsumerState<SyncApprovalScreen> createState() => _SyncApprovalScreenState();
}

enum _Outcome { approved, declined }

class _SyncApprovalScreenState extends ConsumerState<SyncApprovalScreen> {
  static const _pollEvery = Duration(seconds: 2);

  JoinApproval? _approval;
  ApprovalProgress? _progress;
  _Outcome? _outcome;
  Timer? _timer;
  bool _busy = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    unawaited(_start());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _start() async {
    try {
      final approval = await ref.read(answerJoinRequestProvider)(
        widget.request,
      );
      if (!mounted) return;
      _approval = approval;
      _timer = Timer.periodic(_pollEvery, (_) => unawaited(_poll()));
      await _poll();
    } on Object {
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _poll() async {
    final approval = _approval;
    if (approval == null || _outcome != null) return;
    try {
      final progress = await approval.poll();
      if (!mounted || _outcome != null) return;
      if (progress is HandledElsewhere || progress is JoinRequestWithdrawn) {
        _timer?.cancel();
      }
      setState(() => _progress = progress);
    } on Object {
      // An altered exchange: never approve it.
      _timer?.cancel();
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _answer(_Outcome outcome) async {
    final approval = _approval;
    if (approval == null || _busy) return;
    setState(() => _busy = true);
    try {
      _timer?.cancel();
      if (outcome == _Outcome.approved) {
        final shown = _progress;
        if (shown is! ConfirmCode || !await approval.approve(shown.code)) {
          // No longer this code to approve: show where things stand.
          if (mounted) setState(() => _busy = false);
          await _poll();
          return;
        }
      } else {
        await approval.decline();
      }
      if (!mounted) return;
      if (outcome == _Outcome.declined) {
        Navigator.pop(context);
      } else {
        setState(() => _outcome = outcome);
      }
    } on Object {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final name = widget.request.deviceName;
    final progress = _progress;
    final finished =
        _failed ||
        _outcome != null ||
        progress is HandledElsewhere ||
        progress is JoinRequestWithdrawn;
    final Widget body = switch (progress) {
      _ when _failed => Text(l10n.syncActionFailed),
      _ when _outcome == _Outcome.approved => Text(l10n.syncApproved(name)),
      null || WaitingForCode() => Column(
        children: [
          const LinearProgressIndicator(),
          const SizedBox(height: 24),
          Text(l10n.syncApproveWaiting(name)),
        ],
      ),
      ConfirmCode(:final code) => Column(
        children: [
          PairingCodeText(code),
          const SizedBox(height: 16),
          Text(l10n.syncApproveCompare(name)),
        ],
      ),
      HandledElsewhere() => Text(l10n.syncApproveElsewhere),
      JoinRequestWithdrawn() => Text(l10n.syncApproveWithdrawn(name)),
    };
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.syncApproveTitle(name)),
      ).inTitleBar(context),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          DefaultTextStyle.merge(style: theme.textTheme.bodyLarge, child: body),
          const SizedBox(height: 32),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 8,
            runSpacing: 8,
            children: [
              if (finished)
                FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(l10n.done),
                )
              else ...[
                OutlinedButton(
                  onPressed: _busy || _approval == null
                      ? null
                      : () => _answer(_Outcome.declined),
                  child: Text(l10n.syncDecline),
                ),
                if (progress is ConfirmCode)
                  FilledButton(
                    onPressed: _busy ? null : () => _answer(_Outcome.approved),
                    child: Text(l10n.syncApprove),
                  ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
