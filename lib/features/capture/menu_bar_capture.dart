import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../application/appearance_controller.dart';
import '../../application/providers.dart';
import '../../core/appearance_preferences.dart';
import '../../core/clock.dart';
import '../../core/platform_capabilities.dart';
import '../../domain/capture_lines.dart';
import '../../domain/entities/entities.dart';
import '../../domain/quick_capture_parser.dart';
import '../../l10n/gen/app_localizations.dart';
import '../settings/settings_controller.dart';

/// Capture from anywhere on macOS (ADR 0024). The native side
/// (`macos/Runner/QuickCapture.swift`) draws the menu-bar icon and the
/// capture box and registers the global shortcut; Dart owns the settings and
/// the strings, and saves what is typed.
///
/// Dart → native: `configure` (returns `{hotkeyRegistered}`),
/// `recordShortcut` (returns the pressed shortcut or null), `cancelRecording`.
/// Native → Dart: `capture` with `{title, notes}`.
const menuBarCaptureChannel = MethodChannel('app.trayzero/menu_bar_capture');

bool get _isMac => isDesktop && defaultTargetPlatform == TargetPlatform.macOS;

/// A global shortcut in the form Carbon's `RegisterEventHotKey` takes.
@immutable
class CaptureHotkey {
  const CaptureHotkey({
    required this.keyCode,
    required this.modifiers,
    required this.key,
  });

  /// From the native recorder's answer; null when it is incomplete.
  static CaptureHotkey? fromMap(Map<Object?, Object?>? map) {
    final keyCode = map?['keyCode'];
    final modifiers = map?['modifiers'];
    final key = map?['key'];
    if (keyCode is! int || modifiers is! int || key is! String) return null;
    return CaptureHotkey(keyCode: keyCode, modifiers: modifiers, key: key);
  }

  /// A macOS virtual key code (`kVK_*`).
  final int keyCode;

  /// Carbon modifier mask: [command], [shift], [option], [control].
  final int modifiers;

  /// The key as macOS menus show it; empty for Space, which [label]
  /// localizes.
  final String key;

  static const command = 1 << 8;
  static const shift = 1 << 9;
  static const option = 1 << 11;
  static const control = 1 << 12;
  static const spaceKeyCode = 49;

  /// ⌃⌥⌘Space: free in macOS and common apps, unlike ⌘Space (Spotlight),
  /// ⌃Space (input sources), ⌥⌘Space (Finder search) and ⌃⌥Space (Things'
  /// and OmniFocus's Quick Entry, likely on a GTD user's Mac).
  static const defaultHotkey = CaptureHotkey(
    keyCode: spaceKeyCode,
    modifiers: control | option | command,
    key: '',
  );

  /// In Apple's modifier order, e.g. "⌃⌥⌘Space".
  String label(AppLocalizations l10n) => [
    if (modifiers & control != 0) '⌃',
    if (modifiers & option != 0) '⌥',
    if (modifiers & shift != 0) '⇧',
    if (modifiers & command != 0) '⌘',
    keyCode == spaceKeyCode ? l10n.keySpace : key,
  ].join();

  String encode() => '$keyCode:$modifiers:$key';

  static CaptureHotkey? decode(String? stored) {
    if (stored == null) return null;
    final first = stored.indexOf(':');
    final second = first < 0 ? -1 : stored.indexOf(':', first + 1);
    if (second < 0) return null;
    final keyCode = int.tryParse(stored.substring(0, first));
    final modifiers = int.tryParse(stored.substring(first + 1, second));
    if (keyCode == null || modifiers == null) return null;
    return CaptureHotkey(
      keyCode: keyCode,
      modifiers: modifiers,
      key: stored.substring(second + 1),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is CaptureHotkey &&
      other.keyCode == keyCode &&
      other.modifiers == modifiers &&
      other.key == key;

  @override
  int get hashCode => Object.hash(keyCode, modifiers, key);
}

@immutable
class MenuBarCaptureSettings {
  const MenuBarCaptureSettings({
    this.showInMenuBar = true,
    this.hotkeyEnabled = true,
    this.hotkey = CaptureHotkey.defaultHotkey,
  });

  /// Also the window-close policy: while the icon shows, closing the window
  /// hides it and the app keeps running in the menu bar.
  final bool showInMenuBar;
  final bool hotkeyEnabled;
  final CaptureHotkey hotkey;

  MenuBarCaptureSettings copyWith({
    bool? showInMenuBar,
    bool? hotkeyEnabled,
    CaptureHotkey? hotkey,
  }) => MenuBarCaptureSettings(
    showInMenuBar: showInMenuBar ?? this.showInMenuBar,
    hotkeyEnabled: hotkeyEnabled ?? this.hotkeyEnabled,
    hotkey: hotkey ?? this.hotkey,
  );
}

class MenuBarCaptureController extends StateNotifier<MenuBarCaptureSettings> {
  MenuBarCaptureController(this._prefs)
    : super(
        MenuBarCaptureSettings(
          showInMenuBar: _prefs.getBool(showInMenuBarKey) ?? true,
          hotkeyEnabled: _prefs.getBool(hotkeyEnabledKey) ?? true,
          hotkey:
              CaptureHotkey.decode(_prefs.getString(hotkeyKey)) ??
              CaptureHotkey.defaultHotkey,
        ),
      );

  static const showInMenuBarKey = 'menu_bar_icon_enabled';
  static const hotkeyEnabledKey = 'capture_hotkey_enabled';
  static const hotkeyKey = 'capture_hotkey';

  final SharedPreferences _prefs;

  Future<void> setShowInMenuBar(bool on) async {
    state = state.copyWith(showInMenuBar: on);
    await _prefs.setBool(showInMenuBarKey, on);
  }

  Future<void> setHotkeyEnabled(bool on) async {
    state = state.copyWith(hotkeyEnabled: on);
    await _prefs.setBool(hotkeyEnabledKey, on);
  }

  Future<void> setHotkey(CaptureHotkey hotkey) async {
    state = state.copyWith(hotkey: hotkey, hotkeyEnabled: true);
    await _prefs.setString(hotkeyKey, hotkey.encode());
    await _prefs.setBool(hotkeyEnabledKey, true);
  }
}

final menuBarCaptureProvider =
    StateNotifierProvider<MenuBarCaptureController, MenuBarCaptureSettings>(
      (ref) => MenuBarCaptureController(ref.watch(sharedPreferencesProvider)),
    );

/// Whether macOS accepted the capture shortcut; null while it is off or not
/// yet answered.
final captureHotkeyRegisteredProvider = StateProvider<bool?>((ref) => null);

/// Connects the native menu-bar capture to the app on macOS: sends the
/// settings and localized strings whenever they change, and saves captures
/// through [captureItemProvider], the same use case as the capture field and
/// sheet. It lives above the router, so it keeps working while the window is
/// hidden.
class MenuBarCaptureBridge extends ConsumerStatefulWidget {
  const MenuBarCaptureBridge({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<MenuBarCaptureBridge> createState() =>
      _MenuBarCaptureBridgeState();
}

class _MenuBarCaptureBridgeState extends ConsumerState<MenuBarCaptureBridge> {
  late final bool _active = _isMac;
  String? _sent;
  CaptureDateLanguage? _dateLanguage = CaptureDateLanguage.english;

  @override
  void initState() {
    super.initState();
    if (_active) menuBarCaptureChannel.setMethodCallHandler(_handle);
  }

  @override
  void dispose() {
    if (_active) menuBarCaptureChannel.setMethodCallHandler(null);
    super.dispose();
  }

  Future<Object?> _handle(MethodCall call) async {
    if (call.method != 'capture') {
      throw MissingPluginException('No ${call.method} in Dart');
    }
    final args = (call.arguments as Map?) ?? const {};
    try {
      return await _save(
        args['title'] as String? ?? '',
        args['notes'] as String? ?? '',
      );
    } on _UnsavedLines catch (e) {
      throw PlatformException(code: 'save_failed', details: e.text);
    }
  }

  /// One Inbox Item per line with its quick-capture details (ADR 0007), as
  /// the bar's capture field saves; the notes go on each.
  Future<bool> _save(String text, String notes) async {
    final parsed = parseCaptureDraft(
      text,
      now: ref.read(clockProvider).now(),
      contexts: await ref.read(contextsProvider.future),
      projects: await ref.read(activeProjectsProvider.future),
      tags: await ref.read(tagsProvider.future),
      dateLanguage: _dateLanguage,
    ).lines;
    if (parsed.isEmpty) return false;
    final capture = ref.read(captureItemProvider);
    final trimmedNotes = notes.trim();
    final saved = <Item>[];
    try {
      for (final line in parsed) {
        saved.add(
          await capture(
            title: line.title.trim(),
            notes: trimmedNotes.isEmpty ? null : trimmedNotes,
            contextId: line.contextId,
            projectId: line.projectId,
            deferUntil: line.deferUntil,
            dueAt: line.dueAt,
            hasTime: line.hasTime,
            tagNames: line.tagNames,
          ),
        );
      }
    } catch (_) {
      // Hand back only the lines not saved, so a retry never duplicates.
      throw _UnsavedLines(
        [
          for (final line in captureLines(text).skip(saved.length)) line.text,
        ].join('\n'),
      );
    }
    return true;
  }

  Future<void> _configure(String json, MenuBarCaptureSettings settings) async {
    try {
      final result = await menuBarCaptureChannel
          .invokeMapMethod<String, Object?>('configure', jsonDecode(json));
      if (!mounted || json != _sent) return;
      ref.read(captureHotkeyRegisteredProvider.notifier).state =
          settings.hotkeyEnabled ? (result?['hotkeyRegistered'] == true) : null;
    } on MissingPluginException {
      // A build without the native side, such as a widget test.
    } on PlatformException {
      // The icon and shortcut stay as they were; the app itself is fine.
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_active) return widget.child;
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(menuBarCaptureProvider);
    _dateLanguage = CaptureDateLanguage.ofLocale(l10n.localeName);
    final textSize = ref.watch(appearanceProvider.select((a) => a.textSize));
    final json = jsonEncode(
      menuBarCaptureConfiguration(settings, l10n, textSize: textSize),
    );
    if (json != _sent) {
      _sent = json;
      unawaited(_configure(json, settings));
    }
    return widget.child;
  }
}

/// What `configure` sends: the window-close policy and icon, the shortcut
/// (null when off), and the capture box's text size in percent (ADR 0035) and
/// strings.
@visibleForTesting
Map<String, Object?> menuBarCaptureConfiguration(
  MenuBarCaptureSettings settings,
  AppLocalizations l10n, {
  int textSize = defaultTextSizePercent,
}) => {
  'showInMenuBar': settings.showInMenuBar,
  'hotkey': settings.hotkeyEnabled
      ? {
          'keyCode': settings.hotkey.keyCode,
          'modifiers': settings.hotkey.modifiers,
        }
      : null,
  'textSize': textSize,
  'strings': {
    'iconLabel': l10n.captureToInbox,
    'placeholder': l10n.captureToInbox,
    'notes': l10n.notesLabel,
    'added': l10n.quickCaptureAdded,
    'failed': l10n.saveError,
    'open': l10n.openTrayzero,
    'quit': l10n.quitTrayzero,
  },
};

class _UnsavedLines implements Exception {
  const _UnsavedLines(this.text);
  final String text;
}
