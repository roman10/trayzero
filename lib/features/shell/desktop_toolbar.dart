import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../application/current_time.dart';
import '../../application/providers.dart';
import '../../domain/capture_lines.dart';
import '../../domain/entities/entities.dart';
import '../../domain/quick_capture_parser.dart';
import '../../l10n/gen/app_localizations.dart';
import '../capture/capture_sheet.dart';
import '../common/adaptive_workspace.dart';
import '../common/fit_or_hide.dart';
import '../common/keyboard_shortcut_actions.dart';
import '../common/undo_snack_bar.dart';
import '../common/window_title_bar.dart';
import '../engage/day_line_controller.dart';
import '../projects/projects_table.dart' show projectsTableMinWidth;
import '../projects/project_preferences.dart';
import '../projects/project_table_controller.dart'
    show projectsNextCountsProvider;
import '../projects/new_project_bar_button.dart';
import '../projects/projects_sort_menu.dart';
import '../projects/projects_table_filter.dart';
import '../search/command_palette.dart';
import 'desktop_sidebar_controller.dart';
import 'shell_destinations.dart';

/// Finds the desktop toolbar's capture field in tests.
const desktopCaptureFieldKey = ValueKey('desktop-capture-field');

/// Finds the toolbar's search and commands button in tests.
const desktopPaletteButtonKey = ValueKey('desktop-palette-button');

/// Height of a page's bar beside the desktop sidebar, at 1x text.
const desktopToolbarHeight = 52.0;

/// Room the bar keeps for a capture draft of up to four lines (Shift+Enter
/// or a pasted list) before the field scrolls.
const _draftGrowth = 60.0;

const _captureFieldWidth = 290.0;

/// The narrowest capture field worth showing; below it the bar offers a
/// button that opens the capture sheet instead.
const _captureFieldMinWidth = 150.0;

/// The title keeps at least this much room before the field shrinks.
const _titleMinWidth = 120.0;

/// Room an icon action takes in the bar.
const _iconActionWidth = 44.0;

/// The narrowest a sized action, such as the Projects find field, gets
/// when the bar is short of room.
const _sizedActionMinWidth = 120.0;

/// [actions] made to fit a bar [shortBy] pixels short of room, once the
/// capture field is already a button: the Projects sort button drops its
/// label, a sized action (the find field) narrows, then New project drops
/// its label. The title and the Projects filter keep their room; what still
/// does not fit is clipped.
List<Widget> _narrowActions(
  List<Widget> actions, {
  required double shortBy,
  required double scale,
  required double Function() sortWidth,
}) {
  var short = shortBy;
  var shown = actions;
  // Each step runs only while the bar is still short.
  List<Widget> step(Widget? Function(Widget action) narrow) {
    if (short <= 0) return shown;
    return [for (final action in shown) narrow(action) ?? action];
  }

  shown = step((action) {
    if (action is! ProjectsSortMenu || !action.compact) return null;
    short -= sortWidth() - _iconActionWidth * scale;
    return const ProjectsSortMenu();
  });
  shown = step((action) {
    if (action case SizedBox(
      :final width?,
      :final child?,
    ) when short > 0 && width > _sizedActionMinWidth * scale) {
      final cut = math.min(short, width - _sizedActionMinWidth * scale);
      short -= cut;
      return SizedBox(key: action.key, width: width - cut, child: child);
    }
    return null;
  });
  shown = step((action) {
    if (action is! NewProjectBarButton || action.iconOnly) return null;
    short -= (104.0 - _iconActionWidth) * scale;
    return const NewProjectBarButton(iconOnly: true);
  });
  return shown;
}

double _textScale(BuildContext context) =>
    math.max(1.0, MediaQuery.textScalerOf(context).scale(14) / 14);

/// The page's bar on desktop when the window shows the sidebar: a single
/// 52px bar with the page's title, its own actions, and the toolbar's
/// capture field and search. Elsewhere (phones, tablets, desktop windows too
/// small for the sidebar, pages outside the shell) it is [appBar] itself, in
/// the title bar on macOS.
///
/// The bar takes the app bar's leading button (an explicit one, or Back on a
/// page pushed over another), title, actions and bottom. A section's own
/// page (no leading button) also shows the list's icon in its GTD colour and
/// a short count; [subtitle] replaces that count. Screens usually reach this
/// through [ShellAppBar.inShell].
PreferredSizeWidget shellAppBar(
  BuildContext context,
  AppBar appBar, {
  Widget? subtitle,
}) {
  if (!DesktopShellScope.isActive(context)) return appBar.inTitleBar(context);
  final bottom = appBar.bottom?.preferredSize.height ?? 0;
  final size = Size.fromHeight(
    (desktopToolbarHeight + _draftGrowth) * _textScale(context) + bottom,
  );
  return PreferredSize(
    preferredSize: size,
    // On macOS this is the window's title bar.
    child: WindowDragArea(
      child: DesktopToolbar(
        appBar: appBar,
        subtitle: subtitle,
        preferredSize: size,
      ),
    ),
  );
}

/// Lets a screen keep building the [AppBar] it always has and change one
/// line: `appBar: AppBar(...).inShell(context)` (see [shellAppBar]).
extension ShellAppBar on AppBar {
  PreferredSizeWidget inShell(BuildContext context, {Widget? subtitle}) =>
      shellAppBar(context, this, subtitle: subtitle);
}

/// The capture draft the desktop toolbar edits. One for the app, so a
/// thought half typed on one page is still there on the next.
class DesktopCaptureDraft {
  final controller = CaptureTextController();

  /// Lines are being saved; a second Enter waits.
  bool saving = false;

  void dispose() => controller.dispose();
}

final desktopCaptureDraftProvider = Provider<DesktopCaptureDraft>((ref) {
  final draft = DesktopCaptureDraft();
  ref.onDispose(draft.dispose);
  return draft;
});

/// The capture fields a desktop shell shows, newest last. A page pushed in
/// the shell's navigator brings its bar, and its field, over the one
/// beneath, which stays mounted; ⌘N focuses the field of the page in front.
class DesktopCaptureFields {
  final _fields = <FocusNode>[];

  /// The newest field on the current page, if its bar has room for one.
  FocusNode? get current {
    for (final field in _fields.reversed) {
      final context = field.context;
      if (context != null && ModalRoute.isCurrentOf(context) != false) {
        return field;
      }
    }
    return null;
  }

  void _add(FocusNode field) => _fields.add(field);
  void _remove(FocusNode field) => _fields.remove(field);
}

/// What a page reads from [DesktopShellScope]: whether the bar shows, or
/// the selection and capture fields it shows them with.
enum DesktopShellAspect { active, selection }

/// Provided by the desktop shell around its page. While [active] (the
/// window shows the sidebar), [shellAppBar] turns the page's app bar into
/// the desktop bar.
class DesktopShellScope extends InheritedModel<DesktopShellAspect> {
  const DesktopShellScope({
    required this.active,
    required this.selection,
    required this.fields,
    required super.child,
    super.key,
  });

  final bool active;

  /// The sidebar row that shows where the window is.
  final SidebarSelection selection;
  final DesktopCaptureFields fields;

  /// Whether pages around [context] show the desktop bar. Rebuilds the
  /// caller only when that changes.
  static bool isActive(BuildContext context) =>
      InheritedModel.inheritFrom<DesktopShellScope>(
        context,
        aspect: DesktopShellAspect.active,
      )?.active ??
      false;

  static DesktopShellScope? _of(BuildContext context) =>
      InheritedModel.inheritFrom<DesktopShellScope>(
        context,
        aspect: DesktopShellAspect.selection,
      );

  @override
  bool updateShouldNotify(DesktopShellScope oldWidget) =>
      active != oldWidget.active ||
      selection != oldWidget.selection ||
      fields != oldWidget.fields;

  @override
  bool updateShouldNotifyDependent(
    DesktopShellScope oldWidget,
    Set<DesktopShellAspect> dependencies,
  ) =>
      (dependencies.contains(DesktopShellAspect.active) &&
          active != oldWidget.active) ||
      (dependencies.contains(DesktopShellAspect.selection) &&
          (selection != oldWidget.selection || fields != oldWidget.fields));
}

/// A page's bar on desktop (see [shellAppBar]).
///
/// The capture field and search sit at its end once per window: in the bar
/// of a page on its own, of the list beside an inspector, or of the wider
/// detail beside a list (see [WorkspaceToolbarScope]). A side pane's bar
/// keeps the same height, so the panes read as one bar.
class DesktopToolbar extends StatelessWidget implements PreferredSizeWidget {
  const DesktopToolbar({
    required this.appBar,
    required this.preferredSize,
    this.subtitle,
    super.key,
  });

  final AppBar appBar;
  final Widget? subtitle;

  @override
  final Size preferredSize;

  /// The leading button the app bar shows, as [AppBar] decides it.
  Widget? _leading(ModalRoute<dynamic>? route) {
    final leading = appBar.leading;
    if (leading != null || !appBar.automaticallyImplyLeading) return leading;
    final canPop = route?.canPop ?? false;
    if (!canPop && !(route?.impliesAppBarDismissal ?? false)) return null;
    return route is PageRoute && route.fullscreenDialog
        ? const CloseButton()
        : const BackButton();
  }

  @override
  Widget build(BuildContext context) {
    final scope = DesktopShellScope._of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l = AppLocalizations.of(context);
    final scale = _textScale(context);
    final route = ModalRoute.of(context);
    final leading = _leading(route);
    final sidePane = WorkspaceDetailScope.sidePaneOf(context);
    // A section's own page, as opposed to a page pushed over it or a pane
    // beside the list.
    final root = leading == null && !sidePane && scope != null;
    final selection = scope?.selection ?? const SidebarSelection.none();
    final hostsToolbar =
        scope != null &&
        (route == null || route is PageRoute) &&
        WorkspaceToolbarScope.hostsToolbarOf(context);

    Widget? title = appBar.title;
    // Do is three lists in the sidebar: the bar names the one shown.
    if (root) {
      if (selection.contextId case final id?) {
        title = _ContextTitle(contextId: id);
      } else if (selection.list case final list?
          when list == SidebarList.today || list == SidebarList.nextActions) {
        title = Text(sidebarListLabel(l, list));
      }
    }
    final icon = root ? _sectionIcon(context, selection) : null;
    final detail = subtitle ?? (root ? _SectionCount(selection) : null);
    final actions = [
      for (final action in appBar.actions ?? const <Widget>[])
        // The bar's search button (⌘K) searches too.
        if (!hostsToolbar || action is! SearchShortcutButton) action,
    ];

    final contextId = root ? selection.contextId : null;
    // The Projects list's subtitle is a filter: never hidden for lack of room.
    final projectsList =
        root && selection.list == SidebarList.projects && subtitle == null;
    final bar = Consumer(
      builder: (context, ref, _) => LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          // The title wins: the field gives up room until it is the minimum,
          // then the bar offers the capture button, before the title is cut.
          final titleWidth = math.max(
            _titleMinWidth * scale,
            _measureTitle(
                  context,
                  title is Text
                      ? title
                      : contextId == null
                      ? null
                      : _contextTitleText(
                          l,
                          ref.watch(_contextNameProvider(contextId)),
                        ),
                ) ??
                0,
          );
          // The Projects list's filter sits beside the title, and is kept
          // whole: the capture field gives up room for it first.
          final counts = projectsList && width >= projectsTableMinWidth
              ? ref.watch(projectsNextCountsProvider)
              : null;
          final subtitleWidth = counts == null || counts.total == 0
              ? 0.0
              : 10 + ProjectsFilter.width(context, counts);
          final leadingWidth = leading == null ? 0.0 : 44.0;
          final iconWidth = icon == null ? 0.0 : 26.0;
          final mac = theme.platform == TargetPlatform.macOS;
          final paletteWidth = (mac ? 68.0 : 92.0) * scale;
          // Text buttons are wider than icons; an estimate is enough, as the
          // trailing group clips rather than overflow. A sized action, such
          // as the Projects page's find field, gives its own width, as does
          // its sort button.
          final actionsWidth = actions.fold<double>(
            0,
            (sum, a) =>
                sum +
                switch (a) {
                  SizedBox(:final width?) => width,
                  ProjectsSortMenu(compact: true) =>
                    ProjectsSortMenu.compactWidth(
                      context,
                      ref.watch(projectSortOrderProvider),
                    ),
                  TextButton() || NewProjectBarButton() => 104.0 * scale,
                  _ => _iconActionWidth * scale,
                },
          );
          final fieldRoom =
              width -
              leadingWidth -
              iconWidth -
              titleWidth -
              subtitleWidth -
              actionsWidth -
              paletteWidth -
              20;
          final fieldWidth = math.min(_captureFieldWidth * scale, fieldRoom);
          final showField = fieldWidth >= _captureFieldMinWidth * scale;
          final shownActions = showField
              ? actions
              : _narrowActions(
                  actions,
                  // What the title and the Projects filter still lack once
                  // the capture field has become a button.
                  shortBy:
                      (hostsToolbar ? _iconActionWidth * scale : 0) - fieldRoom,
                  scale: scale,
                  sortWidth: () => ProjectsSortMenu.compactWidth(
                    context,
                    ref.read(projectSortOrderProvider),
                  ),
                );
          final trailing = Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ...shownActions,
              if (hostsToolbar) ...[
                const SizedBox(width: 12),
                if (showField)
                  SizedBox(
                    width: fieldWidth,
                    child: _CaptureField(fields: scope.fields),
                  )
                else
                  const _CaptureButton(),
                const SizedBox(width: 8),
                const _PaletteButton(),
              ],
            ],
          );
          return _BarWidth(
            width: width,
            child: Row(
              children: [
                if (leading != null) ...[leading, const SizedBox(width: 4)],
                if (icon != null) ...[icon, const SizedBox(width: 9)],
                Expanded(
                  child: _TitleBlock(
                    title: title,
                    subtitle: detail,
                    keepSubtitle: projectsList,
                  ),
                ),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: math.max(
                      0,
                      width - leadingWidth - iconWidth - 48 * scale,
                    ),
                  ),
                  // Clips the start of the group in the narrowest windows instead
                  // of overflowing; the field and search stay in view.
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    reverse: true,
                    physics: const NeverScrollableScrollPhysics(),
                    child: trailing,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );

    final bottom = appBar.bottom;
    // One unit for Tab, put first by [desktopPageTraversalPolicy]: it comes
    // before the list even when the list is scrolled and its first rows sit,
    // out of view, beside or above the bar.
    return FocusTraversalOrder(
      order: const NumericFocusOrder(0),
      child: FocusTraversalGroup(
        child: Material(
          color: appBar.backgroundColor ?? scheme.surface,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                constraints: BoxConstraints(
                  minHeight: desktopToolbarHeight * scale,
                ),
                // 40px buttons, with the bottom border, make the 52px bar.
                padding: EdgeInsetsDirectional.fromSTEB(
                  leading == null ? 20 : 8,
                  6,
                  14,
                  bottom == null ? 5 : 6,
                ),
                decoration: BoxDecoration(
                  border: bottom == null
                      ? Border(bottom: BorderSide(color: scheme.outlineVariant))
                      : null,
                ),
                alignment: AlignmentDirectional.centerStart,
                child: IconTheme.merge(
                  data: IconThemeData(color: scheme.onSurfaceVariant, size: 20),
                  child: bar,
                ),
              ),
              ?bottom,
            ],
          ),
        ),
      ),
    );
  }
}

/// The icon of the section a page belongs to, in its GTD colour.
Widget? _sectionIcon(BuildContext context, SidebarSelection selection) {
  final scheme = Theme.of(context).colorScheme;
  final (IconData, Color)? icon = switch (selection) {
    SidebarSelection(:final list?) => (
      sidebarListIcon(list),
      sidebarListColor(context, list),
    ),
    SidebarSelection(contextId: _?) => (
      sidebarListIcon(SidebarList.nextActions),
      sidebarListColor(context, SidebarList.nextActions),
    ),
    SidebarSelection(projectId: _?) => (
      sidebarListIcon(SidebarList.projects),
      sidebarListColor(context, SidebarList.projects),
    ),
    SidebarSelection(review: true) => (Icons.refresh, scheme.primary),
    SidebarSelection(settings: true) => (Icons.tune, scheme.onSurfaceVariant),
    _ => null,
  };
  if (icon == null) return null;
  return ExcludeSemantics(child: Icon(icon.$1, size: 18, color: icon.$2));
}

/// The title, then a lighter count that gives way first when room is short.
class _TitleBlock extends StatelessWidget {
  const _TitleBlock({
    required this.title,
    required this.subtitle,
    this.keepSubtitle = false,
  });

  final Widget? title;
  final Widget? subtitle;

  /// The subtitle takes a control, which shrinks to fit instead of hiding.
  final bool keepSubtitle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final title = this.title;
    final subtitle = this.subtitle;
    return LayoutBuilder(
      builder: (context, constraints) => Row(
        children: [
          if (title != null)
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: constraints.maxWidth),
              child: Semantics(
                header: true,
                child: DefaultTextStyle.merge(
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.15,
                    color: scheme.onSurface,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  softWrap: false,
                  child: title,
                ),
              ),
            ),
          if (subtitle != null)
            Expanded(
              child: Padding(
                padding: const EdgeInsetsDirectional.only(start: 10),
                child: DefaultTextStyle.merge(
                  style: TextStyle(
                    fontSize: 12.5,
                    color: scheme.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  softWrap: false,
                  // A count cut short misreads ("3 open i…"); the sidebar
                  // still shows it.
                  child: keepSubtitle
                      ? FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: subtitle,
                        )
                      : FitOrHide(child: subtitle),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// "@Calls": Next actions filtered to one context.
class _ContextTitle extends ConsumerWidget {
  const _ContextTitle({required this.contextId});

  final String contextId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = ref.watch(
      contextsProvider.select(
        (contexts) => contexts.valueOrNull
            ?.where((c) => c.id == contextId)
            .firstOrNull
            ?.name,
      ),
    );
    return _contextTitleText(AppLocalizations.of(context), name);
  }
}

final _contextNameProvider = Provider.autoDispose.family<String?, String>(
  (ref, id) => ref.watch(
    contextsProvider.select(
      (contexts) =>
          contexts.valueOrNull?.where((c) => c.id == id).firstOrNull?.name,
    ),
  ),
);

Text _contextTitleText(AppLocalizations l, String? name) {
  if (name == null) return Text(sidebarListLabel(l, SidebarList.nextActions));
  return Text(name.startsWith('@') ? name : '@$name');
}

/// How wide the bar's title is on one line, in the bar's title style; null
/// when it is not plain text.
double? _measureTitle(BuildContext context, Widget? title) {
  if (title is! Text || title.data == null) return null;
  final painter = TextPainter(
    text: TextSpan(
      text: title.data,
      style: DefaultTextStyle.of(context).style.merge(
        const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.15,
        ),
      ),
    ),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width + 2;
}

/// How much a section's list holds, beside its title.
class _SectionCount extends ConsumerWidget {
  const _SectionCount(this.selection);

  final SidebarSelection selection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final contextId = selection.contextId;
    if (contextId != null) {
      final count = ref.watch(
        sidebarContextsProvider.select(
          (contexts) => contexts
              .where((c) => c.context.id == contextId)
              .firstOrNull
              ?.count,
        ),
      );
      return count == null
          ? const SizedBox.shrink()
          : _NextActionsCount(actions: count);
    }
    final list = selection.projectId != null
        ? SidebarList.projects
        : selection.list;
    if (list == null) return const SizedBox.shrink();
    // The one list the sidebar does not count.
    if (list == SidebarList.reference) {
      final items = ref.watch(
        referenceProvider.select((items) => items.valueOrNull?.length),
      );
      return items == null
          ? const SizedBox.shrink()
          : Text(l.bucketCount(items));
    }
    final counts = ref.watch(sidebarCountsProvider);
    if (list == SidebarList.projects) {
      return _ProjectsCount(
        active: counts.projects,
        list: selection.projectId == null,
      );
    }
    return switch (list) {
      SidebarList.inbox => Text(l.inboxItemsToClarify(counts.inbox)),
      SidebarList.today => Text(l.tagOpenItems(counts.today ?? 0)),
      SidebarList.calendar => Text(l.tagOpenItems(counts.calendar)),
      SidebarList.waiting => Text(l.tagOpenItems(counts.waiting)),
      SidebarList.someday => Text(l.tagOpenItems(counts.someday)),
      _ => _NextActionsCount(actions: counts.nextActions),
    };
  }
}

/// "6 actions · 4 due": the page's next actions, then the Due group's size,
/// so the header counts what the list shows.
class _NextActionsCount extends ConsumerWidget {
  const _NextActionsCount({required this.actions});

  final int actions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final due = ref.watch(doDueCountProvider);
    return Text(
      [l.doHeaderActions(actions), if (due > 0) l.doHeaderDue(due)].join(' · '),
    );
  }
}

/// On the Projects list, the "All" / "No next action" filter, which needs
/// the room the table has (see [projectsTableMinWidth]); otherwise, and for an
/// open project, how many projects are active.
class _ProjectsCount extends StatelessWidget {
  const _ProjectsCount({required this.active, required this.list});

  final int active;

  /// The bar belongs to the list itself, not to an open project.
  final bool list;

  @override
  Widget build(BuildContext context) {
    if (list && _BarWidth.of(context) >= projectsTableMinWidth) {
      return const ProjectsFilter();
    }
    return Text(AppLocalizations.of(context).projectsActiveCount(active));
  }
}

/// The bar's own width, for what the page beneath it shows at that width.
class _BarWidth extends InheritedWidget {
  const _BarWidth({required this.width, required super.child});

  final double width;

  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_BarWidth>()?.width ??
      double.infinity;

  @override
  bool updateShouldNotify(_BarWidth old) => width != old.width;
}

/// A shortcut such as ⌘N or ⌘K, in quiet text with no box.
class _Kbd extends StatelessWidget {
  const _Kbd(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
        child: Text(
          label,
          textDirection: TextDirection.ltr,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            height: 1.2,
            color: scheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

/// Search and commands: opens the command palette (⌘K).
class _PaletteButton extends ConsumerWidget {
  const _PaletteButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l = AppLocalizations.of(context);
    final shortcut = shortcutLabel(commandPaletteShortcut(theme.platform));
    return IconButton(
      key: desktopPaletteButtonKey,
      tooltip: '${l.commandPaletteTitle} ($shortcut)',
      style: IconButton.styleFrom(
        visualDensity: VisualDensity.standard,
        minimumSize: const Size(0, 30),
        maximumSize: const Size(double.infinity, 30),
        padding: const EdgeInsets.symmetric(horizontal: 9),
        foregroundColor: scheme.onSurfaceVariant,
        backgroundColor: scheme.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(7),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      icon: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.search, size: 18),
          const SizedBox(width: 6),
          _Kbd(shortcut),
        ],
      ),
      onPressed: () => unawaited(
        openCommandPalette(context, ref, router: GoRouter.of(context)),
      ),
    );
  }
}

/// In a bar too narrow for the field: opens the capture sheet with the
/// draft.
class _CaptureButton extends ConsumerWidget {
  const _CaptureButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final shortcut = shortcutLabel(captureShortcut(Theme.of(context).platform));
    return IconButton(
      tooltip: '${l.captureToInbox} ($shortcut)',
      icon: Icon(Icons.inbox_outlined, color: context.gtd.inbox),
      onPressed: () async {
        final draft = ref.read(desktopCaptureDraftProvider).controller;
        final text = draft.text;
        final saved = await showCaptureSheet(context, initialText: text);
        if (saved != null && draft.text == text) draft.clear();
      },
    );
  }
}

/// The always-visible "Capture to Inbox" field.
///
/// Enter adds what is typed to the Inbox with the capture sheet's rules: one
/// Item per line, with `@context`, `#project`, `+tag` and (in English) dates
/// recognized. The field then clears and keeps focus for the next thought.
/// Shift+Enter starts another line; a pasted list becomes one Item per line.
class _CaptureField extends ConsumerStatefulWidget {
  const _CaptureField({required this.fields});

  /// The shell's fields, so ⌘N can reach this one.
  final DesktopCaptureFields fields;

  @override
  ConsumerState<_CaptureField> createState() => _CaptureFieldState();
}

class _CaptureFieldState extends ConsumerState<_CaptureField> {
  final _focus = FocusNode(debugLabel: 'Capture to Inbox');
  late final DesktopCaptureDraft _draft = ref.read(desktopCaptureDraftProvider);

  @override
  void initState() {
    super.initState();
    // Rebuild while typing so recognized words stay highlighted.
    _draft.controller.addListener(_onChanged);
    widget.fields._add(_focus);
  }

  @override
  void didUpdateWidget(_CaptureField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.fields != widget.fields) {
      oldWidget.fields._remove(_focus);
      widget.fields._add(_focus);
    }
  }

  @override
  void dispose() {
    widget.fields._remove(_focus);
    _draft.controller.removeListener(_onChanged);
    _focus.dispose();
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  CaptureDraftParse _parse(String text) => parseCaptureDraft(
    text,
    now: ref.read(currentTimeProvider),
    contexts: ref.read(contextsProvider).valueOrNull ?? const [],
    projects: ref.read(activeProjectsProvider).valueOrNull ?? const [],
    tags: ref.read(tagsProvider).valueOrNull ?? const [],
    dateLanguage: CaptureDateLanguage.ofLocale(
      AppLocalizations.of(context).localeName,
    ),
  );

  KeyEventResult _onKey(FocusNode _, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    final keyboard = HardwareKeyboard.instance;
    if (key == LogicalKeyboardKey.escape) {
      // Back to what had focus before, such as a list or Clarify's keys.
      _focus.unfocus(disposition: UnfocusDisposition.previouslyFocusedChild);
      return KeyEventResult.handled;
    }
    if ((key != LogicalKeyboardKey.enter &&
            key != LogicalKeyboardKey.numpadEnter) ||
        keyboard.isShiftPressed ||
        keyboard.isAltPressed ||
        keyboard.isMetaPressed ||
        keyboard.isControlPressed ||
        // An input method uses Enter to confirm its candidate.
        _draft.controller.value.composing.isValid) {
      return KeyEventResult.ignored;
    }
    if (event is KeyDownEvent) unawaited(_save());
    return KeyEventResult.handled;
  }

  Future<void> _save() async {
    if (_draft.saving) return;
    final draft = _draft.controller;
    final text = draft.text;
    final parsed = _parse(text).lines;
    if (parsed.isEmpty) return;
    final capture = ref.read(captureItemProvider);
    final delete = ref.read(batchDeleteItemsProvider);
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    _draft.saving = true;
    // Clear at once so the next thought can be typed while this one saves.
    draft.clear();
    final batch = <Item>[];
    try {
      for (final line in parsed) {
        batch.add(
          await capture(
            title: line.title.trim(),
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
      // Put back the lines not saved, before anything typed since, so a
      // retry never duplicates. The draft outlives this field.
      final unsaved = [
        for (final line in captureLines(text).skip(batch.length)) line.text,
      ];
      draft.text = [
        ...unsaved,
        if (draft.text.isNotEmpty) draft.text,
      ].join('\n');
      messenger
        ?..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l.saveError)));
      return;
    } finally {
      _draft.saving = false;
    }
    if (!mounted) return;
    final ids = [for (final item in batch) item.id];
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        undoSnackBar(
          context,
          message: l.captureAddedCount(batch.length),
          onUndo: () => unawaited(
            delete(ids).catchError((Object _) {
              // Best effort: the Items stay in the Inbox to delete by hand.
            }),
          ),
        ),
      );
  }

  /// Opens the full capture sheet with the draft, for notes, dictation or a
  /// project choice the field cannot offer.
  Future<void> _openSheet() async {
    final draft = _draft.controller;
    final text = draft.text;
    final saved = await showCaptureSheet(context, initialText: text);
    if (saved != null && draft.text == text) draft.clear();
    if (mounted) _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l = AppLocalizations.of(context);
    final draft = _draft.controller;
    draft.highlight(_parse(draft.text).tokens, scheme.primary);
    final shortcut = shortcutLabel(captureShortcut(theme.platform));
    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(7),
      borderSide: BorderSide(color: color, width: width),
    );
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: _onKey,
      child: TextField(
        key: desktopCaptureFieldKey,
        controller: draft,
        focusNode: _focus,
        minLines: 1,
        maxLines: 4,
        keyboardType: TextInputType.multiline,
        textCapitalization: TextCapitalization.sentences,
        style: const TextStyle(fontSize: 13),
        decoration: InputDecoration(
          isDense: true,
          filled: true,
          fillColor: scheme.surfaceContainerLowest,
          hintText: l.captureToInbox,
          hintMaxLines: 1,
          hintStyle: TextStyle(
            color: scheme.onSurfaceVariant,
            overflow: TextOverflow.ellipsis,
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 8),
          prefixIcon: Icon(
            Icons.inbox_outlined,
            size: 17,
            color: context.gtd.inbox,
          ),
          prefixIconConstraints: const BoxConstraints(minWidth: 34),
          suffixIcon: Padding(
            padding: const EdgeInsetsDirectional.only(end: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _Kbd(shortcut),
                const SizedBox(width: 2),
                IconButton(
                  tooltip: l.captureTitle,
                  style: IconButton.styleFrom(
                    visualDensity: VisualDensity.standard,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    minimumSize: const Size.square(24),
                    maximumSize: const Size.square(24),
                    padding: EdgeInsets.zero,
                  ),
                  iconSize: 14,
                  icon: const Icon(Icons.open_in_full),
                  onPressed: _openSheet,
                ),
              ],
            ),
          ),
          suffixIconConstraints: const BoxConstraints(),
          border: border(scheme.outlineVariant, 1),
          enabledBorder: border(scheme.outlineVariant, 1),
          focusedBorder: border(scheme.primary, 2),
        ),
      ),
    );
  }
}
