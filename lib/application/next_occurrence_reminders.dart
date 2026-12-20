import '../core/notification_intent.dart';
import '../core/notification_scheduler.dart';
import '../core/notification_strings.dart';
import '../domain/calendar_date.dart';
import '../domain/entities/entities.dart';
import '../domain/recurrence/recurrence_policy.dart';
import '../domain/recurrence/successor_id.dart';
import 'reconcile_item_reminders.dart';

// A Done tapped on a reminder while the app is not running is handled in a
// background isolate with no database (ADR 0031). For a repeating item, the
// reminder's payload carries what that isolate needs to set the next
// occurrence's reminders: the item's dates and rule, the reminder settings,
// and the reminder copy already in the app's language. The next launch
// completes the item from the journal as of the tap, which creates the same
// occurrence under the same derived id, and reconciles its reminders.

/// Bumped when the fields change; a payload with another version is ignored.
const _version = 1;

/// The [NotificationPayload.next] for [item]'s Due and Soon reminders, or
/// null when it does not repeat.
Map<String, Object?>? nextOccurrenceSeed(
  Item item, {
  required NotificationStrings strings,
  required int leadTimeMinutes,
  required int deferSurfaceMinutes,
}) {
  final recurrence = item.recurrence;
  if (recurrence == null) return null;
  // A date-only value is its day, a moment its instant (ADR 0032), so the
  // next occurrence lands on the right day if the zone changes before Done.
  String? encode(DateTime? d, bool dateOnly) => d == null
      ? null
      : dateOnly
      ? isoDateOf(d)
      : d.toUtc().toIso8601String();
  return {
    'v': _version,
    // Dates say whether they are days; payloads without this key are read
    // as before.
    'days': true,
    's': item.status.name,
    'due': encode(item.dueAt, item.dueIsDate),
    'def': encode(item.deferUntil, item.deferIsDate),
    if (item.isAllDay) 'allDay': true,
    'r': recurrence.name,
    'i': item.recurrenceInterval,
    if (item.recurrenceUntil != null)
      'until': encode(item.recurrenceUntil, true),
    if (item.recurrenceCount != null) 'count': item.recurrenceCount,
    'n': item.recurrenceDoneCount,
    if (item.recurrenceByWeekdays.isNotEmpty) 'w': item.recurrenceByWeekdays,
    if (item.recurrenceMonthlyWeek != null) 'mw': item.recurrenceMonthlyWeek,
    if (item.recurrenceMonthlyWeekday != null)
      'mwd': item.recurrenceMonthlyWeekday,
    if (item.recurrenceMonthDay != null) 'md': item.recurrenceMonthDay,
    'lead': leadTimeMinutes,
    'surface': deferSurfaceMinutes,
    'dueTitle': strings.dueTitle(item.title),
    'soonTitle': strings.soonTitle(item.title),
    'readyTitle': strings.readyTitle(item.title),
    'readyBody': strings.readyBody,
  };
}

/// Sets the reminders of the occurrence that completing [payload]'s item at
/// [tappedAt] creates, as `CompleteItem` would. Does nothing for a payload
/// without a usable [NotificationPayload.next].
Future<void> scheduleNextOccurrenceReminders(
  NotificationPayload payload, {
  required DateTime tappedAt,
  required NotificationScheduler scheduler,
}) async {
  final seed = _Seed.read(payload, tappedAt);
  if (seed == null) return;
  final successor = nextRecurrenceOf(
    seed.item,
    completedAt: tappedAt,
    newId: recurrenceSuccessorId(seed.item.id),
  );
  if (successor == null) return;
  await reconcileItemReminders(
    successor,
    scheduler: scheduler,
    strings: seed.strings,
    now: tappedAt,
    leadTimeMinutes: seed.leadTimeMinutes,
    deferSurfaceMinutes: seed.deferSurfaceMinutes,
  );
}

final class _Seed {
  const _Seed(
    this.item,
    this.strings,
    this.leadTimeMinutes,
    this.deferSurfaceMinutes,
  );

  final Item item;
  final NotificationStrings strings;
  final int leadTimeMinutes;
  final int deferSurfaceMinutes;

  /// Null for anything missing, malformed or from another version.
  static _Seed? read(NotificationPayload payload, DateTime tappedAt) {
    final m = payload.next;
    final id = payload.itemId;
    // Done is only offered on Due and Soon, whose body is the item's notes.
    if (m == null ||
        id == null ||
        m['v'] != _version ||
        (payload.kind != NotificationKind.due &&
            payload.kind != NotificationKind.soon)) {
      return null;
    }
    try {
      final days = m['days'] == true;
      DateTime? date(String key) {
        final raw = m[key] as String?;
        if (raw == null) return null;
        return localMidnightOf(raw) ?? DateTime.parse(raw).toLocal();
      }

      bool? dateOnly(String key) => m[key] == null || !days
          ? null
          : localMidnightOf(m[key]! as String) != null;
      final dueTitle = m['dueTitle']! as String;
      final soonTitle = m['soonTitle']! as String;
      final readyTitle = m['readyTitle']! as String;
      final item = Item(
        id: id,
        title: '',
        notes: payload.body.isEmpty ? null : payload.body,
        status: ItemStatus.values.byName(m['s']! as String),
        createdAt: tappedAt,
        updatedAt: tappedAt,
        dueAt: date('due'),
        dueDateOnly: dateOnly('due'),
        deferUntil: date('def'),
        deferDateOnly: dateOnly('def'),
        isAllDay: m['allDay'] == true,
        recurrence: Recurrence.values.byName(m['r']! as String),
        recurrenceInterval: m['i']! as int,
        recurrenceUntil: date('until'),
        recurrenceCount: m['count'] as int?,
        recurrenceDoneCount: m['n']! as int,
        recurrenceByWeekdays: [
          for (final d in (m['w'] as List?) ?? const []) d as int,
        ],
        recurrenceMonthlyWeek: m['mw'] as int?,
        recurrenceMonthlyWeekday: m['mwd'] as int?,
        recurrenceMonthDay: m['md'] as int?,
      );
      return _Seed(
        item,
        // The next occurrence keeps the title, so its copy is this one's.
        NotificationStrings(
          dueTitle: (_) => dueTitle,
          soonTitle: (_) => soonTitle,
          readyTitle: (_) => readyTitle,
          readyBody: m['readyBody']! as String,
          weeklyReviewTitle: NotificationStrings.english.weeklyReviewTitle,
          weeklyReviewBody: NotificationStrings.english.weeklyReviewBody,
          backupTitle: NotificationStrings.english.backupTitle,
          backupBody: NotificationStrings.english.backupBody,
          labels: NotificationStrings.english.labels,
        ),
        m['lead']! as int,
        m['surface']! as int,
      );
    } catch (_) {
      return null;
    }
  }
}
