import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../core/appearance_preferences.dart';
import '../features/common/keyboard_shortcut_actions.dart';
import '../features/shell/shell_destinations.dart';
import '../l10n/gen/app_localizations.dart';

/// ⌘, opens Settings.
const macSettingsShortcut = SingleActivator(
  LogicalKeyboardKey.comma,
  meta: true,
  includeRepeats: false,
);

/// ⌘[ goes back.
const macBackShortcut = SingleActivator(
  LogicalKeyboardKey.bracketLeft,
  meta: true,
  includeRepeats: false,
);

const _sectionKeys = [
  LogicalKeyboardKey.digit1,
  LogicalKeyboardKey.digit2,
  LogicalKeyboardKey.digit3,
  LogicalKeyboardKey.digit4,
  LogicalKeyboardKey.digit5,
  LogicalKeyboardKey.digit6,
  LogicalKeyboardKey.digit7,
  LogicalKeyboardKey.digit8,
];

/// ⌘1–⌘8 open [sectionShortcutLists], in order.
final macSectionShortcuts = [
  for (final key in _sectionKeys)
    SingleActivator(key, meta: true, includeRepeats: false),
];

// Native only: Flutter binds none of these outside text fields, so the menu
// item is their one handler.
const _closeWindow = SingleActivator(LogicalKeyboardKey.keyW, meta: true);
const _undo = SingleActivator(LogicalKeyboardKey.keyZ, meta: true);
const _redo = SingleActivator(LogicalKeyboardKey.keyZ, meta: true, shift: true);
const _cut = SingleActivator(LogicalKeyboardKey.keyX, meta: true);
const _copy = SingleActivator(LogicalKeyboardKey.keyC, meta: true);
const _paste = SingleActivator(LogicalKeyboardKey.keyV, meta: true);
const _selectAll = SingleActivator(LogicalKeyboardKey.keyA, meta: true);
const _biggerText = CharacterActivator('+', meta: true);
const _smallerText = CharacterActivator('-', meta: true);
const _defaultTextSize = SingleActivator(LogicalKeyboardKey.digit0, meta: true);
const _help = CharacterActivator('?', meta: true);

/// What each item of the macOS menu bar runs. A null command disables its
/// item.
///
/// Every command is the app's own: the same code the keyboard shortcut and
/// the command palette run (see `AppKeyboardShortcuts`). AppKit gives
/// Flutter the first look at every key, and only a key Flutter leaves
/// unhandled reaches the menu's key equivalents, so a shortcut bound in both
/// places still runs once.
@immutable
class MacMenuCommands {
  const MacMenuCommands({
    required this.checkForUpdates,
    required this.settings,
    required this.capture,
    required this.processInbox,
    required this.weeklyReview,
    required this.newProject,
    required this.importData,
    required this.backup,
    required this.closeWindow,
    required this.undo,
    required this.redo,
    required this.cut,
    required this.copy,
    required this.paste,
    required this.selectAll,
    required this.back,
    required this.sections,
    required this.search,
    required this.commandPalette,
    required this.textSize,
    required this.toggleKeyHints,
    required this.help,
    required this.feedback,
  });

  /// Sparkle's Check for Updates… (ADR 0026).
  final VoidCallback? checkForUpdates;
  final VoidCallback? settings;
  final VoidCallback? capture;
  final VoidCallback? processInbox;
  final VoidCallback? weeklyReview;
  final VoidCallback? newProject;
  final VoidCallback? importData;
  final VoidCallback? backup;
  final VoidCallback? closeWindow;
  final VoidCallback? undo;
  final VoidCallback? redo;
  final VoidCallback? cut;
  final VoidCallback? copy;
  final VoidCallback? paste;
  final VoidCallback? selectAll;
  final VoidCallback? back;

  /// One per [sectionShortcutLists] entry, in that order.
  final List<VoidCallback?> sections;
  final VoidCallback? search;
  final VoidCallback? commandPalette;

  /// Null for a change that would do nothing, such as Bigger at the last
  /// step.
  final VoidCallback? Function(TextSizeChange) textSize;

  /// Shows or hides the key hints (see `showKeyHintsProvider`).
  final VoidCallback? toggleKeyHints;
  final VoidCallback? help;
  final VoidCallback? feedback;
}

/// The macOS menu bar: the app menu, File, Edit, View, Go, Window and Help.
///
/// The standard items (About, Services, Hide, Quit, Speech, Full Screen,
/// Minimize, Zoom, Bring All to Front) are AppKit's own, copied from
/// `MainMenu.xib` by Flutter's menu plugin, so the xib must keep them. The
/// rest of the xib's menu only shows until Flutter's first frame replaces
/// it. AppKit's Spelling, Substitutions and Transformations submenus have no
/// Flutter equivalent and are not offered.
List<PlatformMenuItem> macMenus(
  AppLocalizations l10n,
  MacMenuCommands commands, {
  required bool reviewInProgress,
  required bool keyHintsShown,
}) {
  PlatformMenuItem item(
    String label,
    VoidCallback? onSelected, [
    MenuSerializableShortcut? shortcut,
  ]) => PlatformMenuItem(
    label: label,
    shortcut: shortcut,
    onSelected: onSelected,
  );
  PlatformMenuItem provided(PlatformProvidedMenuItemType type) =>
      PlatformProvidedMenuItem(type: type);

  return [
    PlatformMenu(
      // AppKit shows the app's name, whatever this says.
      label: 'Trayzero',
      menus: [
        provided(PlatformProvidedMenuItemType.about),
        item(l10n.menuCheckForUpdates, commands.checkForUpdates),
        PlatformMenuItemGroup(
          members: [
            item('${l10n.settings}…', commands.settings, macSettingsShortcut),
          ],
        ),
        PlatformMenuItemGroup(
          members: [provided(PlatformProvidedMenuItemType.servicesSubmenu)],
        ),
        PlatformMenuItemGroup(
          members: [
            provided(PlatformProvidedMenuItemType.hide),
            provided(PlatformProvidedMenuItemType.hideOtherApplications),
            provided(PlatformProvidedMenuItemType.showAllApplications),
          ],
        ),
        provided(PlatformProvidedMenuItemType.quit),
      ],
    ),
    PlatformMenu(
      label: l10n.menuFile,
      menus: [
        PlatformMenuItemGroup(
          members: [
            item(
              l10n.capture,
              commands.capture,
              captureShortcut(TargetPlatform.macOS),
            ),
            item(l10n.processInbox, commands.processInbox),
            item(
              reviewInProgress
                  ? l10n.weeklyReviewResume
                  : l10n.commandPaletteStartReview,
              commands.weeklyReview,
            ),
            item(l10n.newProject, commands.newProject),
          ],
        ),
        PlatformMenuItemGroup(
          members: [
            item('${l10n.importFromApp}…', commands.importData),
            item(l10n.moreBackupRestore, commands.backup),
          ],
        ),
        item(l10n.menuCloseWindow, commands.closeWindow, _closeWindow),
      ],
    ),
    PlatformMenu(
      label: l10n.menuEdit,
      menus: [
        PlatformMenuItemGroup(
          members: [
            item(l10n.undo, commands.undo, _undo),
            item(l10n.menuRedo, commands.redo, _redo),
          ],
        ),
        PlatformMenuItemGroup(
          members: [
            item(l10n.menuCut, commands.cut, _cut),
            item(l10n.menuCopy, commands.copy, _copy),
            item(l10n.menuPaste, commands.paste, _paste),
            item(l10n.menuSelectAll, commands.selectAll, _selectAll),
          ],
        ),
        PlatformMenu(
          label: l10n.menuSpeech,
          menus: [
            provided(PlatformProvidedMenuItemType.startSpeaking),
            provided(PlatformProvidedMenuItemType.stopSpeaking),
          ],
        ),
      ],
    ),
    PlatformMenu(
      label: l10n.menuView,
      menus: [
        item(
          l10n.commandPaletteTitle,
          commands.commandPalette,
          commandPaletteShortcut(TargetPlatform.macOS),
        ),
        // Not "Zoom": the Window menu's Zoom resizes the window.
        PlatformMenuItemGroup(
          members: [
            item(
              l10n.textSizeBigger,
              commands.textSize(TextSizeChange.bigger),
              _biggerText,
            ),
            item(
              l10n.textSizeSmaller,
              commands.textSize(TextSizeChange.smaller),
              _smallerText,
            ),
            item(
              l10n.textSizeDefault,
              commands.textSize(TextSizeChange.reset),
              _defaultTextSize,
            ),
          ],
        ),
        // Flutter's menu items have no check mark, so the item says what it
        // will do, as AppKit's own Show/Hide Toolbar does.
        PlatformMenuItemGroup(
          members: [
            item(
              keyHintsShown ? l10n.hideKeyHints : l10n.showKeyHints,
              commands.toggleKeyHints,
            ),
          ],
        ),
        PlatformMenuItemGroup(
          members: [provided(PlatformProvidedMenuItemType.toggleFullScreen)],
        ),
      ],
    ),
    PlatformMenu(
      label: l10n.menuGo,
      menus: [
        item(l10n.back, commands.back, macBackShortcut),
        PlatformMenuItemGroup(
          members: [
            for (var i = 0; i < sectionShortcutLists.length; i++)
              item(
                sidebarListLabel(l10n, sectionShortcutLists[i]),
                commands.sections[i],
                macSectionShortcuts[i],
              ),
          ],
        ),
        item(
          l10n.search,
          commands.search,
          searchShortcut(TargetPlatform.macOS),
        ),
      ],
    ),
    PlatformMenu(
      label: l10n.menuWindow,
      menus: [
        provided(PlatformProvidedMenuItemType.minimizeWindow),
        provided(PlatformProvidedMenuItemType.zoomWindow),
        PlatformMenuItemGroup(
          members: [
            provided(PlatformProvidedMenuItemType.arrangeWindowsInFront),
          ],
        ),
      ],
    ),
    PlatformMenu(
      label: l10n.menuHelp,
      menus: [
        item(l10n.trayzeroHelp, commands.help, _help),
        item('${l10n.sendFeedback}…', commands.feedback),
      ],
    ),
  ];
}
