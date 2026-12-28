import 'dart:convert';

/// What kind of reminder a notification represents. Drives which action
/// buttons it carries and where a body tap navigates.
enum NotificationKind { due, soon, ready, weeklyReview, backup }

/// Stable wire ids for each kind. Deliberately NOT `enum.name`: a payload
/// string is persisted by the OS the moment a notification is scheduled and
/// may be delivered days later, so renaming the enum must never change how
/// an already-scheduled notification decodes.
const _kindWire = <NotificationKind, String>{
  NotificationKind.due: 'due',
  NotificationKind.soon: 'soon',
  NotificationKind.ready: 'ready',
  NotificationKind.weeklyReview: 'wrev',
  NotificationKind.backup: 'bkup',
};

/// The structured intent carried in a notification's `payload` string.
///
/// [title] and [body] are duplicated into the payload on purpose: a Snooze
/// tap is handled in a background isolate with no database, so the only way
/// to re-post identical content is to read it back off the payload itself.
class NotificationPayload {
  const NotificationPayload({
    required this.kind,
    this.itemId,
    required this.title,
    required this.body,
    this.snoozedUntil,
    this.firesAt,
    this.next,
    this.minutesOfDay,
    this.wholeDay = false,
  });

  final NotificationKind kind;

  /// The domain item this notification is about; null for standing
  /// reminders (weekly review, backup) which are not item-scoped.
  final String? itemId;
  final String title;
  final String body;

  /// User-requested alert override, persisted with the OS request so startup
  /// healing can distinguish a Snooze from an obsolete original reminder.
  /// Item dates and recurrence anchors remain unchanged.
  final DateTime? snoozedUntil;

  /// When the OS delivers this request. Written only where the number of
  /// pending requests is limited, since the OS plugin does not report it.
  final DateTime? firesAt;

  /// On a repeating item's Due and Soon reminders: what a Done tapped while
  /// the app is not running needs to set the next occurrence's reminders,
  /// with no database (ADR 0031). Opaque here; the application layer writes
  /// and reads it. Null on other reminders and on requests scheduled by
  /// builds before it, whose Done leaves the next reminders to the app.
  final Map<String, Object?>? next;

  /// The reminder's own time of day, in minutes past midnight, which "Snooze
  /// until tomorrow" returns to. Null on kinds without that choice and on
  /// requests scheduled by builds before it.
  final int? minutesOfDay;

  /// Whether a Due reminder is for a day without a time, which gets longer
  /// Snooze choices ([actionsForKind]).
  final bool wholeDay;

  NotificationPayload snoozedTo(DateTime at) => NotificationPayload(
    kind: kind,
    itemId: itemId,
    title: title,
    body: body,
    snoozedUntil: at,
    next: next,
    minutesOfDay: minutesOfDay,
    wholeDay: wholeDay,
  );

  NotificationPayload firingAt(DateTime at) => NotificationPayload(
    kind: kind,
    itemId: itemId,
    title: title,
    body: body,
    snoozedUntil: snoozedUntil,
    firesAt: at,
    next: next,
    minutesOfDay: minutesOfDay,
    wholeDay: wholeDay,
  );

  String encode() => jsonEncode({
    'k': _kindWire[kind],
    if (itemId != null) 'id': itemId,
    't': title,
    'b': body,
    if (snoozedUntil != null)
      'snoozedUntil': snoozedUntil!.toUtc().toIso8601String(),
    if (firesAt != null) 'at': firesAt!.toUtc().toIso8601String(),
    if (next != null) 'nx': next,
    if (minutesOfDay != null) 'tod': minutesOfDay,
    if (wholeDay) 'day': true,
  });

  /// Decodes a payload string, returning null for anything malformed or
  /// produced by an older build with an unknown kind — callers treat a null
  /// as "just open the app", never as an error.
  static NotificationPayload? tryDecode(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      NotificationKind? kind;
      for (final e in _kindWire.entries) {
        if (e.value == decoded['k']) {
          kind = e.key;
          break;
        }
      }
      if (kind == null) return null;
      return NotificationPayload(
        kind: kind,
        itemId: decoded['id'] as String?,
        title: (decoded['t'] as String?) ?? '',
        body: (decoded['b'] as String?) ?? '',
        snoozedUntil: decoded['snoozedUntil'] is String
            ? DateTime.tryParse(decoded['snoozedUntil'] as String)
            : null,
        firesAt: decoded['at'] is String
            ? DateTime.tryParse(decoded['at'] as String)
            : null,
        next: decoded['nx'] is Map
            ? Map<String, Object?>.from(decoded['nx'] as Map)
            : null,
        minutesOfDay: decoded['tod'] is int ? decoded['tod'] as int : null,
        wholeDay: decoded['day'] == true,
      );
    } catch (_) {
      return null;
    }
  }
}

/// A user-tappable action button under a notification. [id] is the stable
/// string the OS round-trips back to us in the response — never reuse or
/// repurpose one, an in-flight notification may still carry the old meaning.
/// Button labels are localized copy (`NotificationLabels`), not part of the
/// action.
enum NotificationAction {
  /// Re-arm the same notification one day out. Headless — the OS hands
  /// the tap to the background isolate, which reschedules and exits
  /// without ever bringing the app to the foreground. The only choice on
  /// Ready and backup reminders; Due and weekly review ones scheduled by
  /// older builds still carry it.
  snooze('snooze', foreground: false),

  /// The shorter Snoozes on Due and weekly review reminders (ADR 0034).
  /// Headless like [snooze].
  snooze10Minutes('snooze_10m', foreground: false),
  snooze1Hour('snooze_1h', foreground: false),

  /// Tomorrow at the reminder's own time ([NotificationPayload.minutesOfDay]).
  snoozeTomorrow('snooze_tomorrow', foreground: false),

  /// Mark the item complete. Headless: there's nothing for the user to
  /// see or confirm, so opening the app would be a pointless interrupt.
  /// The background isolate can't safely run [CompleteItem] itself (no
  /// DI / DB), so it journals the tap; the next foreground launch
  /// drains the journal and runs the full use case (recurrence
  /// rollover, reminder teardown) for each entry, as of the tap. Meanwhile
  /// a repeating item's next reminders are set from the payload
  /// ([NotificationPayload.next], ADR 0031). The in-app undo
  /// snackbar doesn't fire on a journaled completion — there's no UI
  /// alive when the tap happens — but Reopen from the completed list
  /// still works because `previousStatus` is captured the same way.
  done('done', foreground: false),

  /// Triage a just-surfaced "Ready:" item into Next Actions. Headless
  /// for the same reason as [done] — pure mutation, no follow-up screen.
  moveToNextActions('next', foreground: false),

  /// Open the weekly review wizard (`/review/weekly`) directly, which
  /// resumes or starts the review on open; Back returns to the Review tab.
  /// A body tap only opens the Review tab. The whole point of the action is
  /// to put the user in the wizard, so it has to bring the app forward.
  startReview('start_review', foreground: true),

  /// Open Backup & restore, where the user can save a backup. Foreground
  /// for the same reason as [startReview] — the action exists to land
  /// the user on a screen.
  backupNow('backup_now', foreground: true);

  const NotificationAction(this.id, {required this.foreground});

  final String id;

  /// Whether tapping this action brings the app to the foreground.
  /// Headless actions (the Snoozes, done, moveToNextActions) never open the
  /// app — Snooze reschedules in place, the mutation actions are
  /// journaled for the next launch to apply.
  final bool foreground;

  static NotificationAction? fromId(String? id) {
    if (id == null) return null;
    for (final a in NotificationAction.values) {
      if (a.id == id) return a;
    }
    return null;
  }
}

/// The action buttons a given kind's notification should carry, in display
/// order. Android shows these inline; iOS exposes them on long-press via the
/// matching category.
///
/// Due/Soon are about work that is (nearly) actionable now, so they lead
/// with Done. Ready (a deferred item just surfacing) wants triage, not
/// completion, so it leads with "Move to Next Actions". The standing nudges
/// lead with their primary call to action.
///
/// Soon deliberately does NOT carry Snooze: Soon is *already* an early
/// advance warning, and snooze is dispatched from a background isolate
/// with no DB / no `dueAt` to clamp against (see
/// [NotificationAction.snooze]). Snoozing a "Soon: X" 30 min before its
/// Due would re-post a stale "upcoming" banner the next day, after Due
/// has already fired — there's no clean way to prevent that without
/// leaking item state into the payload. Removing the button eliminates
/// the whole bug class; Done stays for the case where the user finished
/// the task before its deadline. Due/Ready snooze remain because their
/// re-posts land at the same id and are replaced/cancelled by the
/// item-lifecycle paths ([CompleteItem], [DeleteItem],
/// [reconcileItemReminders]).
///
/// Order matters: Android has room for three buttons and shows the first
/// three, so a Due reminder with a time offers minutes and an hour there, and
/// tomorrow too on iOS. One for a [wholeDay] skips the minutes (ADR 0034).
List<NotificationAction> actionsForKind(
  NotificationKind kind, {
  bool wholeDay = false,
}) {
  switch (kind) {
    case NotificationKind.soon:
      return const [NotificationAction.done];
    case NotificationKind.due:
      return [
        NotificationAction.done,
        if (!wholeDay) NotificationAction.snooze10Minutes,
        NotificationAction.snooze1Hour,
        NotificationAction.snoozeTomorrow,
      ];
    case NotificationKind.ready:
      return const [
        NotificationAction.moveToNextActions,
        NotificationAction.snooze,
      ];
    case NotificationKind.weeklyReview:
      return const [
        NotificationAction.startReview,
        NotificationAction.snooze1Hour,
        NotificationAction.snoozeTomorrow,
      ];
    case NotificationKind.backup:
      return const [NotificationAction.backupNow, NotificationAction.snooze];
  }
}

/// When a Snooze [action] on [payload], tapped at [now], returns; null for
/// any other action. Snooze must be decidable in a background isolate that
/// has no clock or database beyond what is passed in, so the rule is pure.
///
/// Tomorrow is counted on the calendar, so a clock change overnight does not
/// move the hour.
DateTime? snoozeTarget(
  NotificationAction? action,
  NotificationPayload payload,
  DateTime now,
) => switch (action) {
  NotificationAction.snooze => now.add(const Duration(days: 1)),
  NotificationAction.snooze10Minutes => now.add(const Duration(minutes: 10)),
  NotificationAction.snooze1Hour => now.add(const Duration(hours: 1)),
  NotificationAction.snoozeTomorrow => DateTime(
    now.year,
    now.month,
    now.day + 1,
    0,
    payload.minutesOfDay ?? now.hour * 60 + now.minute,
  ),
  _ => null,
};

/// Whether a tap on [action] is honoured for [kind]: every button it offers,
/// for a whole day or not, and the one-day Snooze that older builds put on
/// the kinds that now have shorter ones.
bool _accepts(NotificationKind kind, NotificationAction action) =>
    actionsForKind(kind).contains(action) ||
    (action == NotificationAction.snooze && kind != NotificationKind.soon);

/// OS ids reserved for a Snoozed standing reminder. The standing reminders
/// repeat weekly under their own ids (`weeklyReviewReminderId` /
/// `backupReminderId` in the application layer); a one-shot Snooze re-posted
/// under that id would replace the weekly repeat, so each standing kind
/// snoozes under its own id. Snoozing a Snooze replaces it in place. Kept in
/// core because the headless background isolate posts Snoozes too.
const int weeklyReviewSnoozeId = 990003;
const int backupSnoozeId = 990004;

/// The OS id a Snooze of notification [id] of [kind] is posted under: the
/// reserved Snooze id for standing kinds, otherwise [id] itself, so an Item
/// reminder's Snooze replaces, not duplicates, the original.
int snoozeNotificationId(int id, NotificationKind kind) => switch (kind) {
  NotificationKind.weeklyReview => weeklyReviewSnoozeId,
  NotificationKind.backup => backupSnoozeId,
  NotificationKind.due || NotificationKind.soon || NotificationKind.ready => id,
};

/// Where a body tap on a [payload]'s notification should navigate. The
/// weekly review's Start review action goes further, see
/// [routeForAction].
String routeForPayload(NotificationPayload payload) {
  switch (payload.kind) {
    case NotificationKind.due:
    case NotificationKind.soon:
    case NotificationKind.ready:
      return payload.itemId != null ? '/item/${payload.itemId}' : '/inbox';
    case NotificationKind.weeklyReview:
      return '/review';
    case NotificationKind.backup:
      return '/settings/backup';
  }
}

/// Where [action] on a [payload]'s notification should navigate. Same as
/// [routeForPayload] except Start review, which opens the weekly review
/// wizard itself instead of the Review tab.
String routeForAction(NotificationPayload payload, NotificationAction? action) {
  if (action == NotificationAction.startReview &&
      payload.kind == NotificationKind.weeklyReview) {
    return '/review/weekly';
  }
  return routeForPayload(payload);
}

/// What the app must do in response to a notification interaction. Pure:
/// the platform layer turns OS callbacks into [NotificationPayload] + action
/// id, this decides, and the wiring layer performs the effect.
sealed class NotificationDecision {
  const NotificationDecision();
}

/// Navigate to [location] (a go_router path). Result of a body tap.
class OpenScreen extends NotificationDecision {
  const OpenScreen(this.location);
  final String location;
}

/// Re-post [payload]'s notification at [at] with the same content and
/// buttons. Result of the Snooze action.
class RescheduleAt extends NotificationDecision {
  const RescheduleAt(this.payload, this.at);
  final NotificationPayload payload;
  final DateTime at;
}

/// Complete the item through the normal use case (recurrence rollover,
/// reminder teardown, undo). Result of the Done action.
class CompleteItemDecision extends NotificationDecision {
  const CompleteItemDecision(this.itemId);
  final String itemId;
}

/// Triage the item into Next Actions. Result of the "Move to Next Actions"
/// action on a Ready: notification.
class MoveToNextActionsDecision extends NotificationDecision {
  const MoveToNextActionsDecision(this.itemId);
  final String itemId;
}

/// Decide what a notification response means. [actionId] is null when the
/// notification body itself was tapped; an unrecognised id (e.g. an action
/// removed in a newer build, still live on an old scheduled notification) is
/// treated as a body tap so the worst case is "the app just opens".
///
/// The same body-tap fallback also applies to a known action id that the
/// current build no longer offers for this kind (e.g. Snooze on Soon after
/// it was retired): an in-flight notification scheduled before the change
/// can still carry the old button, and honouring it would re-open the
/// exact bug class the retirement closed.
NotificationDecision decideNotificationResponse({
  required NotificationPayload payload,
  required String? actionId,
  required DateTime now,
}) {
  // Item-scoped actions need an id; a payload should always carry one for
  // the kinds that offer them, but never trust it — fall back to merely
  // opening so a malformed payload can't strand the user.
  NotificationDecision itemScoped(NotificationDecision Function(String) make) {
    final id = payload.itemId;
    return id == null ? OpenScreen(routeForPayload(payload)) : make(id);
  }

  final action = NotificationAction.fromId(actionId);
  // A known action whose button has since been retired from this kind
  // ([_accepts]) is treated identically to an unknown id —
  // body-tap fallback. Same reason as the unknown-id case (see doc).
  if (action != null && !_accepts(payload.kind, action)) {
    return OpenScreen(routeForPayload(payload));
  }

  switch (action) {
    case NotificationAction.snooze:
    case NotificationAction.snooze10Minutes:
    case NotificationAction.snooze1Hour:
    case NotificationAction.snoozeTomorrow:
      final at = snoozeTarget(action, payload, now)!;
      return RescheduleAt(payload.snoozedTo(at), at);
    case NotificationAction.done:
      return itemScoped(CompleteItemDecision.new);
    case NotificationAction.moveToNextActions:
      return itemScoped(MoveToNextActionsDecision.new);
    // startReview opens the wizard; backupNow is pure navigation to the
    // kind's own route; null is a body tap, same thing.
    case NotificationAction.startReview:
    case NotificationAction.backupNow:
    case null:
      return OpenScreen(routeForAction(payload, action));
  }
}
