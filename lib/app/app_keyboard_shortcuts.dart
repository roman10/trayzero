import 'dart:async';
import 'dart:ui' show AppExitResponse;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/platform_capabilities.dart';
import '../features/capture/capture_sheet.dart';
import '../features/common/keyboard_shortcut_actions.dart';
import '../features/item_edit/item_edit_screen.dart';
import '../features/settings/feedback_links.dart';
import '../features/settings/settings_controller.dart';
import '../features/shell/app_shell.dart';
import '../l10n/gen/app_localizations.dart';
import 'router.dart';

const _desktopCommands = MethodChannel('app.trayzero/desktop_commands');

/// Flutter → native: which menu commands Flutter would currently accept, so
/// the macOS menu can disable the rest.
const _desktopMenuState = MethodChannel('app.trayzero/desktop_menu_state');

const _macSettingsShortcut = SingleActivator(
  LogicalKeyboardKey.comma,
  meta: true,
  includeRepeats: false,
);
const _macBackShortcut = SingleActivator(
  LogicalKeyboardKey.bracketLeft,
  meta: true,
  includeRepeats: false,
);
const _escape = SingleActivator(LogicalKeyboardKey.escape);
const _macSectionKeys = [
  LogicalKeyboardKey.digit1,
  LogicalKeyboardKey.digit2,
  LogicalKeyboardKey.digit3,
  LogicalKeyboardKey.digit4,
  LogicalKeyboardKey.digit5,
];

@visibleForTesting
final trayzeroFeedbackUri = Uri(
  scheme: 'mailto',
  path: trayzeroSupportEmail,
  query: 'subject=${Uri.encodeComponent('Trayzero feedback')}',
);

enum _AppCommand { search, capture, settings }

/// App commands are independent of the current navigation layout.
///
/// On macOS the native menu (see `AppDelegate.swift`) forwards Capture,
/// Search, Settings, Close, Back, the Go sections and Send Feedback here over
/// `app.trayzero/desktop_commands`. Every new binding is desktop-only; phones
/// and tablets, including iPad hardware keyboards, keep Search and Capture.
class AppKeyboardShortcuts extends ConsumerStatefulWidget {
  const AppKeyboardShortcuts({
    required this.router,
    required this.child,
    super.key,
  });

  final GoRouter router;
  final Widget child;

  @override
  ConsumerState<AppKeyboardShortcuts> createState() =>
      _AppKeyboardShortcutsState();
}

class _AppKeyboardShortcutsState extends ConsumerState<AppKeyboardShortcuts> {
  bool _hasNativeMenu = false;
  Map<String, String>? _menuLabels;
  Map<String, bool>? _menuState;
  bool _menuStateScheduled = false;
  AppLifecycleListener? _exitListener;
  bool _exitBlockedBySaveError = false;

  bool get _isMac => isDesktop && defaultTargetPlatform == TargetPlatform.macOS;

  @override
  void initState() {
    super.initState();
    if (!isDesktop) return;
    _exitListener = AppLifecycleListener(onExitRequested: _onExitRequested);
    if (_isMac) {
      _desktopCommands.setMethodCallHandler(_handleMenu);
      _hasNativeMenu = true;
      FocusManager.instance.addListener(_scheduleMenuState);
      widget.router.routerDelegate.addListener(_scheduleMenuState);
      _scheduleMenuState();
    }
  }

  @override
  void dispose() {
    _exitListener?.dispose();
    if (_hasNativeMenu) {
      _desktopCommands.setMethodCallHandler(null);
      FocusManager.instance.removeListener(_scheduleMenuState);
      widget.router.routerDelegate.removeListener(_scheduleMenuState);
    }
    super.dispose();
  }

  /// Quitting saves editor text still waiting for its debounce. Capture
  /// drafts guard themselves (see `CaptureSheet`).
  Future<AppExitResponse> _onExitRequested() async {
    if (await ItemEditScreen.flushOpenEditors()) {
      _exitBlockedBySaveError = false;
      return AppExitResponse.exit;
    }
    // The editor shows the save error. A second quit is honored, so a broken
    // database can never trap the user in the app.
    if (_exitBlockedBySaveError) return AppExitResponse.exit;
    _exitBlockedBySaveError = true;
    return AppExitResponse.cancel;
  }

  void _syncMenuLabels(AppLocalizations l10n, bool referencePinned) {
    final tabs = shellTabs(referencePinned: referencePinned);
    final labels = {
      'capture': l10n.capture,
      'search': l10n.search,
      'settings': l10n.settings,
      'back': l10n.back,
      for (var i = 0; i < tabs.length; i++)
        'section${i + 1}': navTabLabel(l10n, tabs[i].labelKey),
      'help': l10n.trayzeroHelp,
      'feedback': '${l10n.sendFeedback}…',
    };
    if (mapEquals(labels, _menuLabels)) return;
    _menuLabels = labels;
    unawaited(_invokeNative(_desktopCommands, 'setLabels', labels));
  }

  void _scheduleMenuState() {
    if (_menuStateScheduled) return;
    _menuStateScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _menuStateScheduled = false;
      if (!mounted) return;
      final state = {
        'commands': _canRunPageCommand(fromMenu: true),
        'back': widget.router.canPop(),
      };
      if (mapEquals(state, _menuState)) return;
      _menuState = state;
      unawaited(_invokeNative(_desktopMenuState, 'setState', state));
    });
    // Route and focus changes do not always schedule a frame on their own.
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  Future<void> _invokeNative(
    MethodChannel channel,
    String method,
    Object arguments,
  ) async {
    try {
      await channel.invokeMethod<void>(method, arguments);
    } on MissingPluginException {
      // Widget tests have no native menu.
    }
  }

  Future<bool> _handleMenu(MethodCall call) async => switch (call.method) {
    'search' => _dispatch(_AppCommand.search, _menuPageContext()),
    'capture' => _dispatch(_AppCommand.capture, _menuPageContext()),
    'settings' => _dispatch(_AppCommand.settings, _menuPageContext()),
    'close' || 'back' => _popTopmost(),
    'section' => _selectSection(call.arguments as int, fromMenu: true),
    'feedback' => _sendFeedback(),
    _ => false,
  };

  KeyEventResult _handleKey(FocusNode _, KeyEvent event) {
    final platform = Theme.of(context).platform;
    final keyboard = HardwareKeyboard.instance;
    final command = switch (event) {
      _ when searchShortcut(platform).accepts(event, keyboard) =>
        _AppCommand.search,
      _ when captureShortcut(platform).accepts(event, keyboard) =>
        _AppCommand.capture,
      _
          when _isMac &&
              platform == TargetPlatform.macOS &&
              _macSettingsShortcut.accepts(event, keyboard) =>
        _AppCommand.settings,
      _ => null,
    };
    if (command != null) {
      return _dispatch(command, _focusedPageContext())
          ? KeyEventResult.handled
          : KeyEventResult.ignored;
    }
    if (!isDesktop) return KeyEventResult.ignored;
    if (_isMac && platform == TargetPlatform.macOS) {
      for (var i = 0; i < _macSectionKeys.length; i++) {
        final shortcut = SingleActivator(
          _macSectionKeys[i],
          meta: true,
          includeRepeats: false,
        );
        if (shortcut.accepts(event, keyboard)) {
          return _selectSection(i + 1)
              ? KeyEventResult.handled
              : KeyEventResult.ignored;
        }
      }
      if (_macBackShortcut.accepts(event, keyboard)) {
        return _popTopmost() ? KeyEventResult.handled : KeyEventResult.ignored;
      }
    }
    // Esc leaves a full page. Dialogs, menus and text fields keep their own
    // Esc handling: they sit closer to focus, and pages are only popped when
    // nothing modal is open and no text field has focus.
    if (_escape.accepts(event, keyboard) &&
        _focusedPageContext() != null &&
        !_textFieldFocused() &&
        _popTopmost()) {
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  /// Menu commands can arrive before any page has keyboard focus, so they
  /// fall back to the top page route (see [macMenuPageContext]). Keys only
  /// act on the focused page.
  BuildContext? _menuPageContext() {
    final page = macMenuPageContext();
    if (page == null) return null;
    return _focusedPageContext() ?? page;
  }

  bool _canRunPageCommand({bool fromMenu = false}) =>
      (fromMenu ? _menuPageContext() : _focusedPageContext()) != null &&
      widget.router.state.uri.path != '/onboarding';

  /// Pops the topmost dialog or page, as the system Back does. Returns false
  /// at a root tab, so the native ⌘W can close the window instead.
  bool _popTopmost() {
    if (!widget.router.canPop()) return false;
    unawaited(widget.router.routerDelegate.popRoute());
    return true;
  }

  /// Selects the [section]th shell tab (1-based), matching the side rail.
  bool _selectSection(int section, {bool fromMenu = false}) {
    if (!_canRunPageCommand(fromMenu: fromMenu)) return false;
    final tabs = shellTabs(
      referencePinned: ref.read(referenceTabEnabledProvider),
    );
    if (section < 1 || section > tabs.length) return false;
    unawaited(_goToTab(tabs[section - 1].path));
    return true;
  }

  Future<void> _goToTab(String path) async {
    final router = widget.router;
    if (router.state.uri.toString() == path) return;
    // Switching sections replaces the page stack without popping it, so save
    // an open editor first, as the rail inside an item workspace does.
    if (!await ItemEditScreen.flushOpenEditors()) return;
    if (!mounted) return;
    router.go(path);
  }

  Future<bool> _sendFeedback() async {
    final context = widget.router.routerDelegate.navigatorKey.currentContext;
    if (context == null) return false;
    var opened = false;
    try {
      opened = await ref.read(externalLinkLauncherProvider)(
        trayzeroFeedbackUri,
      );
    } catch (_) {
      // Fall through to the address when no mail app is configured.
    }
    if (opened || !context.mounted) return true;
    final l10n = AppLocalizations.of(context);
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.sendFeedback),
        content: const SelectableText(trayzeroSupportEmail),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.ok),
          ),
        ],
      ),
    );
    return true;
  }

  bool _dispatch(_AppCommand command, BuildContext? context) {
    final router = widget.router;
    final uri = router.state.uri;
    final current = uri.path;
    if (context == null || current == '/onboarding') return false;

    switch (command) {
      case _AppCommand.search:
        final canRefocus =
            current == '/search' ||
            (isDesktop && uri.queryParameters['workspace'] == 'search');
        if (canRefocus &&
            Actions.maybeInvoke(context, const FocusSearchIntent()) == true) {
          return true;
        }
        if (current != '/search' &&
            router.routeInformationProvider.value.uri.path != '/search') {
          // Also guard a second invocation before the first push is built.
          unawaited(router.push('/search'));
        }
      case _AppCommand.capture:
        unawaited(showCaptureSheet(context));
      case _AppCommand.settings:
        // Settings is a side-rail section on desktop.
        unawaited(_goToTab('/settings'));
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    if (_hasNativeMenu) {
      _syncMenuLabels(
        AppLocalizations.of(context),
        ref.watch(referenceTabEnabledProvider),
      );
    }
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: _handleKey,
      child: widget.child,
    );
  }
}

bool _textFieldFocused() {
  final context = FocusManager.instance.primaryFocus?.context;
  return context != null &&
      context.findAncestorWidgetOfExactType<EditableText>() != null;
}

// A tab can still be current in its nested navigator behind a root dialog.
// Walk the parent routes as well before dispatching a page-level command.
BuildContext? _focusedPageContext() {
  final context = FocusManager.instance.primaryFocus?.context;
  if (context == null || !context.mounted) return null;
  var route = ModalRoute.of(context);
  if (route == null) return null;
  while (route != null) {
    if (route is! PageRoute || !route.isCurrent || route.fullscreenDialog) {
      return null;
    }
    final navigator = route.navigator;
    if (navigator == null) return null;
    route = ModalRoute.of(navigator.context);
  }
  return context;
}
