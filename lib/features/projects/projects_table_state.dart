import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../domain/new_action_context.dart';
import 'project_table_controller.dart';

/// What the desktop Projects table keeps while it is used: the "No next
/// action" filter, the row open for writing, the text left in other rows
/// and the save in flight.
class ProjectsTableState {
  const ProjectsTableState({
    this.noNextActionOnly = false,
    this.kept = const {},
    this.editingId,
    this.drafts = const {},
    this.saving = false,
    this.saveFailed = false,
  });

  /// Only active projects without a next action are listed.
  final bool noNextActionOnly;

  /// Projects filled while the filter was on. They stay listed until the
  /// filter changes, so nothing moves under the pointer.
  final Set<String> kept;

  /// The project whose row shows the next-action field.
  final String? editingId;

  /// Half-typed next actions by project, kept when the field closes or moves.
  final Map<String, String> drafts;

  final bool saving;

  /// The last save failed; the field keeps its text and says so.
  final bool saveFailed;

  ProjectsTableState copyWith({
    bool? noNextActionOnly,
    Set<String>? kept,
    String? Function()? editingId,
    Map<String, String>? drafts,
    bool? saving,
    bool? saveFailed,
  }) => ProjectsTableState(
    noNextActionOnly: noNextActionOnly ?? this.noNextActionOnly,
    kept: kept ?? this.kept,
    editingId: editingId == null ? this.editingId : editingId(),
    drafts: drafts ?? this.drafts,
    saving: saving ?? this.saving,
    saveFailed: saveFailed ?? this.saveFailed,
  );
}

final projectsTableProvider =
    NotifierProvider<ProjectsTableController, ProjectsTableState>(
      ProjectsTableController.new,
    );

class ProjectsTableController extends Notifier<ProjectsTableState> {
  /// Every half-typed next action, the open field's included. Held outside
  /// [state] so typing does not notify every row; [state] gets a copy when
  /// the field closes or moves, which is when a blank row shows it.
  final _text = <String, String>{};

  Future<bool>? _inFlight;

  @override
  ProjectsTableState build() => const ProjectsTableState();

  void setFilter(bool noNextActionOnly) {
    if (state.noNextActionOnly == noNextActionOnly || state.saving) {
      return;
    }
    state = state.copyWith(
      noNextActionOnly: noNextActionOnly,
      kept: const {},
      editingId: () => null,
      drafts: Map.of(_text),
      saveFailed: false,
    );
  }

  /// Opens the field on [id]'s row.
  void open(String id) {
    if (state.saving || state.editingId == id) return;
    state = state.copyWith(
      editingId: () => id,
      drafts: Map.of(_text),
      saveFailed: false,
    );
  }

  /// Closes [id]'s field, keeping what was typed as its draft. Does nothing
  /// when another row has the field by now.
  void close(String id) {
    if (state.editingId != id || state.saving) return;
    state = state.copyWith(
      editingId: () => null,
      drafts: Map.of(_text),
      saveFailed: false,
    );
  }

  /// The field's text changed.
  void typed(String id, String text) {
    if (text.trim().isEmpty) {
      _text.remove(id);
    } else {
      _text[id] = text;
    }
    if (state.saveFailed) state = state.copyWith(saveFailed: false);
  }

  /// The text left in [id]'s row, the open field's included.
  String draftOf(String id) => _text[id] ?? '';

  /// Moves the field to the previous ([step] -1) or next (+1) project
  /// without a next action. Does nothing at either end.
  void move(String id, int step) {
    if (state.saving || state.editingId != id) return;
    final blanks = ref.read(projectBlankIdsProvider);
    final at = blanks.indexOf(id);
    if (at < 0 || at + step < 0 || at + step >= blanks.length) return;
    open(blanks[at + step]);
  }

  /// Saves [title] as [id]'s next action, then opens the next project
  /// without one below it, or closes the field when none is left. Does
  /// nothing while a save is in flight or when [title] is empty. On failure
  /// the field stays open with its text.
  Future<void> save(String id, String title, {String? typedContextId}) {
    if (state.saving || title.trim().isEmpty) return Future.value();
    final run = _save(id, title, typedContextId);
    _inFlight = run;
    return run.whenComplete(() {
      if (identical(_inFlight, run)) _inFlight = null;
    });
  }

  Future<bool> _save(String id, String title, String? typedContextId) async {
    final next = blankAfter(id);
    final add = ref.read(addProjectNextActionProvider);
    state = state.copyWith(saving: true, saveFailed: false);
    try {
      await add(
        id,
        title,
        context: const NewActionContext.byDefault().orTyped(typedContextId),
      );
    } catch (_) {
      state = state.copyWith(saving: false, saveFailed: true);
      return false;
    }
    _text.remove(id);
    state = state.copyWith(
      saving: false,
      kept: state.noNextActionOnly ? {...state.kept, id} : null,
      drafts: Map.of(_text),
      // Another row may have been opened while this one saved.
      editingId: state.editingId == id ? () => next : null,
    );
    return true;
  }

  /// The project without a next action that follows [id] in the table.
  String? blankAfter(String id) {
    final blanks = ref.read(projectBlankIdsProvider);
    final at = blanks.indexOf(id);
    return at < 0 || at + 1 >= blanks.length ? null : blanks[at + 1];
  }

  /// [id]'s project left the list (it was parked): moves its field to
  /// [next], a project found before the change, or closes it.
  void advance(String id, String? next) {
    if (state.editingId != id) return;
    state = state.copyWith(editingId: () => next, drafts: Map.of(_text));
  }

  /// Resolves once a save in flight is done: true when it was written, false
  /// when it failed and the page must stay for the user to see why. See
  /// `readyToLeavePage`.
  Future<bool> settle() => _inFlight ?? Future.value(true);
}
