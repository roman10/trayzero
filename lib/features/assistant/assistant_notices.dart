import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/assistant/assistant_controller.dart';
import '../../application/assistant/assistant_writes.dart';
import '../../domain/assistant/assistant_client.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/undo_snack_bar.dart';
import 'assistant_undo_entry.dart';

/// Tells the person, quietly and with Undo, about changes an assistant made
/// without asking (ADR 0023 §5). Takes no focus and does not bring the window
/// forward. While the window is closed it says nothing: the activity list has
/// it. Place it below the pages' [ScaffoldMessenger].
class AssistantNotices extends ConsumerStatefulWidget {
  const AssistantNotices({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<AssistantNotices> createState() => _AssistantNoticesState();
}

class _AssistantNoticesState extends ConsumerState<AssistantNotices> {
  late final StreamSubscription<AssistantNotice> _notices;

  /// Waiting for the message on screen to go. One message then tells of all
  /// an app did meanwhile, so a busy assistant never lines up a queue of them.
  final _pending = <AssistantNotice>[];
  var _showing = false;

  @override
  void initState() {
    super.initState();
    _notices = ref.read(assistantWritesProvider).notices.listen((notice) {
      _pending.add(notice);
      _showNext();
    });
  }

  @override
  void dispose() {
    unawaited(_notices.cancel());
    super.dispose();
  }

  static bool get _windowOpen =>
      switch (WidgetsBinding.instance.lifecycleState) {
        AppLifecycleState.hidden ||
        AppLifecycleState.paused ||
        AppLifecycleState.detached => false,
        _ => true,
      };

  void _showNext() {
    if (_showing || !mounted || _pending.isEmpty) return;
    if (!_windowOpen) {
      _pending.clear();
      return;
    }
    final AssistantClientKey key = _pending.first.key;
    final shown = [
      for (final n in _pending)
        if (n.key == key) n,
    ];
    _pending.removeWhere(shown.contains);
    _showing = true;
    unawaited(
      // Waits its turn: the person's own Undo may be on screen.
      ScaffoldMessenger.of(context)
          .showSnackBar(
            undoSnackBar(
              context,
              message: AppLocalizations.of(context).assistantsNotice(
                shown.fold(0, (n, notice) => n + notice.applied),
                key.displayName,
              ),
              onUndo: () {
                if (!mounted) return;
                unawaited(
                  undoAssistantEntries(context, [
                    for (final n in shown) n.entry,
                  ]),
                );
              },
            ),
          )
          .closed
          .whenComplete(() {
            _showing = false;
            _showNext();
          }),
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
