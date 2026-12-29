import 'dart:async';
import 'dart:ui' show Color, DartPluginRegistrant;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show MethodChannel;
import 'package:flutter/widgets.dart' show WidgetsFlutterBinding;
import 'package:flutter_local_notifications/flutter_local_notifications.dart'
    as fln;
import 'package:permission_handler/permission_handler.dart' as ph;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../application/closed_app_reminders.dart';
import '../application/next_occurrence_reminders.dart';
import '../core/appearance_preferences.dart';
import '../core/notification_intent.dart';
import 'method_channel_app_icon_gateway.dart';
import '../core/notification_scheduler.dart';
import 'pending_notification_intents.dart';

/// SharedPreferences key holding the last applied [NotificationLabels], so a
/// headless Snooze re-posts with buttons in the app's language.
const notificationLabelsKey = 'notification_labels';

const _reminderChannelId = 'cleartray_reminders';

/// Default impl. `flutter_local_notifications` owns scheduling + iOS init;
/// `permission_handler` owns authorization on BOTH platforms (single code
/// path, and the only source that can report `permanentlyDenied` on iOS —
/// iOS maps an already-answered "Don't allow" to that state because it will
/// never re-prompt).
class LocalNotificationScheduler implements NotificationScheduler {
  LocalNotificationScheduler() : _headless = false;

  /// For the background isolate that handles action buttons while the app
  /// is not running. Uses the labels the app last applied, and leaves the
  /// app's own registrations (iOS action categories, the Android channel)
  /// as they are.
  LocalNotificationScheduler._headless() : _headless = true;

  final bool _headless;
  final _plugin = fln.FlutterLocalNotificationsPlugin();
  final _responses = StreamController<NotificationActionEvent>.broadcast();
  bool _ready = false;
  NotificationLabels _labels = NotificationLabels.english;

  @override
  Stream<NotificationActionEvent> get responses => _responses.stream;

  @override
  Future<void> setLabels(NotificationLabels labels) async {
    final changed = labels != _labels;
    _labels = labels;
    await _persistLabels(labels);
    if (!_ready || !changed) return;
    // iOS reads button titles from the categories registered at
    // initialization, so register them again in the new language.
    if (defaultTargetPlatform == TargetPlatform.iOS) await _initialize();
    await _syncChannel();
  }

  @override
  Future<void> init() async {
    if (_ready) return;
    // configureLocalTimeZone() (called first in main) already loads the db
    // AND points tz.local at the device zone. initializeTimeZones()
    // unconditionally resets tz.local back to UTC (timezone pkg env.dart
    // `_local = _UTC`), so calling it again here would clobber the real zone
    // and every reminder / calendar TZDateTime would then be built against
    // UTC. Only initialize when the db isn't loaded yet (e.g. tests, or a
    // path that reaches the scheduler before configureLocalTimeZone).
    if (!tz.timeZoneDatabase.isInitialized) {
      tzdata.initializeTimeZones();
    }
    if (_headless) {
      _labels = await _savedLabels();
      await _plugin.initialize(_headlessInit);
      _ready = true;
      return;
    }
    await _initialize();
    _ready = true;
    await _syncChannel();
  }

  Future<void> _initialize() async {
    // requestAlertPermission:false only stops the FLN plugin from
    // self-requesting during initialize(); permission_handler issues the
    // real UNUserNotificationCenter.requestAuthorization on iOS.
    final init = fln.InitializationSettings(
      android: const fln.AndroidInitializationSettings('ic_stat_trayzero'),
      iOS: fln.DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
        // iOS only surfaces action buttons for notifications whose
        // categoryIdentifier was registered here at init time, so every
        // kind that carries actions needs its category up front.
        notificationCategories: _iosCategories(_labels),
      ),
    );
    await _plugin.initialize(
      init,
      onDidReceiveNotificationResponse: _onForegroundResponse,
      onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
    );
  }

  /// Android takes a channel's name from the first request ever posted to it
  /// and shows it in system settings, so rename the channel explicitly.
  /// Updating an existing channel changes only its name and description;
  /// the user's sound and importance choices stay.
  Future<void> _syncChannel() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          fln.AndroidFlutterLocalNotificationsPlugin
        >();
    if (android == null) return;
    try {
      await android.createNotificationChannel(
        fln.AndroidNotificationChannel(
          _reminderChannelId,
          _labels.channelName,
          description: _labels.channelDescription,
          importance: fln.Importance.high,
        ),
      );
    } catch (e, st) {
      debugPrint('[notif] channel rename FAILED: $e\n$st');
    }
  }

  void _onForegroundResponse(fln.NotificationResponse r) {
    _responses.add((payload: r.payload, actionId: r.actionId, id: r.id));
  }

  @override
  Future<NotificationActionEvent?> takeLaunchResponse() async {
    await init();
    final details = await _plugin.getNotificationAppLaunchDetails();
    if (details == null || !details.didNotificationLaunchApp) return null;
    final r = details.notificationResponse;
    if (r == null) return null;
    return (payload: r.payload, actionId: r.actionId, id: r.id);
  }

  NotificationPermission _map(ph.PermissionStatus s) {
    if (s.isGranted || s.isLimited || s.isProvisional) {
      return NotificationPermission.granted;
    }
    if (s.isPermanentlyDenied || s.isRestricted) {
      return NotificationPermission.permanentlyDenied;
    }
    // .denied — pre-prompt on Android, and on iOS before the one-time ask.
    return NotificationPermission.denied;
  }

  @override
  Future<NotificationPermission> permissionStatus() async =>
      _map(await ph.Permission.notification.status);

  @override
  Future<NotificationPermission> requestPermission() async =>
      _map(await ph.Permission.notification.request());

  @override
  Future<bool> canScheduleExactAlarms() async {
    await init();
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          fln.AndroidFlutterLocalNotificationsPlugin
        >();
    return android == null ||
        (await android.canScheduleExactNotifications() ?? false);
  }

  @override
  Future<bool> requestExactAlarmsPermission() async {
    await init();
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          fln.AndroidFlutterLocalNotificationsPlugin
        >();
    return android == null ||
        (await android.requestExactAlarmsPermission() ?? false);
  }

  @override
  Future<void> schedule({
    required int id,
    required DateTime at,
    required String title,
    required String body,
    String channelId = _reminderChannelId,
    String? channelName,
    ScheduleRepeat repeat = ScheduleRepeat.once,
    String? payload,
    Duration? timeoutAfter,
  }) async {
    await init();
    final now = DateTime.now();
    if (at.isBefore(now)) {
      // One-shot diagnostic: scheduling in the past is a silent no-op
      // otherwise, which is exactly the kind of "reminder never fired"
      // footgun that the R8/Gson saga taught us to leave a breadcrumb for.
      debugPrint(
        '[notif] DROP id=$id: fire time $at is already '
        'in the past (now=$now). Nothing scheduled.',
      );
      return;
    }
    final scheduled = tz.TZDateTime.from(at, tz.local);
    // Weekly reminders (review nudge, backup nudge) use the plugin's
    // day-of-week match so FLN itself re-arms the next occurrence after each
    // fire — without this they delivered exactly once. Null = one-shot.
    final matchComponents = repeat == ScheduleRepeat.weekly
        ? fln.DateTimeComponents.dayOfWeekAndTime
        : null;
    // Reminders are a core feature → exact alarms. `exactAllowWhileIdle`
    // fires at the precise time AND survives Doze. With the requestable
    // SCHEDULE_EXACT_ALARM path, `canScheduleExactNotifications()` may be
    // false until the user enables exact alarms in system settings; when
    // that happens we degrade to inexact rather than throw — a late
    // reminder beats none. Never prompt here (see the
    // no-permission-request rationale below).
    final canExact = await canScheduleExactAlarms();
    final mode = canExact
        ? fln.AndroidScheduleMode.exactAllowWhileIdle
        : fln.AndroidScheduleMode.inexactAllowWhileIdle;
    // Deliberately NO permission request here. Prompting must be an explicit,
    // user-initiated action (the Settings tile / item-edit warning), never a
    // surprise dialog popped from a data write. Reminder delivery is a
    // best-effort side effect: a platform failure (denied permission, OEM
    // scheduler quirks, plugin exceptions) must never propagate into the use
    // case that triggered it, or it would abort the data operation. Against a
    // denied permission the OS simply drops the notification — no exception.
    // Log and swallow.
    try {
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        scheduled,
        _detailsFor(
          payload,
          channelId,
          channelName ?? _labels.channelName,
          timeoutAfter,
          await _savedAccent(),
          _labels,
        ),
        androidScheduleMode: mode,
        matchDateTimeComponents: matchComponents,
        uiLocalNotificationDateInterpretation:
            fln.UILocalNotificationDateInterpretation.absoluteTime,
        payload: payload,
      );
    } catch (e, st) {
      debugPrint('[notif] schedule FAILED id=$id: $e\n$st');
    }
  }

  @override
  Future<void> cancel(int id) async {
    await init();
    try {
      await _plugin.cancel(id);
    } catch (e, st) {
      debugPrint('Notification cancel failed for id $id: $e\n$st');
    }
  }

  @override
  Future<void> cancelAll() async {
    await init();
    try {
      await _plugin.cancelAll();
    } catch (e, st) {
      debugPrint('Notification cancelAll failed: $e\n$st');
    }
  }

  @override
  Future<List<PendingNotification>> getPendingNotifications() async {
    await init();
    // Let startup's existing best-effort guard abort re-arming on read errors:
    // treating failure as an empty queue could erase a user-requested Snooze.
    final pending = await _plugin.pendingNotificationRequests();
    return [for (final n in pending) (id: n.id, payload: n.payload)];
  }

  @override
  Future<List<ActiveNotification>> getActiveNotifications() async {
    await init();
    try {
      final active = await _plugin.getActiveNotifications();
      // FLN gives us nullable ids (a system-summary notification on Android
      // can show up with no id we own); drop those — we can't cancel what
      // we didn't schedule.
      return [
        for (final n in active)
          if (n.id != null) (id: n.id!, payload: n.payload),
      ];
    } catch (e, st) {
      debugPrint('Notification getActiveNotifications failed: $e\n$st');
      return const [];
    }
  }
}

/// iOS notification id for a kind — the categoryIdentifier that ties a
/// scheduled notification to the action buttons registered at init.
///
/// A category's buttons are fixed, so a Due reminder for a whole day has its
/// own.
String _iosCategoryId(NotificationKind kind, {bool wholeDay = false}) =>
    kind == NotificationKind.due && wholeDay
    ? 'cleartray.due.day'
    : 'cleartray.${kind.name}';

/// Android shows at most three action buttons.
const _androidActionLimit = 3;

/// The buttons for [payload] on Android, in a row side by side. The 10-minute
/// Snooze gives way to tomorrow, since both don't fit (ADR 0034).
///
/// Until the updated app first runs, a headless Snooze has only the labels
/// the previous build saved. It then keeps that build's one-day Snooze, in
/// the user's language, rather than showing English.
List<NotificationAction> _androidActions(
  NotificationPayload payload,
  NotificationLabels labels,
) {
  final actions = actionsForKind(payload.kind, wholeDay: payload.wholeDay)
      .where((a) => a != NotificationAction.snooze10Minutes)
      .take(_androidActionLimit)
      .toList();
  final known = labels.actions.containsKey;
  return known(NotificationAction.snooze) && !actions.every(known)
      ? [actions.first, NotificationAction.snooze]
      : actions;
}

List<fln.DarwinNotificationCategory> _iosCategories(NotificationLabels labels) {
  final cats = <fln.DarwinNotificationCategory>[];
  for (final (kind, wholeDay) in [
    for (final kind in NotificationKind.values) (kind, false),
    (NotificationKind.due, true),
  ]) {
    final actions = actionsForKind(kind, wholeDay: wholeDay);
    if (actions.isEmpty) continue;
    cats.add(
      fln.DarwinNotificationCategory(
        _iosCategoryId(kind, wholeDay: wholeDay),
        actions: [
          for (final a in actions)
            fln.DarwinNotificationAction.plain(
              a.id,
              labels.actionLabel(a),
              // Snooze is headless (no option); Done opens the app so
              // completion runs through the normal use case.
              options: a.foreground
                  ? const {fln.DarwinNotificationActionOption.foreground}
                  : const {},
            ),
        ],
      ),
    );
  }
  return cats;
}

/// Android accents follow the OS-selected launcher icon. The custom channel
/// belongs to the foreground engine, so headless Snooze falls back to the last
/// confirmed selection. Never let appearance lookup prevent reminder delivery.
Future<void> _persistLabels(NotificationLabels labels) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final encoded = labels.encode();
    if (prefs.getString(notificationLabelsKey) != encoded) {
      await prefs.setString(notificationLabelsKey, encoded);
    }
  } catch (e) {
    debugPrint('[notif] Could not save notification labels: $e');
  }
}

/// The labels the foreground engine last applied. The headless engine has no
/// localization, so it reads them back; English if none were ever saved.
Future<NotificationLabels> _savedLabels() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    return NotificationLabels.tryDecode(
          prefs.getString(notificationLabelsKey),
        ) ??
        NotificationLabels.english;
  } catch (_) {
    return NotificationLabels.english;
  }
}

Future<Color> _savedAccent() async {
  if (defaultTargetPlatform != TargetPlatform.android) {
    return Color(AppPalette.amber.seedArgb);
  }
  try {
    final selected = await const MethodChannelAppIconGateway().load();
    if (selected.supported) return Color(selected.palette.seedArgb);
  } catch (_) {
    // Expected for the headless engine: use the derived persisted fallback.
  }
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    return Color(
      AppPalette.fromId(
        prefs.getString(androidNotificationIconPaletteKey),
      ).seedArgb,
    );
  } catch (_) {
    return Color(AppPalette.amber.seedArgb);
  }
}

/// Builds the platform notification details, attaching the action buttons
/// for the payload's kind. Shared by [LocalNotificationScheduler.schedule]
/// and the background Snooze handler so a snoozed notification keeps its
/// buttons. A null/undecodable payload yields a plain notification.
///
/// [timeoutAfter] sets Android's `Notification.Builder.setTimeoutAfter` —
/// the OS auto-cancels the delivered notification this long after it posts.
/// Used to retire stale early-warning kinds (Soon, Ready) the moment Due
/// fires. iOS has no equivalent property; the field is silently ignored
/// there and the foreground sweep covers it instead.
fln.NotificationDetails _detailsFor(
  String? payload,
  String channelId,
  String channelName,
  Duration? timeoutAfter,
  Color accent,
  NotificationLabels labels,
) {
  final decoded = NotificationPayload.tryDecode(payload);
  final actions = decoded == null
      ? const <NotificationAction>[]
      : _androidActions(decoded, labels);
  return fln.NotificationDetails(
    android: fln.AndroidNotificationDetails(
      channelId,
      channelName,
      channelDescription: labels.channelDescription,
      icon: 'ic_stat_trayzero',
      // Android 16 emulator honors this accent for individual notifications;
      // its auto-group header uses a system tint. OPPO/ColorOS may instead
      // show the original package icon even when this color is correct.
      color: accent,
      importance: fln.Importance.high,
      priority: fln.Priority.high,
      timeoutAfter: timeoutAfter?.inMilliseconds,
      actions: [
        for (final a in actions)
          fln.AndroidNotificationAction(
            a.id,
            labels.actionLabel(a, compact: actions.length > 2),
            // Mutation/snooze actions stay headless; only screen actions
            // (Start review / Back up now) open the app. Either way the
            // original notification clears once the button is tapped.
            showsUserInterface: a.foreground,
            cancelNotification: true,
          ),
      ],
    ),
    iOS: fln.DarwinNotificationDetails(
      categoryIdentifier: decoded == null
          ? null
          : _iosCategoryId(decoded.kind, wholeDay: decoded.wholeDay),
      // Group an item's Soon:/Due:/Ready: under one thread so iOS stacks
      // them as a single tray entry instead of separate banners. iOS can't
      // auto-expire a delivered Soon: when Due: fires (no timeoutAfter
      // equivalent), so during that overlap window the thread keeps the
      // clutter to one collapsed group; the foreground sweep
      // ([SweepStaleItemNotifications]) still clears the stale Soon: on the
      // next resume. Null itemId (standing reminders) → no grouping.
      threadIdentifier: decoded?.itemId,
      // Item deadlines are the textbook Time Sensitive case — user-set,
      // time-anchored, actionable now — so they break through Focus and
      // Sleep without per-app allow-listing. Standing nudges (weekly
      // review, backup) intentionally stay `active`: they're recurring
      // reminders, not deadlines, and Apple's HIG explicitly warns against
      // claiming Time Sensitive for those. Requires the
      // `com.apple.developer.usernotifications.time-sensitive` entitlement
      // in Runner.entitlements; the user can still revoke it per-app in
      // iOS Settings → Trayzero → Notifications.
      interruptionLevel: switch (decoded?.kind) {
        NotificationKind.due ||
        NotificationKind.soon ||
        NotificationKind.ready => fln.InterruptionLevel.timeSensitive,
        NotificationKind.weeklyReview ||
        NotificationKind.backup ||
        null => fln.InterruptionLevel.active,
      },
    ),
  );
}

/// Background-isolate handler for action taps that arrive while the app
/// is dead.
///
/// Runs in its own isolate with NOTHING wired up — no Riverpod, no
/// database. Two paths:
///
/// - Snooze ([RescheduleAt]) is self-contained: the payload carries its
///   own title/body, so a headless scheduler re-posts the same notification
///   at the chosen time.
/// - Mutation actions (Done / Move to Next Actions) can't run safely
///   without DI and DB, so we append the raw event to a journal file;
///   [DrainPendingNotificationIntents] replays it on the next launch. Done
///   also sets a repeating item's next reminders from its payload.
///
/// [OpenScreen] decisions never land here — those actions have
/// `showsUserInterface: true`, which routes the tap to the foreground /
/// launch path instead.
///
/// Must stay top-level and `@pragma('vm:entry-point')` or release
/// tree-shaking drops the entry.
@pragma('vm:entry-point')
void notificationTapBackground(fln.NotificationResponse response) {
  final payload = NotificationPayload.tryDecode(response.payload);
  if (payload == null) return;
  final decision = decideNotificationResponse(
    payload: payload,
    actionId: response.actionId,
    now: DateTime.now(),
  );
  // Fire-and-forget: a background isolate may be killed the instant
  // this returns, so don't await past the durable write itself.
  switch (decision) {
    case RescheduleAt():
      unawaited(_rescheduleHeadless(response.id, decision));
    case CompleteItemDecision(:final itemId):
      // Done tapped while the app is dead. Journaling alone defers the
      // completion to the next launch, but leaves this item's OTHER pending
      // reminders armed: a Done on the "Soon:" banner would still let the
      // later "Due:" fire while the app stays closed — the user marked it
      // done but gets nagged anyway. So tear the reminders down now, here,
      // and set the next occurrence's of a repeating item.
      unawaited(_completeHeadless(itemId, payload, response));
    case MoveToNextActionsDecision():
      unawaited(_journalHeadless(response));
    case OpenScreen():
      // Should not arrive here — foreground actions don't invoke this
      // callback. Treat as a no-op so a future flag change can't crash.
      return;
  }
}

Future<void> _journalHeadless(
  fln.NotificationResponse r, {
  DateTime? at,
}) async {
  try {
    final store = await PendingNotificationIntents.defaultLocation();
    await store.append((
      payload: r.payload,
      actionId: r.actionId,
      id: r.id,
    ), at: at);
  } catch (e, st) {
    debugPrint('[notif] background journal FAILED id=${r.id}: $e\n$st');
  }
}

/// Headless "Done": record the completion durably, then cancel the item's
/// outstanding reminders so the later Due:/Ready: notifications don't fire
/// while the app is still dead.
///
/// The journal write goes FIRST and is the source of truth — the actual
/// completion (DB mutation + recurrence rollover) only runs when
/// [DrainPendingNotificationIntents] replays it on the next launch. The
/// cancel is best-effort nag-suppression layered on top: if this isolate is
/// killed before it lands, the drained journal still completes the item and
/// cancels these same ids on launch (and the cancel is idempotent if Due
/// already fired). Salts 1/2/3 mirror [CompleteItem] (Due / Ready / Soon).
///
/// A repeating item's next occurrence does not exist until that replay, so
/// its reminders are set here from the payload (ADR 0031), under the ids the
/// replay will give it, which then replaces or cancels them. The journal
/// records the tap time, so both compute the same occurrence.
Future<void> _completeHeadless(
  String itemId,
  NotificationPayload payload,
  fln.NotificationResponse r,
) async {
  final tappedAt = DateTime.now();
  await _journalHeadless(r, at: tappedAt);
  final scheduler = LocalNotificationScheduler._headless();
  try {
    await cancelItemRemindersWhileClosed(itemId, scheduler);
    await scheduleNextOccurrenceReminders(
      payload,
      tappedAt: tappedAt,
      scheduler: scheduler,
    );
  } catch (e, st) {
    debugPrint('[notif] background complete FAILED item=$itemId: $e\n$st');
  }
}

Future<void> _rescheduleHeadless(int? id, RescheduleAt decision) async {
  if (id == null) return;
  final payload = decision.payload;
  try {
    // Through the scheduler, so a phone that does not allow exact alarms gets
    // a late reminder instead of none. No timeoutAfter: a snoozed re-post is
    // a fresh user-requested ping.
    await LocalNotificationScheduler._headless().schedule(
      // Same id rule as the foreground handler: standing reminders snooze
      // under a reserved id so the weekly repeat is not replaced.
      id: snoozeNotificationId(id, payload.kind),
      at: decision.at,
      title: payload.title,
      body: payload.body,
      payload: payload.encode(),
    );
  } catch (e, st) {
    debugPrint('[notif] background snooze FAILED id=$id: $e\n$st');
  }
}

/// Background-isolate initialization: no permission requests, and no iOS
/// categories, which would replace the app's registered ones.
const _headlessInit = fln.InitializationSettings(
  android: fln.AndroidInitializationSettings('ic_stat_trayzero'),
  iOS: fln.DarwinInitializationSettings(
    requestAlertPermission: false,
    requestBadgePermission: false,
    requestSoundPermission: false,
  ),
);

/// Method channel between this entry point and the Android widget receivers
/// (`WidgetTapReminders.kt`).
const widgetTapRemindersChannel = 'app.cleartray/widget_tap_reminders';

/// Entry point of the short-lived engine Android starts when a home-screen
/// widget completes an Item, or undoes that, while the app is not running.
/// Takes the taps one at a time, in order, until none is left; the native
/// side then destroys the engine. A live app is never sent taps: its widget
/// queue drain applies and reconciles them at once.
///
/// Same rules as a Done from a closed app ([notificationTapBackground]),
/// without the journal: the widget queue is the record of the tap.
///
/// Must stay top-level and `@pragma('vm:entry-point')`: native code starts
/// it by name, from this library.
@pragma('vm:entry-point')
Future<void> widgetTapReminders() async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  const channel = MethodChannel(widgetTapRemindersChannel);
  final scheduler = LocalNotificationScheduler._headless();
  while (true) {
    final String? raw;
    try {
      raw = await channel.invokeMethod<String>('take');
    } catch (e, st) {
      debugPrint('[notif] widget tap read FAILED: $e\n$st');
      return;
    }
    if (raw == null) return;
    final tap = WidgetTap.tryDecode(raw);
    if (tap == null) continue;
    try {
      await settleWidgetTapReminders(tap, scheduler: scheduler);
    } catch (e, st) {
      debugPrint('[notif] widget tap FAILED item=${tap.itemId}: $e\n$st');
    }
  }
}
