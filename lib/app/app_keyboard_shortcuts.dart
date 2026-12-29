import 'dart:async';
import 'dart:ui' show AppExitResponse;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../application/appearance_controller.dart';
import '../application/providers.dart' show resumableWeeklyReviewProvider;
import '../application/settle_reminders.dart';
import '../core/appearance_preferences.dart';
import '../core/desktop_window.dart';
import '../core/platform_capabilities.dart';
import '../features/capture/capture_sheet.dart';
import '../features/common/keyboard_shortcut_actions.dart';
import '../features/common/leave_guard.dart';
import '../features/common/page_find_field.dart';
import '../features/common/undo_snack_bar.dart';
import '../features/settings/feedback_links.dart';
import '../features/settings/settings_controller.dart';
import '../features/search/command_palette.dart';
import '../features/search/command_palette_controller.dart';
import '../features/shell/app_shell.dart';
import '../features/shell/shell_destinations.dart';
import '../infrastructure/updates/method_channel_native_updater.dart';
import '../l10n/gen/app_localizations.dart';
import 'mac_menu_bar.dart';
import 'router.dart';

/// Native → Flutter commands (`AppDelegate.swift`) arrive on
/// [desktopCommandsChannel], answered with whether Flutter ran them.
const _escape = SingleActivator(LogicalKeyboardKey.escape);

/// Where Help › Trayzero Help goes.
@visibleForTesting
final trayzeroHelpUri = Uri.parse('https://trayzero.app');

/// Closes the window exactly as its close button does: that hides it while
/// the menu-bar icon is on (ADR 0024), and otherwise quits, asking the app
/// first (see `_onExitRequested`).
final closeWindowProvider = Provider<void Function()>(
  (ref) =>
      () => unawaited(invokeDesktopWindow('closeWindow')),
);

enum _AppCommand {
  search,
  capture,
  settings,
  palette,
  processInbox,
  weeklyReview,
  newProject,
  importData,
  backup,
}

/// App commands are independent of the current navigation layout.
///
/// On macOS this also owns the menu bar ([macMenus], a [PlatformMenuBar]):
/// its items run the same commands as the keys below and the command
/// palette. Native code can still send Capture, Search, Settings, Close,
/// Back, a section and Send Feedback over `app.trayzero/desktop_commands`.
/// Every new binding is desktop-only; phones and tablets, including iPad
/// hardware keyboards, keep Search and Capture.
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

  /// Whether page commands, and Back, can run now: the menu bar disables
  /// its items to match.
  ({bool commands, bool back}) _menuState = (commands: true, back: false);
  bool _menuStateScheduled = false;

  /// The menus last built, and what they were built from: the menu bar is
  /// sent to AppKit again only when one of these changes.
  List<PlatformMenuItem>? _menus;
  Object? _menusKey;
  AppLifecycleListener? _exitListener;
  bool _exitBlockedBySaveError = false;

  bool get _isMac => isDesktop && defaultTargetPlatform == TargetPlatform.macOS;

  @override
  void initState() {
    super.initState();
    if (!isDesktop) return;
    _exitListener = AppLifecycleListener(onExitRequested: _onExitRequested);
    if (_isMac) {
      desktopCommandsChannel.setMethodCallHandler(_handleMenu);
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
      desktopCommandsChannel.setMethodCallHandler(null);
      FocusManager.instance.removeListener(_scheduleMenuState);
      widget.router.routerDelegate.removeListener(_scheduleMenuState);
    }
    super.dispose();
  }

  /// Quitting saves editor text still waiting for its debounce, and lets the
  /// reminders of the last change finish. Capture drafts guard themselves
  /// (see `CaptureSheet`).
  Future<AppExitResponse> _onExitRequested() async {
    if (await readyToLeavePage()) {
      await remindersSettled();
      _exitBlockedBySaveError = false;
      return AppExitResponse.exit;
    }
    // The page shows the save error. A second quit is honored, so a broken
    // database can never trap the user in the app.
    if (_exitBlockedBySaveError) return AppExitResponse.exit;
    _exitBlockedBySaveError = true;
    unawaited(raiseMainWindow());
    return AppExitResponse.cancel;
  }

  void _scheduleMenuState() {
    if (_menuStateScheduled) return;
    _menuStateScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _menuStateScheduled = false;
      if (!mounted) return;
      final state = (
        commands: _canRunPageCommand(fromMenu: true),
        back: widget.router.canPop(),
      );
      if (state == _menuState) return;
      setState(() => _menuState = state);
    });
    // Route and focus changes do not always schedule a frame on their own.
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  Future<bool> _handleMenu(MethodCall call) async => switch (call.method) {
    'search' => _menuCommand(_AppCommand.search),
    'commandPalette' =>
      dismissCurrentCommandPalette() || _menuCommand(_AppCommand.palette),
    'capture' => _menuCommand(_AppCommand.capture),
    'settings' => _menuCommand(_AppCommand.settings),
    'close' || 'back' => _popTopmost(),
    'section' => _selectSection(call.arguments as int, fromMenu: true),
    'feedback' => _sendFeedback(),
    _ => false,
  };

  bool _menuCommand(_AppCommand command) =>
      _dispatch(command, _menuPageContext());

  /// ⌘W closes the topmost dialog or page; at a root section it closes the
  /// window. With the window already hidden there is nothing to close, and
  /// the page it will come back to stays.
  void _closeWindow() {
    if (WidgetsBinding.instance.lifecycleState == AppLifecycleState.hidden) {
      return;
    }
    if (!_popTopmost()) ref.read(closeWindowProvider)();
  }

  Future<void> _openHelp() async {
    try {
      await ref.read(externalLinkLauncherProvider)(trayzeroHelpUri);
    } catch (_) {
      // Nothing to fall back to: the help is the website.
    }
  }

  /// Runs [intent] on the focused widget, as its key would: the Edit menu's
  /// items act on the focused text field or selectable text.
  void _invokeOnFocus(Intent intent) {
    final context = FocusManager.instance.primaryFocus?.context;
    if (context != null) Actions.maybeInvoke(context, intent);
  }

  /// Undo in a text field is the field's; elsewhere it is the app's most
  /// recent action that still offers Undo, as ⌘Z is (see
  /// [AppUndoShortcuts]).
  void _undo() {
    if (_textFieldFocused()) {
      _invokeOnFocus(const UndoTextIntent(SelectionChangedCause.keyboard));
    } else {
      undoMostRecent();
    }
  }

  List<PlatformMenuItem> _macMenus(AppLocalizations l10n) {
    final todayEnabled = ref.watch(todayEnabledProvider);
    final reviewInProgress = ref.watch(resumableWeeklyReviewProvider) != null;
    final keyHintsShown = ref.watch(showKeyHintsProvider);
    final textSize = ref.watch(appearanceProvider.select((a) => a.textSize));
    final key = (
      l10n,
      _menuState,
      todayEnabled,
      reviewInProgress,
      keyHintsShown,
      textSize,
    );
    if (_menus case final menus? when key == _menusKey) return menus;
    final page = _menuState.commands;
    // The menu bar outlives a window hidden by closing it (ADR 0024), so a
    // command that shows something brings the window back first.
    VoidCallback inWindow(VoidCallback run) => () {
      unawaited(showMainWindow());
      run();
    };
    VoidCallback? command(_AppCommand command) =>
        page ? inWindow(() => _menuCommand(command)) : null;
    _menusKey = key;
    return _menus = macMenus(
      l10n,
      MacMenuCommands(
        // Sparkle shows its own window, even with ours hidden.
        checkForUpdates: () => unawaited(const MethodChannelNativeUpdater().checkNow()),
        settings: command(_AppCommand.settings),
        capture: command(_AppCommand.capture),
        processInbox: command(_AppCommand.processInbox),
        weeklyReview: command(_AppCommand.weeklyReview),
        newProject: command(_AppCommand.newProject),
        importData: command(_AppCommand.importData),
        backup: command(_AppCommand.backup),
        closeWindow: _closeWindow,
        undo: _undo,
        redo: () => _invokeOnFocus(
          const RedoTextIntent(SelectionChangedCause.keyboard),
        ),
        cut: () => _invokeOnFocus(
          const CopySelectionTextIntent.cut(SelectionChangedCause.keyboard),
        ),
        copy: () => _invokeOnFocus(CopySelectionTextIntent.copy),
        paste: () => _invokeOnFocus(
          const PasteTextIntent(SelectionChangedCause.keyboard),
        ),
        selectAll: () => _invokeOnFocus(
          const SelectAllTextIntent(SelectionChangedCause.keyboard),
        ),
        back: _menuState.back ? inWindow(_popTopmost) : null,
        sections: [
          for (var i = 0; i < sectionShortcutLists.length; i++)
            page &&
                    (sectionShortcutLists[i] != SidebarList.today ||
                        todayEnabled)
                ? inWindow(() => _selectSection(i + 1, fromMenu: true))
                : null,
        ],
        search: command(_AppCommand.search),
        commandPalette: command(_AppCommand.palette),
        textSize: (change) => textSizeAfter(textSize, change) == null
            ? null
            : () => _changeTextSize(change),
        toggleKeyHints: () =>
            ref.read(showKeyHintsProvider.notifier).set(!keyHintsShown),
        help: _openHelp,
        feedback: _sendFeedback,
      ),
      reviewInProgress: reviewInProgress,
      keyHintsShown: keyHintsShown,
    );
  }

  void _changeTextSize(TextSizeChange change) =>
      unawaited(ref.read(appearanceProvider.notifier).changeTextSize(change));

  KeyEventResult _handleKey(FocusNode _, KeyEvent event) {
    final platform = Theme.of(context).platform;
    final keyboard = HardwareKeyboard.instance;
    final command = switch (event) {
      _ when searchShortcut(platform).accepts(event, keyboard) =>
        _AppCommand.search,
      _ when captureShortcut(platform).accepts(event, keyboard) =>
        _AppCommand.capture,
      _
          when isDesktop &&
              commandPaletteShortcut(platform).accepts(event, keyboard) =>
        _AppCommand.palette,
      _
          when _isMac &&
              platform == TargetPlatform.macOS &&
              macSettingsShortcut.accepts(event, keyboard) =>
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
      for (var i = 0; i < macSectionShortcuts.length; i++) {
        if (macSectionShortcuts[i].accepts(event, keyboard)) {
          return _selectSection(i + 1)
              ? KeyEventResult.handled
              : KeyEventResult.ignored;
        }
      }
      if (macBackShortcut.accepts(event, keyboard)) {
        return _popTopmost() ? KeyEventResult.handled : KeyEventResult.ignored;
      }
    }
    // Anywhere, dialogs and text fields included. Handled at the last step
    // too, so macOS does not beep. After the sections: on a French keyboard
    // the 6 key also types "-".
    if (textSizeChangeFor(event, platform) case final change?) {
      _changeTextSize(change);
      return KeyEventResult.handled;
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

  /// Opens the [section]th of [sectionShortcutLists] (1-based), whatever the
  /// window's width.
  bool _selectSection(int section, {bool fromMenu = false}) {
    if (!_canRunPageCommand(fromMenu: fromMenu)) return false;
    if (section < 1 || section > sectionShortcutLists.length) return false;
    final list = sectionShortcutLists[section - 1];
    // Today has no page while it is turned off.
    if (list == SidebarList.today && !ref.read(todayEnabledProvider)) {
      return false;
    }
    unawaited(_goToTab(sidebarListLocation(list)));
    return true;
  }

  Future<void> _goToTab(String path) =>
      // Saves an open editor first: switching sections replaces the page
      // stack without popping it.
      goToDesktopTab(widget.router, path);

  Future<bool> _sendFeedback() async {
    final context = widget.router.routerDelegate.navigatorKey.currentContext;
    if (context == null) return false;
    final l10n = AppLocalizations.of(context);
    var opened = false;
    try {
      opened = await ref.read(externalLinkLauncherProvider)(
        trayzeroFeedbackUri(l10n.feedbackEmailSubject),
      );
    } catch (_) {
      // Fall through to the address when no mail app is configured.
    }
    if (opened || !context.mounted) return true;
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
        // A page with its own find field, such as Projects, finds there.
        if (isDesktop && focusPageFindField()) return true;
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
        // The desktop toolbar's capture field, where it is on screen.
        if (!focusDesktopCaptureField()) unawaited(showCaptureSheet(context));
      case _AppCommand.settings:
        // Settings sits at the foot of the desktop sidebar.
        unawaited(_goToTab('/settings'));
      case _AppCommand.palette:
        unawaited(
          openCommandPalette(
            router.routerDelegate.navigatorKey.currentContext ?? context,
            ref,
            router: router,
          ),
        );
      // The palette's own actions.
      case _AppCommand.processInbox:
        _runPaletteChoice(const PaletteClarifyInbox(), context);
      case _AppCommand.weeklyReview:
        _runPaletteChoice(const PaletteWeeklyReview(), context);
      case _AppCommand.newProject:
        _runPaletteChoice(const PaletteNewProject(), context);
      // Settings pages, opened over Settings as its rows open them.
      case _AppCommand.importData:
        unawaited(openShellDestination(router, '/settings/import'));
      case _AppCommand.backup:
        unawaited(openShellDestination(router, '/settings/backup'));
    }
    return true;
  }

  void _runPaletteChoice(PaletteChoice choice, BuildContext context) {
    final router = widget.router;
    unawaited(
      runPaletteChoice(
        choice,
        router.routerDelegate.navigatorKey.currentContext ?? context,
        ref,
        router,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final keys = Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: _handleKey,
      child: widget.child,
    );
    if (!_hasNativeMenu) return keys;
    return PlatformMenuBar(
      menus: _macMenus(AppLocalizations.of(context)),
      child: keys,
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
