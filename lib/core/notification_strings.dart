import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'notification_intent.dart';

/// The words the OS shows around a notification rather than inside it:
/// action button labels and the Android channel name. The scheduler applies
/// them (see [NotificationScheduler.setLabels]) and persists them, because a
/// headless Snooze re-posts its notification from a background isolate that
/// has no localization or Riverpod.
class NotificationLabels {
  const NotificationLabels({
    required this.actions,
    this.compactActions = const {},
    required this.channelName,
    required this.channelDescription,
  });

  final Map<NotificationAction, String> actions;

  /// Shorter labels for a row of three buttons, which Android puts side by
  /// side. An action without one uses its label in [actions].
  final Map<NotificationAction, String> compactActions;
  final String channelName;
  final String channelDescription;

  /// Used before the app language is known and by tests.
  static const english = NotificationLabels(
    actions: {
      NotificationAction.snooze: 'Snooze 1 day',
      NotificationAction.snooze10Minutes: 'Snooze 10 minutes',
      NotificationAction.snooze1Hour: 'Snooze 1 hour',
      NotificationAction.snoozeTomorrow: 'Snooze until tomorrow',
      NotificationAction.done: 'Mark done',
      NotificationAction.moveToNextActions: 'Move to Next Actions',
      NotificationAction.startReview: 'Start review',
      NotificationAction.backupNow: 'Back up now',
    },
    compactActions: {
      NotificationAction.done: 'Done',
      NotificationAction.snooze10Minutes: 'In 10 min',
      NotificationAction.snooze1Hour: 'In 1 hour',
      NotificationAction.snoozeTomorrow: 'Tomorrow',
    },
    channelName: 'Reminders',
    channelDescription: 'Trayzero reminders for tasks and reviews',
  );

  String actionLabel(NotificationAction action, {bool compact = false}) =>
      (compact ? compactActions[action] : null) ??
      actions[action] ??
      english.actions[action]!;

  /// Keyed by the stable action ids, never enum names.
  String encode() => jsonEncode({
    'channel': channelName,
    'channelDescription': channelDescription,
    'actions': {for (final e in actions.entries) e.key.id: e.value},
    'compact': {for (final e in compactActions.entries) e.key.id: e.value},
  });

  /// Null for anything missing or malformed; callers fall back to English.
  static NotificationLabels? tryDecode(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      Map<NotificationAction, String> labels(Object? raw) => {
        if (raw is Map)
          for (final e in raw.entries)
            if (NotificationAction.fromId(e.key as String?) case final a?)
              if (e.value is String) a: e.value as String,
      };
      return NotificationLabels(
        actions: labels(decoded['actions']),
        compactActions: labels(decoded['compact']),
        channelName: decoded['channel'] as String? ?? english.channelName,
        channelDescription: decoded['channelDescription'] as String? ??
            english.channelDescription,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  bool operator ==(Object other) =>
      other is NotificationLabels && other.encode() == encode();

  @override
  int get hashCode => encode().hashCode;
}

/// Reminder copy in the app's current language. The composition root
/// resolves it from the app language; use cases only format with it, so the
/// application layer never touches a `BuildContext` or generated
/// localizations. Titles and bodies are written into each payload when a
/// reminder is scheduled, so a Snoozed notification keeps the language it was
/// posted in until the next re-arm replaces it.
class NotificationStrings {
  const NotificationStrings({
    required this.dueTitle,
    required this.soonTitle,
    required this.readyTitle,
    required this.readyBody,
    required this.weeklyReviewTitle,
    required this.weeklyReviewBody,
    required this.backupTitle,
    required this.backupBody,
    required this.labels,
  });

  final String Function(String itemTitle) dueTitle;
  final String Function(String itemTitle) soonTitle;
  final String Function(String itemTitle) readyTitle;
  final String readyBody;
  final String weeklyReviewTitle;
  final String weeklyReviewBody;
  final String backupTitle;
  final String backupBody;
  final NotificationLabels labels;

  static const english = NotificationStrings(
    dueTitle: _englishDue,
    soonTitle: _englishSoon,
    readyTitle: _englishReady,
    readyBody: 'Your deferred item is now available.',
    weeklyReviewTitle: 'Weekly review time',
    weeklyReviewBody:
        'Run through your inbox, lists and projects to keep your system '
        'trustworthy.',
    backupTitle: 'Back up your Trayzero data',
    backupBody: 'Open More → Backup & restore to save a copy off this device.',
    labels: NotificationLabels.english,
  );
}

String _englishDue(String title) => 'Due: $title';
String _englishSoon(String title) => 'Soon: $title';
String _englishReady(String title) => 'Ready: $title';

/// Overridden by the composition root with the app-language strings.
final notificationStringsProvider = Provider<NotificationStrings>(
  (ref) => NotificationStrings.english,
);
