import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/locale_resolution.dart';
import '../../core/first_weekday.dart';
import '../../core/home_widget_bridge.dart' show WidgetTextSize;
import '../../core/platform_capabilities.dart';
import '../../application/today_opt_in_migration.dart' show todayEnabledPrefKey;

const _kAppLocale = 'app_locale';
const _kOnboardingComplete = 'onboarding_complete_v1';
const _kSeededSample = 'seeded_sample_v1';
const _kWeeklyReviewReminder = 'weekly_review_reminder_enabled';
const _kLeadTimeMinutes = 'reminder_lead_time_minutes';
const _kDeferSurfaceMinutes = 'defer_surface_minutes';
const _kHapticsEnabled = 'haptics_enabled';
const _kSkipDelegation = 'skip_delegation';
const _kCrashReportingEnabled = 'crash_reporting_enabled';
const _kBackupReminderEnabled = 'backup_reminder_enabled';
const _kNotificationPrimed = 'notification_primed_v1';
const _kBackupPromptDone = 'backup_prompt_done_v1';
const _kTodayEnabled = todayEnabledPrefKey;
const _kWidgetTextSize = 'widget_text_size';
const _kShowKeyHints = 'show_key_hints_v1';
const _kDesktopBackupLastSaved = 'desktop_backup_last_saved_ms';
const _kDesktopBackupPromptSnoozed = 'desktop_backup_prompt_snoozed_ms';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('Must be overridden in ProviderScope');
});

/// In-app language override. `null` means follow the system locale (the
/// default and the behaviour before this setting existed). A non-null value is
/// one of [appSupportedLocales]. [main] reads the same pref at
/// bootstrap so first-run seed data lands in the chosen language.
class LocaleController extends StateNotifier<Locale?> {
  LocaleController(this._prefs) : super(localeFromTag(_prefs.getString(_kAppLocale)));
  final SharedPreferences _prefs;

  Future<void> set(Locale? locale) async {
    state = locale;
    if (locale == null) {
      await _prefs.remove(_kAppLocale);
    } else {
      await _prefs.setString(_kAppLocale, localeToTag(locale));
    }
  }
}

final localeOverrideProvider =
    StateNotifierProvider<LocaleController, Locale?>((ref) {
  return LocaleController(ref.watch(sharedPreferencesProvider));
});

/// The day date pickers start their weeks on. Device-local, like the language.
class FirstWeekdayController extends StateNotifier<FirstWeekday> {
  FirstWeekdayController(this._prefs)
    : super(
        FirstWeekday.values.asNameMap()[_prefs.getString(_key)] ??
            FirstWeekday.system,
      );

  static const _key = 'first_weekday';
  final SharedPreferences _prefs;

  Future<void> set(FirstWeekday day) async {
    state = day;
    await _prefs.setString(_key, day.name);
  }
}

final firstWeekdayProvider =
    StateNotifierProvider<FirstWeekdayController, FirstWeekday>(
      (ref) => FirstWeekdayController(ref.watch(sharedPreferencesProvider)),
    );

class OnboardingController extends StateNotifier<bool> {
  OnboardingController(this._prefs)
      : super(_prefs.getBool(_kOnboardingComplete) ?? false);
  final SharedPreferences _prefs;

  Future<void> complete() async {
    state = true;
    await _prefs.setBool(_kOnboardingComplete, true);
  }

  Future<void> reset() async {
    state = false;
    await _prefs.setBool(_kOnboardingComplete, false);
  }
}

final onboardingCompleteProvider =
    StateNotifierProvider<OnboardingController, bool>((ref) {
  return OnboardingController(ref.watch(sharedPreferencesProvider));
});

final sampleSeededProvider = Provider<bool>((ref) =>
    ref.watch(sharedPreferencesProvider).getBool(_kSeededSample) ?? false);

Future<void> markSampleSeeded(SharedPreferences prefs) =>
    prefs.setBool(_kSeededSample, true);

final weeklyReviewReminderProvider =
    StateNotifierProvider<_BoolPref, bool>((ref) {
  return _BoolPref(
    prefs: ref.watch(sharedPreferencesProvider),
    key: _kWeeklyReviewReminder,
    defaultValue: true,
  );
});

/// Minutes before an item's due time to fire an extra "Soon:" reminder
/// (a GTD tickler). 0 means off; defaults to 60 (a one-hour heads-up) so a
/// fresh install warns ahead of the deadline rather than only at it. The
/// launch re-arm ([RearmItemReminders]) reconciles every active dated item
/// against this value, so a new default takes effect for existing
/// items on the next launch, and a change in Settings at once
/// ([RearmOnSettingChange]) — no per-item re-save needed.
final reminderLeadTimeProvider =
    StateNotifierProvider<_IntPref, int>((ref) {
  return _IntPref(
    prefs: ref.watch(sharedPreferencesProvider),
    key: _kLeadTimeMinutes,
    defaultValue: 60,
  );
});

/// Minutes since local midnight at which a date without a time reminds
/// (default 09:00 = 540): the "Ready:" of a start date, the "Due:" of a due
/// date or an all-day Calendar item. A deferred item itself becomes visible
/// in Next Actions at the start of its day regardless; only the nudge is
/// bound to this hour. Existing reminders move
/// with it ([RearmOnSettingChange]).
final deferSurfaceMinutesProvider =
    StateNotifierProvider<_IntPref, int>((ref) {
  return _IntPref(
    prefs: ref.watch(sharedPreferencesProvider),
    key: _kDeferSurfaceMinutes,
    defaultValue: 540,
  );
});

/// Always false on desktop: the toggle is hidden there and the engine has no
/// `HapticFeedback` handler (calls throw `MissingPluginException` on macOS).
final hapticsEnabledProvider =
    StateNotifierProvider<_BoolPref, bool>((ref) {
  if (isDesktop) {
    return _FixedBoolPref(
      prefs: ref.watch(sharedPreferencesProvider),
      key: _kHapticsEnabled,
      value: false,
    );
  }
  return _BoolPref(
    prefs: ref.watch(sharedPreferencesProvider),
    key: _kHapticsEnabled,
    defaultValue: true,
  );
});

final referenceTabEnabledProvider = StateNotifierProvider<_BoolPref, bool>((ref) {
  return _BoolPref(
    prefs: ref.watch(sharedPreferencesProvider),
    key: 'reference_tab_enabled_v1',
    defaultValue: false,
  );
});

final skipDelegationProvider = StateNotifierProvider<_BoolPref, bool>((ref) {
  return _BoolPref(
    prefs: ref.watch(sharedPreferencesProvider),
    key: _kSkipDelegation,
    defaultValue: false,
  );
});

final crashReportingEnabledProvider =
    StateNotifierProvider<_BoolPref, bool>((ref) {
  return _BoolPref(
    prefs: ref.watch(sharedPreferencesProvider),
    key: _kCrashReportingEnabled,
    defaultValue: false, // Privacy-first: opt-in only.
  );
});

final backupReminderEnabledProvider =
    StateNotifierProvider<_BoolPref, bool>((ref) {
  return _BoolPref(
    prefs: ref.watch(sharedPreferencesProvider),
    key: _kBackupReminderEnabled,
    defaultValue: false,
  );
});

/// Whether the one-time pre-permission rationale ("Turn on reminders?") has
/// been shown. Set true the moment it is displayed — on *either* Continue or
/// Not now — so we never re-nag; Settings → Reminders stays the always-on
/// recovery path. Default false (never shown).
final notificationPrimedProvider =
    StateNotifierProvider<_BoolPref, bool>((ref) {
  return _BoolPref(
    prefs: ref.watch(sharedPreferencesProvider),
    key: _kNotificationPrimed,
    defaultValue: false,
  );
});

/// True once the one-time "turn on automatic backups" prompt was dismissed or
/// accepted. Never reset: the prompt is shown at most once (ADR 0013).
final backupPromptDoneProvider = StateNotifierProvider<_BoolPref, bool>((ref) {
  return _BoolPref(
    prefs: ref.watch(sharedPreferencesProvider),
    key: _kBackupPromptDone,
    defaultValue: false,
  );
});

/// When a manual "Save backup…" last succeeded on desktop, where there are no
/// automatic folder backups and the only copy of the data is the app sandbox.
/// `null` until the first successful save.
final desktopBackupLastSavedProvider =
    StateNotifierProvider<_DateTimePref, DateTime?>((ref) {
      return _DateTimePref(
        prefs: ref.watch(sharedPreferencesProvider),
        key: _kDesktopBackupLastSaved,
      );
    });

/// When the desktop "save a backup" nudge was last dismissed. Unlike the
/// mobile prompt it only snoozes: an unsaved desktop library keeps needing a
/// backup, so the nudge returns after a week.
final desktopBackupPromptSnoozedProvider =
    StateNotifierProvider<_DateTimePref, DateTime?>((ref) {
      return _DateTimePref(
        prefs: ref.watch(sharedPreferencesProvider),
        key: _kDesktopBackupPromptSnoozed,
      );
    });

/// Whether the Do tab offers the Today view: Today stars, the daily plan, and
/// carry-over (ADR 0007). Off by default, because GTD's Engage step is the
/// Calendar band plus Next Actions; daily planning is an opt-in layer on top.
/// Turning it off hides that layer and keeps existing focus data. People who
/// used Today before it became opt-in keep it on ([migrateTodayOptIn]).
final todayEnabledProvider = StateNotifierProvider<_BoolPref, bool>((ref) {
  return _BoolPref(
    prefs: ref.watch(sharedPreferencesProvider),
    key: _kTodayEnabled,
    defaultValue: false,
  );
});

/// Whether desktop lists and Clarify name their keys (J, K, Space…). On until
/// the hints' ✕ closes them, everywhere at once; the macOS View menu and the
/// command palette bring them back. The keys themselves always work.
final showKeyHintsProvider = StateNotifierProvider<_BoolPref, bool>((ref) {
  return _BoolPref(
    prefs: ref.watch(sharedPreferencesProvider),
    key: _kShowKeyHints,
    defaultValue: true,
  );
});

/// Appearance › Widget text, applied to every home-screen widget. Mobile
/// startup mirrors the value to native widget storage on launch and on every
/// change. A failed save restores the previous value and returns false.
class WidgetTextSizeController extends StateNotifier<WidgetTextSize> {
  WidgetTextSizeController(this._prefs)
    : super(
        WidgetTextSize.fromId(switch (_prefs.get(_kWidgetTextSize)) {
          final String id => id,
          _ => null,
        }),
      );

  final SharedPreferences _prefs;
  int _revision = 0;

  Future<bool> set(WidgetTextSize size) async {
    if (size == state) return true;
    final previous = state;
    final revision = ++_revision;
    state = size;
    var saved = false;
    try {
      saved = await _prefs.setString(_kWidgetTextSize, size.id);
    } on Object {
      saved = false;
    }
    // An older failed write must not undo a newer choice.
    if (!saved && mounted && revision == _revision) state = previous;
    return saved;
  }
}

enum WidgetTone { auto, light, dark }

class WidgetColors {
  const WidgetColors({
    this.background = WidgetTone.auto,
    this.foreground = WidgetTone.auto,
    this.opacity = 100,
  });

  final WidgetTone background;
  final WidgetTone foreground;
  final int opacity;

  String encode() => jsonEncode({
    'background': background.name,
    'foreground': foreground.name,
    'opacity': opacity,
  });

  static WidgetColors decode(Object? raw) {
    if (raw is! String) return const WidgetColors();
    try {
      final data = jsonDecode(raw);
      if (data is! Map<String, dynamic>) return const WidgetColors();
      WidgetTone tone(String key) => WidgetTone.values.firstWhere(
        (tone) => tone.name == data[key],
        orElse: () => WidgetTone.auto,
      );
      final opacity = data['opacity'];
      return WidgetColors(
        background: tone('background'),
        foreground: tone('foreground'),
        opacity: opacity is int ? opacity.clamp(0, 100) : 100,
      );
    } on FormatException {
      return const WidgetColors();
    }
  }
}

class WidgetColorsController extends StateNotifier<WidgetColors> {
  WidgetColorsController(this._prefs)
    : super(WidgetColors.decode(_prefs.get(_key)));

  static const _key = 'widget_colors';
  final SharedPreferences _prefs;
  Future<bool> _pending = Future.value(true);

  Future<bool> update({
    WidgetTone? background,
    WidgetTone? foreground,
    int? opacity,
  }) {
    // Apply rapid changes in order, building on the last successful write.
    return _pending = _pending.then((_) async {
      if (!mounted) return false;
      final next = WidgetColors(
        background: background ?? state.background,
        foreground: foreground ?? state.foreground,
        opacity: opacity ?? state.opacity,
      );
      try {
        final saved = await _prefs.setString(_key, next.encode());
        if (mounted && saved) state = next;
        return saved;
      } on Object {
        return false;
      }
    });
  }
}

final widgetColorsProvider =
    StateNotifierProvider<WidgetColorsController, WidgetColors>((ref) {
      return WidgetColorsController(ref.watch(sharedPreferencesProvider));
    });

class WidgetClockController extends StateNotifier<bool> {
  WidgetClockController(this._prefs) : super(_prefs.get(_key) == true);

  static const _key = 'widget_clock_enabled';
  final SharedPreferences _prefs;
  bool _saving = false;

  Future<bool> set(bool enabled) async {
    if (_saving || enabled == state) return true;
    _saving = true;
    try {
      final saved = await _prefs.setBool(_key, enabled);
      if (saved && mounted) state = enabled;
      return saved;
    } on Object {
      return false;
    } finally {
      _saving = false;
    }
  }
}

final widgetClockProvider = StateNotifierProvider<WidgetClockController, bool>(
  (ref) => WidgetClockController(ref.watch(sharedPreferencesProvider)),
);

final widgetTextSizeProvider =
    StateNotifierProvider<WidgetTextSizeController, WidgetTextSize>((ref) {
      return WidgetTextSizeController(ref.watch(sharedPreferencesProvider));
    });

enum ActionPriorityMode { disabled, highestFirst, usualOrder }

class ActionPriorityModeController extends StateNotifier<ActionPriorityMode> {
  ActionPriorityModeController(this._prefs)
    : super(
        ActionPriorityMode.values.asNameMap()[_prefs.getString(_key)] ??
            ActionPriorityMode.disabled,
      );

  static const _key = 'action_priority_mode';

  /// The last sort chosen while priorities were on, so switching priorities
  /// off and back on restores it instead of resetting to highest-first.
  static const _sortKey = 'action_priority_sort';
  final SharedPreferences _prefs;

  Future<void> set(ActionPriorityMode mode) async {
    state = mode;
    await _prefs.setString(_key, mode.name);
    if (mode != ActionPriorityMode.disabled) {
      await _prefs.setString(_sortKey, mode.name);
    }
  }

  /// Turns priorities on with the last chosen sort, or off.
  Future<void> setEnabled(bool on) async {
    if (!on) {
      // set() already records the sort; this also covers people who chose it
      // before the sort was stored separately.
      if (state != ActionPriorityMode.disabled) {
        await _prefs.setString(_sortKey, state.name);
      }
      return set(ActionPriorityMode.disabled);
    }
    if (state != ActionPriorityMode.disabled) return;
    final sort = _prefs.getString(_sortKey);
    await set(
      sort == ActionPriorityMode.usualOrder.name
          ? ActionPriorityMode.usualOrder
          : ActionPriorityMode.highestFirst,
    );
  }
}

final actionPriorityModeProvider =
    StateNotifierProvider<ActionPriorityModeController, ActionPriorityMode>((
      ref,
    ) {
      return ActionPriorityModeController(ref.watch(sharedPreferencesProvider));
    });

class _BoolPref extends StateNotifier<bool> {
  _BoolPref({
    required this.prefs,
    required this.key,
    required bool defaultValue,
  }) : super(prefs.getBool(key) ?? defaultValue);

  final SharedPreferences prefs;
  final String key;

  Future<void> set(bool v) async {
    state = v;
    await prefs.setBool(key, v);
  }
}

/// A [_BoolPref] pinned to [value] regardless of the stored pref; [set] is a
/// no-op. Used where a setting does not apply to the current platform.
class _FixedBoolPref extends _BoolPref {
  _FixedBoolPref({
    required super.prefs,
    required super.key,
    required bool value,
  }) : super(defaultValue: value) {
    state = value;
  }

  @override
  Future<void> set(bool v) async {}
}

class _IntPref extends StateNotifier<int> {
  _IntPref({
    required this.prefs,
    required this.key,
    required int defaultValue,
  }) : super(prefs.getInt(key) ?? defaultValue);

  final SharedPreferences prefs;
  final String key;

  Future<void> set(int v) async {
    state = v;
    await prefs.setInt(key, v);
  }
}

class _DateTimePref extends StateNotifier<DateTime?> {
  _DateTimePref({required this.prefs, required this.key})
    : super(switch (prefs.getInt(key)) {
        final ms? => DateTime.fromMillisecondsSinceEpoch(ms),
        null => null,
      });

  final SharedPreferences prefs;
  final String key;

  Future<void> set(DateTime v) async {
    state = v;
    await prefs.setInt(key, v.millisecondsSinceEpoch);
  }
}
