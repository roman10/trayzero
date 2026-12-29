import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../application/backup_prompt.dart';
import '../../application/process_inbox_decision.dart';
import '../../application/providers.dart';
import '../../core/clock.dart';
import '../../domain/entities/entities.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/adaptive_workspace.dart' show hasWorkspaceRoom;
import '../common/calendar_aware_date_picker.dart';
import '../common/complete_with_undo.dart';
import '../common/delete_with_undo.dart';
import '../common/item_list_status_bar.dart' show HideKeyHintsButton;
import '../common/item_list_tile.dart';
import '../checklist/checklist_inline.dart';
import '../common/item_row.dart' show itemRowHeight;
import '../common/keyboard_shortcut_actions.dart'
    show returnKeyGlyph, shortcutLabel, undoShortcut;
import '../common/localized_dates.dart';
import '../common/localized_entity_labels.dart';
import '../common/notes_text.dart';
import '../inbox/inbox_selection.dart';
import '../common/item_selection.dart';
import '../projects/project_detail_screen.dart' show projectDueDatePickerRange;
import '../settings/backup_prompt_card.dart';
import '../settings/settings_controller.dart' show showKeyHintsProvider;
import 'process_inbox_controller.dart';

const _queueWidth = 300.0;
const _paneMinWidth = 560.0;
const _paneMaxWidth = 720.0;

/// The inbox rows grow with the page up to this width, at 1x text, short of
/// the width where a row adds its project column...
const _queueMaxWidth = 390.0;

/// ...taking this share of it, between [_queueWidth] and [_queueMaxWidth].
const _queueShare = .36;

/// Content width one-screen Clarify needs: the queue beside the outcomes.
const clarifyOneScreenWidth = _queueWidth + _paneMinWidth;

double _textScale(BuildContext context) =>
    math.max(1.0, MediaQuery.textScalerOf(context).scale(14) / 14);

/// Whether the page, within [constraints], has room for the inbox queue
/// beside every outcome.
bool hasClarifyOneScreenRoom(
  BuildContext context,
  BoxConstraints constraints,
) => hasWorkspaceRoom(
  context,
  constraints,
  primaryWidth: _queueWidth,
  detailWidth: _paneMinWidth,
);

/// The outcomes of Clarify, each with the key that chooses it.
enum ClarifyOutcome {
  reference(LogicalKeyboardKey.keyR),
  someday(LogicalKeyboardKey.keyS),
  trash(LogicalKeyboardKey.keyT),
  doItNow(LogicalKeyboardKey.keyD),
  waiting(LogicalKeyboardKey.keyW),
  project(LogicalKeyboardKey.keyP),
  appointment(LogicalKeyboardKey.keyA),
  calendar(LogicalKeyboardKey.keyC),
  nextAction(LogicalKeyboardKey.keyN);

  const ClarifyOutcome(this.key);
  final LogicalKeyboardKey key;

  /// The key cap shown beside the outcome. Keys are matched by their
  /// logical letter, so this is the same in every language.
  String get keyLabel => key.keyLabel.toUpperCase();
}

typedef ClarifyDecide =
    Future<void> Function(
      Item item,
      ProcessingDecision decision, {
      bool setUpProject,
    });

/// Clarify on one screen (desktop, wide windows), the desktop Inbox's
/// workbench: the inbox as dense rows beside the item being clarified and
/// every outcome at once, the actionable ones in the order GTD asks its
/// questions. One key per outcome; outcomes that need more open their
/// details in place. A click on a row clarifies it instead; while rows are
/// picked for a bulk action ([selection]) the bulk actions take the
/// outcomes' place and the keys wait.
///
/// Each outcome files exactly as the step-by-step flow does: the Process
/// screen supplies [onDecide] (snackbar, Undo, reminders, project setup),
/// the Calendar day picker and the Add details fields, and the draft lives
/// in [ProcessInboxController].
class ClarifyOneScreen extends ConsumerStatefulWidget {
  const ClarifyOneScreen({
    required this.items,
    required this.current,
    required this.busy,
    required this.appBar,
    required this.selection,
    required this.onDecide,
    required this.onEditCaptured,
    required this.onScheduleOnCalendar,
    this.onOpenItem,
    this.showBackupPrompt = false,
    this.filterBar,
    this.assignment,
    this.details,
    super.key,
  });

  final List<Item> items;
  final Item current;

  /// The page's bar: the Inbox's, or Clarify's over another page.
  final PreferredSizeWidget appBar;

  /// The rows picked for a bulk action.
  final ItemSelection selection;

  /// Opens an inbox item in the item editor, from its row's menu.
  final ValueChanged<String>? onOpenItem;

  /// Whether the backup nudge may show above the inbox rows (the Inbox page;
  /// not Clarify opened over another page).
  final bool showBackupPrompt;

  /// The Inbox page's filter, above the rows.
  final Widget? filterBar;

  /// A decision is saving: outcomes and keys wait.
  final bool busy;

  /// The project and area the capture arrived with, if any.
  final String? assignment;

  /// The Add details fields for the current draft, present while the draft
  /// is at the details step (after Next action or Calendar was chosen).
  final Widget? details;
  final ClarifyDecide onDecide;
  final Future<void> Function(Item item) onEditCaptured;

  /// Asks for the Calendar day; the draft then holds it, as an
  /// [appointment] when the Appointment outcome asked (ADR 0016).
  final Future<void> Function(Item item, {bool appointment})
  onScheduleOnCalendar;

  @override
  ConsumerState<ClarifyOneScreen> createState() => _ClarifyOneScreenState();
}

/// Gives Clarify's keys to the workbench on screen, if there is one: for the
/// command palette's "Process inbox" when the Inbox is already open. False
/// when no workbench is shown.
bool focusClarifyWorkbench() {
  for (final state in _ClarifyOneScreenState._mounted.toList().reversed) {
    if (state.mounted && (ModalRoute.of(state.context)?.isCurrent ?? false)) {
      state._keys.requestFocus();
      return true;
    }
  }
  return false;
}

class _ClarifyOneScreenState extends ConsumerState<ClarifyOneScreen> {
  static final _mounted = <_ClarifyOneScreenState>{};

  final _keys = FocusNode(debugLabel: 'Clarify keys');
  final _queueScroll = ScrollController();

  /// The backup nudge above the rows, to measure where the rows start.
  final _bannerKey = GlobalKey();
  final _waitingOn = TextEditingController();
  final _waitingOnFocus = FocusNode();
  final _projectName = TextEditingController();
  final _projectNameFocus = FocusNode();
  final _sectionName = TextEditingController();
  final _sectionNameFocus = FocusNode();

  /// The outcome whose details are open, for the current item.
  ClarifyOutcome? _open;
  DateTime? _projectDue;

  /// The section of the open Reference or Someday details: '' for none, a
  /// section id, or null to create the section named in [_sectionName].
  String? _section = '';

  ProcessInboxController get _controller =>
      ref.read(processInboxControllerProvider.notifier);

  @override
  void initState() {
    super.initState();
    _mounted.add(this);
    for (final text in [_waitingOn, _projectName, _sectionName]) {
      text.addListener(() => setState(() {}));
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // Keep to the item on screen while the inbox changes around it.
      if (_item case final item?) _controller.choose(item);
      _reveal();
    });
  }

  @override
  void didUpdateWidget(ClarifyOneScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.current.id == widget.current.id) return;
    // Filed, moved or undone: the next item starts with nothing open.
    _open = null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _reveal();
      _focusKeys();
    });
  }

  @override
  void dispose() {
    _mounted.remove(this);
    _keys.dispose();
    _queueScroll.dispose();
    _waitingOn.dispose();
    _waitingOnFocus.dispose();
    _projectName.dispose();
    _projectNameFocus.dispose();
    _sectionName.dispose();
    _sectionNameFocus.dispose();
    super.dispose();
  }

  /// The item being clarified, read at the moment of a key or tap so a key
  /// pressed before the screen rebuilds never acts on the previous item.
  Item? get _item {
    final items = _controller.queue;
    if (items == null || items.isEmpty) return null;
    return clarifyingItem(
      items,
      ref.read(processInboxControllerProvider).itemId,
    );
  }

  bool _offers(ClarifyOutcome outcome) =>
      outcome != ClarifyOutcome.waiting ||
      !ref.read(processInboxControllerProvider).skipDelegation;

  /// Takes the keys back once a field or dialog lets go of them, unless
  /// something is open over the page.
  void _focusKeys() {
    if (ModalRoute.of(context)?.isCurrent ?? false) _keys.requestFocus();
  }

  /// A dense row's height (see `ItemRow`), the same for every row.
  double _rowExtent(BuildContext context) =>
      itemRowHeight * _textScale(context);

  static const _queuePadding = EdgeInsets.fromLTRB(8, 6, 8, 8);

  /// Space above the first row: the backup nudge, if shown, and the list's
  /// top padding.
  double get _rowsTop =>
      (_bannerKey.currentContext?.size?.height ?? 0) + _queuePadding.top;

  /// Scrolls the queue just enough to show the current item.
  void _reveal() {
    if (!_queueScroll.hasClients) return;
    final index = widget.items.indexWhere((i) => i.id == widget.current.id);
    if (index < 0) return;
    final extent = _rowExtent(context);
    final position = _queueScroll.position;
    final top = _rowsTop + index * extent;
    final bottom = top + extent;
    if (top < position.pixels) {
      _queueScroll.jumpTo(top);
    } else if (bottom > position.pixels + position.viewportDimension) {
      _queueScroll.jumpTo(
        math.min(bottom - position.viewportDimension, position.maxScrollExtent),
      );
    }
  }

  // ---- Keys ----------------------------------------------------------------

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final keyboard = HardwareKeyboard.instance;
    // Command chords (⌘Z, ⌘N, …) belong to the app.
    if (keyboard.isMetaPressed ||
        keyboard.isControlPressed ||
        keyboard.isAltPressed) {
      return KeyEventResult.ignored;
    }
    // Dialogs, menus and sheets over the page keep their keys.
    if (!(ModalRoute.of(context)?.isCurrent ?? false)) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    final repeat = event is KeyRepeatEvent;
    // While rows are picked the keys wait; Esc stops picking.
    if (widget.selection.active) {
      if (key != LogicalKeyboardKey.escape || repeat) {
        return KeyEventResult.ignored;
      }
      widget.selection.exit();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.escape) {
      // Closes the open details, from their field too. With nothing open,
      // Esc leaves the page as it does everywhere.
      if (_open == null || repeat) return KeyEventResult.ignored;
      _close();
      return KeyEventResult.handled;
    }
    // Letters, Enter and arrows belong to a text field that has focus.
    if (_editingText() || widget.busy) return KeyEventResult.ignored;
    // Arrows and Enter act on a focused button or chip when there is one.
    final onPage = FocusManager.instance.primaryFocus == node;
    switch (key) {
      case LogicalKeyboardKey.keyJ:
        return _move(1);
      case LogicalKeyboardKey.keyK:
        return _move(-1);
      case LogicalKeyboardKey.arrowDown when onPage:
        return _move(1);
      case LogicalKeyboardKey.arrowUp when onPage:
        return _move(-1);
      case LogicalKeyboardKey.arrowRight when onPage && _choosingSection:
        return _moveSection(1);
      case LogicalKeyboardKey.arrowLeft when onPage && _choosingSection:
        return _moveSection(-1);
    }
    // Holding a key down never files a run of items.
    if (repeat) return KeyEventResult.ignored;
    if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter) {
      final open = _open;
      if (!onPage || open == null) return KeyEventResult.ignored;
      _confirm(open);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.keyE) {
      if (_item case final item?) widget.onEditCaptured(item);
      return KeyEventResult.handled;
    }
    for (final outcome in ClarifyOutcome.values) {
      if (outcome.key == key && _offers(outcome)) {
        _pick(outcome);
        return KeyEventResult.handled;
      }
    }
    return KeyEventResult.ignored;
  }

  static bool _editingText() {
    final focus = FocusManager.instance.primaryFocus?.context;
    return focus != null &&
        (focus.widget is EditableText ||
            focus.findAncestorStateOfType<EditableTextState>() != null);
  }

  KeyEventResult _move(int by) {
    final items = _controller.queue ?? const <Item>[];
    final at = items.indexWhere((i) => i.id == _item?.id);
    final to = at + by;
    if (at >= 0 && to >= 0 && to < items.length) _choose(items[to]);
    return KeyEventResult.handled;
  }

  /// Whether the open details choose a section: Reference's, or Someday's
  /// once it has sections (ADR 0025).
  bool get _choosingSection =>
      _open == ClarifyOutcome.reference || _open == ClarifyOutcome.someday;

  /// The sections of the list [outcome] files to.
  Map<String, String>? _sectionsOf(ClarifyOutcome outcome) => ref
      .read(
        outcome == ClarifyOutcome.someday
            ? somedaySectionsProvider
            : referenceSectionsProvider,
      )
      .valueOrNull;

  KeyEventResult _moveSection(int by) {
    final ids = ['', ...?_sectionsOf(_open!)?.keys, null];
    final at = ids.indexOf(_section);
    _pickSection(ids[(at + by) % ids.length]);
    return KeyEventResult.handled;
  }

  // ---- Choosing and filing -------------------------------------------------

  /// Moves to [item] in the queue, leaving the current one in the inbox.
  void _choose(Item item) {
    setState(() => _open = null);
    _controller.choose(item);
    _focusKeys();
  }

  void _close() {
    setState(() => _open = null);
    _focusKeys();
  }

  /// Opens the details of [outcome] and puts the cursor in its field, if it
  /// has one.
  void _openDetails(ClarifyOutcome outcome) {
    setState(() => _open = outcome);
    final field = switch (outcome) {
      ClarifyOutcome.waiting => _waitingOnFocus,
      ClarifyOutcome.project => _projectNameFocus,
      ClarifyOutcome.reference ||
      ClarifyOutcome.someday when _section == null => _sectionNameFocus,
      _ => null,
    };
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) (field ?? _keys).requestFocus();
    });
  }

  void _pickSection(String? section) {
    setState(() => _section = section);
    if (section == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _sectionNameFocus.requestFocus();
      });
    }
  }

  /// Chooses [outcome]: files it at once, or opens what it still needs.
  /// Choosing the open outcome again files it.
  void _pick(ClarifyOutcome outcome, {bool newSection = false}) {
    final item = _item;
    if (item == null || widget.busy) return;
    if (_open == outcome && !newSection) return _confirm(outcome);
    final draft = ref.read(processInboxControllerProvider);
    switch (outcome) {
      case ClarifyOutcome.someday:
        // With no Someday sections, S files at once, as it always has.
        // Clarify never makes the first one: no new-section button here.
        if (_sectionsOf(outcome)?.isEmpty ?? true) {
          _file(item, const SomedayDecision());
          return;
        }
        _section = '';
        _sectionName.clear();
        _openDetails(outcome);
      case ClarifyOutcome.trash:
        _file(item, const TrashDecision());
      case ClarifyOutcome.doItNow:
        _file(item, const DoItNowDecision());
      case ClarifyOutcome.reference:
        final sections = ref.read(referenceSectionsProvider).valueOrNull;
        // With no sections there is nothing to choose: filing stays one key.
        if ((sections?.isEmpty ?? true) && !newSection) {
          _file(item, const ReferenceDecision());
          return;
        }
        _section = newSection ? null : '';
        _sectionName.clear();
        _openDetails(outcome);
      case ClarifyOutcome.waiting:
        _waitingOn.clear();
        _openDetails(outcome);
      case ClarifyOutcome.project:
        _projectName.text = item.title;
        _projectDue = item.dueAt;
        _openDetails(outcome);
      case ClarifyOutcome.nextAction:
        // The step flow's "Available now": no start date, no Calendar day.
        if (draft.step != ProcessStep.detail || draft.calendarDate != null) {
          _controller.advanceToDetails();
        }
        _openDetails(outcome);
      case ClarifyOutcome.calendar || ClarifyOutcome.appointment:
        final appointment = outcome == ClarifyOutcome.appointment;
        _openDetails(outcome);
        // Scheduling always asks for the day. A day already chosen for the
        // other of the two stays; only what happens once it is over changes.
        if (draft.calendarDate == null) {
          widget.onScheduleOnCalendar(item, appointment: appointment);
        } else {
          _controller.setAppointment(appointment);
        }
    }
  }

  /// Files the open [outcome] with what its details hold, or asks for what
  /// is still missing.
  void _confirm(ClarifyOutcome outcome, {bool setUpProject = false}) {
    final item = _item;
    if (item == null || widget.busy) return;
    final draft = ref.read(processInboxControllerProvider);
    switch (outcome) {
      case ClarifyOutcome.reference || ClarifyOutcome.someday:
        final sections = _sectionsOf(outcome) ?? {};
        final name = _sectionName.text.trim();
        if (_section == null && name.isEmpty) return;
        final newName = _section == null ? name : null;
        _file(
          item,
          outcome == ClarifyOutcome.someday
              ? somedayDecisionFor(
                  sections,
                  sectionId: _section,
                  newName: newName,
                )
              : referenceDecisionFor(
                  sections,
                  sectionId: _section,
                  newName: newName,
                ),
        );
      case ClarifyOutcome.waiting:
        final who = _waitingOn.text.trim();
        if (who.isNotEmpty) _file(item, WaitingDecision(who));
      case ClarifyOutcome.project:
        final title = _projectName.text.trim();
        if (title.isEmpty) return;
        _file(
          item,
          ToProjectDecision(draft: (title: title, dueAt: _projectDue)),
          setUpProject: setUpProject,
        );
      case ClarifyOutcome.calendar || ClarifyOutcome.appointment:
        final appointment = outcome == ClarifyOutcome.appointment;
        if (draft.calendarDate == null || draft.step != ProcessStep.detail) {
          widget.onScheduleOnCalendar(item, appointment: appointment);
        } else {
          _controller.setAppointment(appointment);
          _file(
            item,
            ref.read(processInboxControllerProvider).detailDecision(),
          );
        }
      case ClarifyOutcome.nextAction:
        if (draft.step == ProcessStep.detail &&
            draft.calendarDate == null &&
            !draft.deadlineBeforeStart) {
          _file(item, draft.detailDecision());
        }
      case ClarifyOutcome.trash || ClarifyOutcome.doItNow:
        _pick(outcome);
    }
  }

  void _file(
    Item item,
    ProcessingDecision decision, {
    bool setUpProject = false,
  }) {
    widget.onDecide(item, decision, setUpProject: setUpProject);
  }

  Future<void> _pickProjectDue() async {
    final now = ref.read(clockProvider).now();
    final range = projectDueDatePickerRange(now, _projectDue);
    final picked = await showCalendarAwareDatePicker(
      context: context,
      firstDate: range.first,
      lastDate: range.last,
      initialDate: range.initial,
    );
    if (picked != null && mounted) setState(() => _projectDue = picked);
  }

  // ---- Layout --------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scale = _textScale(context);
    final selection = widget.selection;
    return Scaffold(
      appBar: widget.appBar,
      body: SafeArea(
        child: Focus(
          focusNode: _keys,
          autofocus: true,
          onKeyEvent: _onKey,
          child: LayoutBuilder(
            builder: (context, constraints) {
              // The rows take a share of a wide page, never the room the
              // outcomes need.
              final queueWidth = math.max(
                _queueWidth * scale,
                math.min(
                  (constraints.maxWidth * _queueShare).clamp(
                    _queueWidth * scale,
                    _queueMaxWidth * scale,
                  ),
                  constraints.maxWidth - 1 - _paneMinWidth * scale,
                ),
              );
              // Tab finishes the list before the outcomes instead of
              // weaving between their rows.
              return Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: queueWidth,
                    child: FocusTraversalGroup(child: _queue(l10n)),
                  ),
                  const VerticalDivider(width: 1),
                  Expanded(
                    child: FocusTraversalGroup(
                      child: selection.active
                          ? InboxBulkActionsPanel(
                              selection: selection,
                              items: widget.items,
                            )
                          : AbsorbPointer(
                              absorbing: widget.busy,
                              child: _pane(l10n),
                            ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _queue(AppLocalizations l10n) {
    final items = widget.items;
    final selection = widget.selection;
    final picking = selection.active;
    selection.retain(items);
    final qualifiers = taskAreaQualifiers(
      items,
      ref.watch(projectsProvider).valueOrNull,
      ref.watch(areasProvider).valueOrNull,
      l10n,
    );
    final banner =
        widget.showBackupPrompt &&
        !picking &&
        ref.watch(backupPromptVisibleProvider);
    final open = widget.onOpenItem;
    // Few captures have a date; without one the titles take its room.
    final dueColumn = items.any((item) => item.dueAt != null);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ?widget.filterBar,
        Expanded(
          child: CustomScrollView(
            key: const Key('clarify-queue'),
            controller: _queueScroll,
            slivers: [
              if (banner)
                SliverToBoxAdapter(
                  child: KeyedSubtree(
                    key: _bannerKey,
                    child: const BackupPromptCard(),
                  ),
                ),
              SliverPadding(
                padding: _queuePadding,
                sliver: SliverFixedExtentList.builder(
                  itemExtent: _rowExtent(context),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final current = !picking && item.id == widget.current.id;
                    return ItemListTile(
                      key: ValueKey(item.id),
                      item: item,
                      areaQualifier: qualifiers[item.id],
                      highlighted: current,
                      selectionMode: picking,
                      selected: selection.contains(item.id),
                      onToggleSelected: () => selection.toggle(item.id),
                      onStartSelection: () => selection.enter(item.id),
                      // A click clarifies the row; the one being clarified
                      // is edited beside it.
                      onTap: current ? null : () => _choose(item),
                      tapLabel: l10n.clarify,
                      // Done before it was clarified: completes in place.
                      onComplete: () => completeWithUndo(context, ref, item.id),
                      onDelete: () => deleteWithUndo(context, ref, item.id),
                      dueColumn: dueColumn,
                      fixedHeight: true,
                      actions: [
                        if (open != null)
                          (
                            label: l10n.inboxEditAllDetails,
                            onSelected: () => open(item.id),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _pane(AppLocalizations l10n) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final item = widget.current;
    final draft = ref.watch(processInboxControllerProvider);
    final sections = ref.watch(referenceSectionsProvider).valueOrNull ?? {};
    final somedaySections =
        ref.watch(somedaySectionsProvider).valueOrNull ?? const {};
    final now = ref.read(clockProvider).now();
    final notes = item.notes;
    final edit = widget.busy ? null : () => widget.onEditCaptured(item);

    Widget group(String label) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Semantics(
        header: true,
        child: Text(
          label,
          style: theme.textTheme.labelLarge?.copyWith(
            fontSize: 13,
            color: scheme.onSurfaceVariant,
          ),
        ),
      ),
    );

    Widget outcome(ClarifyOutcome o, IconData icon, String label) =>
        _OutcomeButton(
          key: ValueKey(o),
          icon: icon,
          label: label,
          keyLabel: o.keyLabel,
          selected: _open == o,
          color: o == ClarifyOutcome.trash ? scheme.error : scheme.primary,
          onPressed: () => _pick(o),
          trailing: o == ClarifyOutcome.reference && sections.isEmpty
              ? IconButton(
                  key: const Key('clarify-new-section'),
                  tooltip: l10n.referenceNewSectionAction,
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.create_new_folder_outlined, size: 20),
                  onPressed: () => _pick(o, newSection: true),
                )
              : null,
        );

    final ladder = [
      (
        o: ClarifyOutcome.doItNow,
        q: l10n.twoMinQuestion,
        icon: Icons.check_circle_outline,
        label: l10n.clarifyDoItNow,
      ),
      if (_offers(ClarifyOutcome.waiting))
        (
          o: ClarifyOutcome.waiting,
          q: l10n.delegateQuestion,
          icon: Icons.hourglass_top_outlined,
          label: l10n.waitingFor,
        ),
      (
        o: ClarifyOutcome.project,
        q: l10n.clarifyMultiStepQuestion,
        icon: Icons.folder_outlined,
        label: l10n.project,
      ),
      (
        o: ClarifyOutcome.appointment,
        q: l10n.clarifyAppointmentQuestion,
        icon: Icons.event_available_outlined,
        label: l10n.clarifyAppointment,
      ),
      (
        o: ClarifyOutcome.calendar,
        q: l10n.clarifyDayQuestion,
        icon: Icons.event_outlined,
        label: l10n.calendar,
      ),
      (
        o: ClarifyOutcome.nextAction,
        q: l10n.decisionOtherwiseQ,
        icon: Icons.bolt_outlined,
        label: l10n.nextAction,
      ),
    ];

    return Align(
      alignment: AlignmentDirectional.topStart,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(32, 24, 32, 32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _paneMaxWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                [
                  l10n.clarifyCapturedOn(
                    localizedDeferLabel(
                      item.createdAt,
                      l10n,
                      now: now,
                      alwaysShowTime: true,
                      use24h: use24HourOf(context),
                    ),
                  ),
                  if (item.addedBy case final app?) l10n.addedByLabel(app),
                ].join(' · '),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: InkWell(
                      key: const Key('clarify-title'),
                      onTap: edit,
                      // Screen readers get the labelled edit button instead.
                      excludeFromSemantics: true,
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Text(
                          item.title,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontSize: 20,
                            height: 1.3,
                            letterSpacing: -0.2,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.processEditCaptured,
                    icon: const Icon(Icons.edit_outlined, size: 20),
                    onPressed: edit,
                  ),
                ],
              ),
              if (widget.assignment case final label?)
                Text(label, style: theme.textTheme.bodyMedium),
              if (notes != null && notes.isNotEmpty)
                ConstrainedBox(
                  // A long note scrolls on its own, so the outcomes stay in
                  // view.
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.sizeOf(context).height * 0.25,
                  ),
                  child: SingleChildScrollView(
                    primary: false,
                    padding: const EdgeInsets.only(top: 4),
                    child: NotesText(
                      text: notes,
                      baseStyle: TextStyle(
                        fontSize: 13,
                        height: 1.4,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ChecklistInline(itemId: item.id),
              const SizedBox(height: 20),
              group(l10n.clarifyNotActionable),
              // Whole buttons move to the next row; a label never wraps
              // inside its button.
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  outcome(
                    ClarifyOutcome.reference,
                    Icons.bookmark_outline,
                    l10n.clarifyKeepAsReference,
                  ),
                  outcome(
                    ClarifyOutcome.someday,
                    Icons.cloud_outlined,
                    l10n.somedayMaybe,
                  ),
                  outcome(
                    ClarifyOutcome.trash,
                    Icons.delete_outline,
                    l10n.actionableTrash,
                  ),
                ],
              ),
              if (_open == ClarifyOutcome.reference)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: _DetailsStrip(
                    borderRadius: BorderRadius.circular(8),
                    child: _sectionDetails(
                      l10n,
                      ClarifyOutcome.reference,
                      sections,
                    ),
                  ),
                ),
              if (_open == ClarifyOutcome.someday)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: _DetailsStrip(
                    borderRadius: BorderRadius.circular(8),
                    child: _sectionDetails(
                      l10n,
                      ClarifyOutcome.someday,
                      somedaySections,
                    ),
                  ),
                ),
              const SizedBox(height: 20),
              group(l10n.clarifyActionableLadder),
              DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(color: scheme.outlineVariant),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(7),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (index, rung) in ladder.indexed) ...[
                        if (index > 0) const Divider(height: 1),
                        _LadderRow(
                          key: ValueKey(rung.o),
                          question: rung.q,
                          icon: rung.icon,
                          label: rung.label,
                          keyLabel: rung.o.keyLabel,
                          expanded: _open == rung.o,
                          onPressed: () => _pick(rung.o),
                        ),
                        if (_open == rung.o)
                          _DetailsStrip(
                            child: switch (rung.o) {
                              ClarifyOutcome.waiting => _waitingDetails(l10n),
                              ClarifyOutcome.project => _projectDetails(l10n),
                              ClarifyOutcome.calendar ||
                              ClarifyOutcome.appointment => _calendarDetails(
                                l10n,
                                draft,
                                appointment:
                                    rung.o == ClarifyOutcome.appointment,
                              ),
                              _ => _nextActionDetails(l10n, draft),
                            },
                          ),
                      ],
                    ],
                  ),
                ),
              ),
              if (ref.watch(showKeyHintsProvider)) ...[
                const SizedBox(height: 12),
                _hints(l10n),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _confirmRow({
    required String label,
    required VoidCallback? onPressed,
    List<Widget> leading = const [],
  }) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Wrap(
        alignment: WrapAlignment.end,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 8,
        children: [
          TextButton(onPressed: _close, child: Text(l10n.cancel)),
          ...leading,
          FilledButton(
            onPressed: onPressed,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(child: Text(label, textAlign: TextAlign.center)),
                const SizedBox(width: 8),
                _KeyCap(_enterLabel(context), onFilled: true),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// The section to file a Reference or Someday [outcome] in: none (the
  /// default), one of [sections], or a new one named in place.
  Widget _sectionDetails(
    AppLocalizations l10n,
    ClarifyOutcome outcome,
    Map<String, String> sections,
  ) {
    final someday = outcome == ClarifyOutcome.someday;
    final newSection = _section == null;
    final name = _sectionName.text.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.referenceSectionLabel),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final MapEntry(key: id, value: label) in {
              '': someday ? l10n.somedayNoSection : l10n.referenceUnfiled,
              ...sections,
            }.entries)
              ChoiceChip(
                label: Text(label),
                selected: _section == id,
                onSelected: (_) => _pickSection(id),
              ),
            ChoiceChip(
              avatar: const Icon(Icons.create_new_folder_outlined, size: 18),
              label: Text(l10n.referenceNewSection),
              selected: newSection,
              onSelected: (_) => _pickSection(null),
            ),
          ],
        ),
        if (newSection)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: TextField(
              key: const Key('clarify-section-name'),
              controller: _sectionName,
              focusNode: _sectionNameFocus,
              decoration: InputDecoration(labelText: l10n.nameLabel),
              textCapitalization: TextCapitalization.sentences,
              onEditingComplete: () {},
              onSubmitted: (_) => _confirm(outcome),
            ),
          ),
        _confirmRow(
          label: someday
              ? l10n.batchMoveToSomeday
              : l10n.clarifyKeepAsReference,
          onPressed: newSection && name.isEmpty
              ? null
              : () => _confirm(outcome),
        ),
      ],
    );
  }

  Widget _waitingDetails(AppLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      TextField(
        key: const Key('clarify-waiting-on'),
        controller: _waitingOn,
        focusNode: _waitingOnFocus,
        decoration: InputDecoration(
          labelText: l10n.waitingOnPromptTitle,
          hintText: l10n.waitingOnPromptHint,
        ),
        textCapitalization: TextCapitalization.sentences,
        // Enter on an empty name keeps the cursor in the field.
        onEditingComplete: () {},
        onSubmitted: (_) => _confirm(ClarifyOutcome.waiting),
      ),
      _confirmRow(
        label: l10n.clarifyFileWaiting,
        onPressed: _waitingOn.text.trim().isEmpty
            ? null
            : () => _confirm(ClarifyOutcome.waiting),
      ),
    ],
  );

  Widget _projectDetails(AppLocalizations l10n) {
    final scheme = Theme.of(context).colorScheme;
    final due = _projectDue;
    final named = _projectName.text.trim().isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          key: const Key('clarify-project-name'),
          controller: _projectName,
          focusNode: _projectNameFocus,
          decoration: InputDecoration(
            labelText: l10n.projectName,
            hintText: l10n.projectNameHint,
          ),
          textCapitalization: TextCapitalization.sentences,
          onEditingComplete: () {},
          onSubmitted: (_) => _confirm(ClarifyOutcome.project),
        ),
        ListTile(
          key: const Key('clarify-project-due'),
          contentPadding: EdgeInsets.zero,
          leading: Icon(Icons.event_outlined, color: scheme.primary),
          title: Text(l10n.dueDate),
          subtitle: Text(
            due == null
                ? l10n.notSet
                : DateFormat.yMMMEd(l10n.dateLocaleName).format(due),
          ),
          trailing: due == null
              ? Icon(Icons.add, color: scheme.onSurfaceVariant)
              : IconButton(
                  tooltip: l10n.clearDate,
                  icon: const Icon(Icons.close),
                  onPressed: () => setState(() => _projectDue = null),
                ),
          onTap: _pickProjectDue,
        ),
        _confirmRow(
          label: l10n.processCreateProjectAndContinue,
          onPressed: named ? () => _confirm(ClarifyOutcome.project) : null,
          leading: [
            OutlinedButton(
              onPressed: named
                  ? () => _confirm(ClarifyOutcome.project, setUpProject: true)
                  : null,
              child: Text(l10n.processCreateAndSetUpProject),
            ),
          ],
        ),
      ],
    );
  }

  Widget _calendarDetails(
    AppLocalizations l10n,
    ProcessInboxState draft, {
    required bool appointment,
  }) {
    final outcome = appointment
        ? ClarifyOutcome.appointment
        : ClarifyOutcome.calendar;
    final scheduled =
        draft.calendarDate != null && draft.step == ProcessStep.detail;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (scheduled)
          ?widget.details
        else
          ListTile(
            key: const Key('clarify-choose-day'),
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              Icons.event,
              color: Theme.of(context).colorScheme.primary,
            ),
            title: Text(
              appointment ? l10n.clarifyAppointmentDoor : l10n.deferCalendar,
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => widget.onScheduleOnCalendar(
              widget.current,
              appointment: appointment,
            ),
          ),
        _confirmRow(
          label: l10n.processFileCalendar,
          onPressed: scheduled ? () => _confirm(outcome) : null,
        ),
      ],
    );
  }

  Widget _nextActionDetails(AppLocalizations l10n, ProcessInboxState draft) {
    final captured = widget.current.deferUntil;
    final ready =
        draft.step == ProcessStep.detail && draft.calendarDate == null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // A start date the item arrived with stays a one-click answer
        // (ADR 0007), as in the step-by-step flow.
        if (captured != null && draft.defer != captured)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: FilledButton.tonalIcon(
                icon: const Icon(Icons.schedule_send_outlined),
                label: Text(
                  l10n.deferUseStartDate(
                    localizedCapturedDate(
                      context,
                      captured,
                      isDate: widget.current.deferIsDate,
                    ),
                  ),
                ),
                onPressed: () => _controller.advanceToDetails(
                  deferUntil: captured,
                  deferDateOnly: widget.current.deferDateOnly,
                ),
              ),
            ),
          ),
        if (ready) ?widget.details,
        _confirmRow(
          label: l10n.processFileNextAction,
          onPressed: ready && !draft.deadlineBeforeStart
              ? () => _confirm(ClarifyOutcome.nextAction)
              : null,
        ),
      ],
    );
  }

  Widget _hints(AppLocalizations l10n) {
    final theme = Theme.of(context);
    final style = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    Widget hint(List<String> keys, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final key in keys) ...[_KeyCap(key), const SizedBox(width: 4)],
        const SizedBox(width: 2),
        Flexible(child: Text(label, style: style)),
      ],
    );
    return Row(
      children: [
        Expanded(
          child: Wrap(
            spacing: 20,
            runSpacing: 8,
            children: [
              hint(['J', 'K'], l10n.clarifyMoveHint),
              hint(['E'], l10n.processEditCaptured),
              hint([shortcutLabel(undoShortcut(theme.platform))], l10n.undo),
              if (_open != null) hint(['Esc'], l10n.cancel),
            ],
          ),
        ),
        const SizedBox(width: 8),
        HideKeyHintsButton(onHidden: _focusKeys),
      ],
    );
  }
}

String _enterLabel(BuildContext context) =>
    Theme.of(context).platform == TargetPlatform.macOS
    ? returnKeyGlyph
    : 'Enter';

/// One not-actionable outcome: icon, label and its key.
class _OutcomeButton extends StatelessWidget {
  const _OutcomeButton({
    required this.icon,
    required this.label,
    required this.keyLabel,
    required this.selected,
    required this.color,
    required this.onPressed,
    this.trailing,
    super.key,
  });

  final IconData icon;
  final String label;
  final String keyLabel;
  final bool selected;
  final Color color;
  final VoidCallback onPressed;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: selected ? scheme.secondaryContainer : Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(7),
        side: BorderSide(
          color: selected ? scheme.primary : scheme.outlineVariant,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: InkWell(
              onTap: onPressed,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 32),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 6,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, size: 18, color: color),
                      const SizedBox(width: 9),
                      // One line: past the pane's width it ellipsizes rather
                      // than wrap inside the button.
                      Flexible(
                        child: Text(
                          label,
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _KeyCap(keyLabel, boxed: false),
                    ],
                  ),
                ),
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// One rung of the actionable ladder: the question, and the outcome a yes
/// leads to.
class _LadderRow extends StatelessWidget {
  const _LadderRow({
    required this.question,
    required this.icon,
    required this.label,
    required this.keyLabel,
    required this.expanded,
    required this.onPressed,
    super.key,
  });

  final String question;
  final IconData icon;
  final String label;
  final String keyLabel;
  final bool expanded;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: expanded ? scheme.secondaryContainer : Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 38),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Text(
                    question,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontSize: 13,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: Row(
                    children: [
                      Icon(icon, size: 18, color: scheme.primary),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          label,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _KeyCap(keyLabel, boxed: false),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The details of the open outcome, in place under it.
class _DetailsStrip extends StatelessWidget {
  const _DetailsStrip({required this.child, this.borderRadius});

  final Widget child;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.surfaceContainerHigh,
    borderRadius: borderRadius,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: child,
    ),
  );
}

/// A key name: in a small box in the hints and on the confirm button, plain
/// beside the choice it picks. Screen readers hear it as a hint of the control
/// it labels.
class _KeyCap extends StatelessWidget {
  const _KeyCap(this.text, {this.onFilled = false, this.boxed = true});

  final String text;
  final bool boxed;

  /// On a filled button, so it takes the button's colors.
  final bool onFilled;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final foreground = onFilled ? scheme.onPrimary : scheme.onSurfaceVariant;
    return Semantics(
      hint: text,
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: !boxed
              ? null
              : onFilled
              ? scheme.onPrimary.withValues(alpha: 0.2)
              : scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(5),
        ),
        child: Text(
          text,
          textDirection: TextDirection.ltr,
          style: TextStyle(fontSize: 12, height: 1.2, color: foreground),
        ),
      ),
    );
  }
}
