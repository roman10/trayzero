import '../../data/sync/sync_changes.dart';
import '../rearm_item_reminders.dart';

/// What this device does about rows another device changed (ADR 0020 §4),
/// beyond the rows themselves.
///
/// - Reminders: items written or removed are re-armed by the launch re-arm's
///   rules ([RearmItemReminders.forItems]), so this device's reminders follow
///   edits, completions and deletions made elsewhere, and keep a snooze set
///   here. Only items whose reminder fields changed are touched.
/// - The calendar mirror, home-screen widgets and folder backup follow
///   database change streams, which a sync notifies like a local edit: no
///   work here.
final class ApplySyncEffects {
  const ApplySyncEffects({required RearmItemReminders reminders})
    : _reminders = reminders;

  final RearmItemReminders _reminders;

  Future<void> call(SyncChanges changes) async {
    final items = {...?changes.written['items'], ...?changes.removed['items']};
    if (items.isNotEmpty) {
      await _reminders.forItems(items, before: changes.itemsBefore);
    }
  }
}
