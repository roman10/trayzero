import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../core/clock.dart';
import '../../domain/entities/entities.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/localized_dates.dart';
import 'item_inspector.dart' show InspectorPropertyRow;

/// When [item]'s snoozed reminder returns, with a button to drop it
/// (ADR 0034). Takes no room without a Snooze.
///
/// The Snooze lives in the OS schedule, which reports no changes, so this
/// reads it again when the app returns, the item is saved, or it fires.
class SnoozedReminderRow extends ConsumerStatefulWidget {
  const SnoozedReminderRow({
    required this.item,
    this.inspector = false,
    super.key,
  });

  final Item item;

  /// Drawn as a row of the wide-window inspector.
  final bool inspector;

  @override
  ConsumerState<SnoozedReminderRow> createState() => _SnoozedReminderRowState();
}

class _SnoozedReminderRowState extends ConsumerState<SnoozedReminderRow> {
  late final AppLifecycleListener _lifecycle;
  Timer? _reread;
  DateTime? _until;
  int _reads = 0;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () {
        unawaited(_read());
        // A Snooze tapped in the shade over the open app is set by a
        // background isolate, which can finish after the app is back.
        _rereadIn(const Duration(seconds: 2));
      },
    );
    unawaited(_read());
  }

  @override
  void didUpdateWidget(SnoozedReminderRow old) {
    super.didUpdateWidget(old);
    if (old.item.id != widget.item.id) _until = null;
    if (old.item.id != widget.item.id ||
        old.item.updatedAt != widget.item.updatedAt) {
      unawaited(_read());
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _reread?.cancel();
    super.dispose();
  }

  void _rereadIn(Duration delay) {
    _reread?.cancel();
    _reread = Timer(delay, () => unawaited(_read()));
  }

  Future<void> _read() async {
    final read = ++_reads;
    DateTime? until;
    try {
      until = await ref.read(itemSnoozeProvider).until(widget.item.id);
    } catch (e) {
      debugPrint('[notif] reading a Snooze FAILED: $e');
    }
    if (!mounted || read != _reads) return;
    if (until != _until) setState(() => _until = until);
    if (until != null) {
      final left = until.difference(ref.read(clockProvider).now());
      _rereadIn(left + const Duration(seconds: 1));
    }
  }

  Future<void> _cancel() async {
    try {
      await ref.read(itemSnoozeProvider).cancel(widget.item.id);
    } catch (e) {
      debugPrint('[notif] cancelling a Snooze FAILED: $e');
    }
    if (mounted) await _read();
  }

  @override
  Widget build(BuildContext context) {
    final until = _until;
    if (until == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final when = Text(
      localizedDeferLabel(
        until,
        l10n,
        now: ref.watch(clockProvider).now(),
        alwaysShowTime: true,
        use24h: use24HourOf(context),
      ),
    );
    if (widget.inspector) {
      return InspectorPropertyRow(
        key: const Key('inspector-row-snoozed'),
        label: l10n.snoozeRemindsAgain,
        value: when,
        // Not onClear, which shows on hover: tablets have no pointer.
        trailing: IconButton(
          tooltip: l10n.snoozeCancel,
          visualDensity: VisualDensity.compact,
          iconSize: 15,
          icon: const Icon(Icons.close),
          onPressed: _cancel,
        ),
      );
    }
    return ListTile(
      key: const Key('snoozed-reminder'),
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        Icons.notifications_paused_outlined,
        color: Theme.of(context).colorScheme.primary,
      ),
      title: Text(l10n.snoozeRemindsAgain),
      subtitle: when,
      trailing: IconButton(
        tooltip: l10n.snoozeCancel,
        icon: const Icon(Icons.close),
        onPressed: _cancel,
      ),
    );
  }
}
