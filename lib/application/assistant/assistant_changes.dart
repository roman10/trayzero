import 'package:flutter/foundation.dart' show debugPrint;

import '../../core/clock.dart';
import '../../data/db/database.dart';
import '../../data/repositories/area_repository.dart';
import '../../data/repositories/context_repository.dart';
import '../../data/repositories/import_history.dart';
import '../../data/repositories/item_repository.dart';
import '../../data/repositories/project_repository.dart';
import '../../data/repositories/project_section_repository.dart';
import '../../domain/assistant/assistant_activity.dart'
    show assistantLine, assistantText;
import '../../domain/assistant/assistant_change.dart';
import '../../domain/assistant/assistant_client.dart';
import '../../domain/assistant/assistant_undo.dart';
import '../../domain/entities/entities.dart';
import '../../domain/import/import_plan.dart' show normalizeContextName;
import '../complete_item.dart';
import '../create_project.dart';
import '../delete_item.dart';
import '../reminder_inputs.dart';
import '../save_item.dart';
import '../set_today_focus.dart';
import '../trash_item.dart';
import 'assistant_library.dart';
import 'assistant_tools.dart' show AssistantToolException;
import 'project_plan.dart';
import 'project_plan_store.dart';

final class AssistantPlanProposal extends AssistantProposal {
  AssistantPlanProposal(this.prepared) : super(0);
  final PreparedPlan prepared;
  ProjectPlan get plan => prepared.plan!;
}

/// One change waiting for the person's answer (ADR 0023 §5).
sealed class AssistantProposal {
  const AssistantProposal(this.index);

  /// Its place in the tool call, for the result.
  final int index;
}

/// A change to an Item, with what the review shows: the Item when the
/// assistant asked, and as the change would leave it.
final class AssistantItemProposal extends AssistantProposal {
  const AssistantItemProposal(
    super.index, {
    required this.change,
    required this.before,
    required this.after,
    this.fromName,
    this.toName,
  });

  final AssistantItemChange change;
  final Item before;
  final Item after;

  /// The context or Project left and joined, by name; null for none.
  final String? fromName;
  final String? toName;
}

/// A new Project with its first actions, accepted or declined as one.
final class AssistantProjectProposal extends AssistantProposal {
  const AssistantProjectProposal(
    super.index, {
    required this.title,
    required this.addedBy,
    this.outcome,
    this.areaId,
    this.areaName,
    this.actions = const [],
  });

  final String title;
  final String? outcome;
  final String? areaId;
  final String? areaName;
  final List<String> actions;

  /// The assistant's name, kept on what it creates (ADR 0023 §7).
  final String addedBy;
}

enum AssistantChangeResult { applied, declined, skipped, invalid }

/// What happened to one change, as the assistant is told.
final class AssistantChangeOutcome {
  const AssistantChangeOutcome(
    this.result, [
    this.reason,
    this.details = const {},
  ]);

  const AssistantChangeOutcome.declined([String? reason])
    : this(AssistantChangeResult.declined, reason);

  final AssistantChangeResult result;

  /// Why, when it was not applied.
  final String? reason;

  /// Ids of rows the change created.
  final Map<String, Object?> details;
}

typedef AssistantOutcomes = Map<AssistantProposal, AssistantChangeOutcome>;

/// A change call after validation: what to ask the person about, and what
/// was wrong with the rest.
final class AssistantChangeCall {
  AssistantChangeCall._(
    this.reason,
    this._entries,
    this._invalid,
    this.proposals, {
    this.replayDetails,
  });

  /// Why the assistant asks, in its own words: one line of plain text, cut
  /// to [AssistantChanges.maxReason].
  final String? reason;

  /// Each change as given: its type and, where it has one, its Item id.
  final List<Map<String, Object?>> _entries;
  final Map<int, String> _invalid;
  final List<AssistantProposal> proposals;

  final Map<String, Object?>? replayDetails;

  /// The tool result once every proposal has its outcome.
  Map<String, Object?> result(AssistantOutcomes outcomes) {
    final byIndex = {
      if (replayDetails case final details?)
        0: AssistantChangeOutcome(AssistantChangeResult.applied, null, details),
      for (final p in proposals)
        p.index: outcomes[p] ?? const AssistantChangeOutcome.declined(),
      for (final MapEntry(:key, :value) in _invalid.entries)
        key: AssistantChangeOutcome(AssistantChangeResult.invalid, value),
    };
    return {
      'results': [
        for (final (i, entry) in _entries.indexed)
          {
            'index': i,
            ...entry,
            'result': byIndex[i]!.result.name,
            'reason': ?byIndex[i]!.reason,
            ...byIndex[i]!.details,
          },
      ],
      for (final result in AssistantChangeResult.values)
        result.name: byIndex.values.where((o) => o.result == result).length,
    };
  }
}

/// Runs a write to one Item so that it and an open editor of that Item cannot
/// overwrite each other. The UI supplies it, since it holds the editors.
typedef BesideEditor =
    Future<void> Function(String itemId, Future<void> Function() write);

/// For where no editor can be open.
Future<void> noEditor(String itemId, Future<void> Function() write) => write();

/// What applying a review did: an outcome per proposal, and its Undo.
final class AssistantApplied {
  AssistantApplied(this.outcomes, this.steps, this._undo);

  final AssistantOutcomes outcomes;

  /// What was done, oldest first.
  final List<(AssistantProposal, AssistantUndoStep)> steps;
  final Future<int> Function(BesideEditor besideEditor) _undo;

  int count(AssistantChangeResult result) =>
      outcomes.values.where((o) => o.result == result).length;

  /// Puts back what was applied, newest first. Anything edited since is left
  /// as it is; returns how many changes that held back, in part or whole.
  Future<int> undo({BesideEditor besideEditor = noEditor}) =>
      _undo(besideEditor);
}

/// What undoing [AssistantUndoStep]s did.
typedef AssistantUndone = ({
  /// Steps that stayed, in part or whole, because the person edited since.
  int kept,

  /// Captured Items moved to Trash, as they were before.
  List<Item> trashed,
});

/// Keeps [step] where it outlives this run of the app. Runs in the
/// transaction that makes the change, so throwing takes the change back.
typedef AssistantRecordStep =
    Future<void> Function(AssistantProposal proposal, AssistantUndoStep step);

/// The change tools' behavior apart from the protocol and the review (ADR
/// 0023 §4–5, §7): reads and checks what an assistant asks for, applies what
/// the person accepted, and undoes it. Every write goes through the use cases
/// the UI calls, so completion, repeats, Project order, Today and reminders
/// follow the same rules.
final class AssistantChanges {
  AssistantChanges({
    required AppDatabase database,
    required ItemRepository items,
    required ProjectRepository projects,
    required ProjectSectionRepository sections,
    required ContextRepository contexts,
    required AreaRepository areas,
    required SaveItem saveItem,
    required CompleteItem completeItem,
    required UndoComplete undoComplete,
    required SetTodayFocus setTodayFocus,
    required CreateProject createProject,
    required DeleteItem deleteItem,
    required TrashItem trashItem,
    required AssistantLibrary library,
    required Clock clock,
    required bool Function() todayEnabled,
  }) : _database = database,
       _items = items,
       _projects = projects,
       _sections = sections,
       _contexts = contexts,
       _areas = areas,
       _saveItem = saveItem,
       _completeItem = completeItem,
       _undoComplete = undoComplete,
       _setTodayFocus = setTodayFocus,
       _createProject = createProject,
       _deleteItem = deleteItem,
       _trashItem = trashItem,
       _library = library,
       _clock = clock,
       _todayEnabled = todayEnabled;

  final AppDatabase _database;
  final ItemRepository _items;
  final ProjectRepository _projects;
  final ProjectSectionRepository _sections;
  final ContextRepository _contexts;
  final AreaRepository _areas;
  final SaveItem _saveItem;
  final CompleteItem _completeItem;
  final UndoComplete _undoComplete;
  final SetTodayFocus _setTodayFocus;
  final CreateProject _createProject;
  final DeleteItem _deleteItem;
  final TrashItem _trashItem;

  /// What the assistant may know of. The repositories see everything: use
  /// them only to write, and for the person's own Undo.
  final AssistantLibrary _library;
  final Clock _clock;
  final bool Function() _todayEnabled;

  late final _plans = ProjectPlanStore(
    database: _database,
    items: _items,
    projects: _projects,
    sections: _sections,
    saveItem: _saveItem,
    library: _library,
    clock: _clock,
    todayEnabled: _todayEnabled,
    deleteItem: _deleteItem,
    ids: _createProject.ids,
  );

  Future<AssistantChangeCall> readPlan(
    Map<String, Object?> args,
    AssistantClientKey key,
  ) async {
    final prepared = await _plans.read(args, key);
    const entries = [
      {'type': 'plan_project'},
    ];
    if (prepared.replay case final details?) {
      return AssistantChangeCall._(
        null,
        entries,
        {},
        [],
        replayDetails: details,
      );
    }
    return AssistantChangeCall._(
      assistantLine(prepared.plan!.reason, max: maxReason),
      entries,
      {},
      [AssistantPlanProposal(prepared)],
    );
  }

  // Flush any open drafts before comparing the reviewed snapshot, then
  // refresh editors after the transaction. A stable order avoids lock cycles.
  Future<void> _besideActions(
    Iterable<String> ids,
    BesideEditor editor,
    Future<void> Function() write,
  ) {
    final ordered = ids.toSet().toList()..sort();
    Future<void> visit(int i) =>
        i == ordered.length ? write() : editor(ordered[i], () => visit(i + 1));
    return visit(0);
  }

  static const maxChanges = 50;
  static const maxActions = 20;
  static const maxReason = 300;
  static const maxTitle = 500;
  static const maxText = 20000;

  static const noLongerWanted = AssistantChangeOutcome.declined(
    'This app may no longer change items, or cancelled the call.',
  );

  // ---------- Reading and checking a call ----------

  /// Reads a `change_items` call. Each bad change gets its own message; the
  /// rest can still go to the person. Changes to one Item are checked in
  /// order, so `move_to_next` then `add_to_today` works for an Inbox item.
  Future<AssistantChangeCall> readItemChanges(Map<String, Object?> args) =>
      _library.read((sight) => _readItemChanges(args, sight));

  Future<AssistantChangeCall> _readItemChanges(
    Map<String, Object?> args,
    AssistantSight sight,
  ) async {
    final changes = args['changes'];
    if (changes is! List || changes.isEmpty) {
      throw const AssistantToolException(
        'changes must be a list with at least one change.',
      );
    }
    if (changes.length > maxChanges) {
      throw const AssistantToolException(
        'At most $maxChanges changes per call.',
      );
    }
    final reason = _reason(args['reason']);
    if (reason == null) {
      throw const AssistantToolException(
        'reason is required: tell the person why, in a sentence.',
      );
    }
    final contexts = {for (final c in sight.contexts.values) c.id: c.name};
    final projects = sight.projects;
    final entries = <Map<String, Object?>>[];
    final invalid = <int, String>{};
    final proposals = <AssistantProposal>[];
    // Each Item as stored, as the changes so far would leave it, and which
    // change sets each field.
    final stored = <String, Item?>{};
    final projected = <String, Item>{};
    final setBy = <(String, AssistantItemField), int>{};
    final now = _clock.now();
    for (final (index, raw) in changes.indexed) {
      final map = raw is Map ? raw.cast<Object?, Object?>() : const {};
      final (type, id) = (map['type'], map['id']);
      entries.add({
        if (type is String) 'type': type,
        if (id is String) 'id': id,
      });
      try {
        final change = _readChange(map, contexts, projects);
        // Before the Item is looked up: the answer must not depend on it.
        if (change.kind == AssistantChangeKind.setNotes &&
            !sight.includeNotes) {
          throw const AssistantToolException(_notesOff);
        }
        final itemId = change.itemId;
        if (!stored.containsKey(itemId)) {
          stored[itemId] = await sight.itemToChange(itemId);
        }
        final before = stored[itemId];
        if (before == null) {
          throw AssistantToolException('No item with id $itemId.');
        }
        for (final field in change.fields) {
          final earlier = setBy[(itemId, field)];
          if (earlier != null) {
            throw AssistantToolException(
              'changes[$earlier] already changes the ${field.label} of this '
              'item.',
            );
          }
        }
        final current = projected[itemId] ?? before;
        final problem = _problem(change, current, now);
        if (problem != null) throw AssistantToolException(problem);
        final after = change.applyTo(
          current,
          now: now,
        );
        projected[itemId] = after;
        for (final field in change.fields) {
          setBy[(itemId, field)] = index;
        }
        String? name(Item item) => switch (change.kind) {
          AssistantChangeKind.setContext => contexts[item.contextId],
          AssistantChangeKind.setProject => projects[item.projectId]?.title,
          _ => null,
        };
        proposals.add(
          AssistantItemProposal(
            index,
            change: change,
            before: before,
            after: after,
            fromName: name(before),
            toName: name(after),
          ),
        );
      } on AssistantToolException catch (e) {
        invalid[index] = e.message;
      }
    }
    return AssistantChangeCall._(reason, entries, invalid, proposals);
  }

  /// Reads a `create_project` call for the assistant named [clientName].
  Future<AssistantChangeCall> readProject(
    Map<String, Object?> args, {
    required String clientName,
  }) => _library.read((sight) async => _readProject(args, clientName, sight));

  AssistantChangeCall _readProject(
    Map<String, Object?> args,
    String clientName,
    AssistantSight sight,
  ) {
    final actions = args['actions'];
    if (actions is! List?) {
      throw const AssistantToolException('actions must be a list of titles.');
    }
    if ((actions?.length ?? 0) > maxActions) {
      throw const AssistantToolException(
        'At most $maxActions actions per project.',
      );
    }
    final areas = {for (final a in sight.areas.values) a.id: a.name};
    final area = args['area'];
    final areaId = area == null
        ? null
        : _resolve('area', _string(area, 'area'), areas, _nameKey);
    return AssistantChangeCall._(
      _reason(args['reason']),
      [
        {'type': 'create_project'},
      ],
      const {},
      [
        AssistantProjectProposal(
          0,
          title: _title(args['title'], 'title'),
          outcome: args['outcome'] == null
              ? null
              : _text(args['outcome'], 'outcome'),
          areaId: areaId,
          areaName: areas[areaId],
          actions: [
            for (final a in actions ?? const []) _title(a, 'Each action'),
          ],
          addedBy: clientName,
        ),
      ],
    );
  }

  AssistantItemChange _readChange(
    Map<Object?, Object?> map,
    Map<String, String> contexts,
    Map<String, Project> projects,
  ) {
    final type = map['type'];
    final kind = AssistantChangeKind.values
        .where((k) => k.wireName == type)
        .firstOrNull;
    if (kind == null) {
      throw AssistantToolException(
        'type must be one of '
        '${[for (final k in AssistantChangeKind.values) k.wireName].join(', ')}.',
      );
    }
    final id = _string(map['id'], 'id');

    /// A value the change needs; null is how the assistant clears it.
    Object? needed(String name) => map.containsKey(name)
        ? map[name]
        : throw AssistantToolException(
            '$name is required. Use null to clear it.',
          );

    SetTo<AssistantDate>? date(String name) {
      if (!map.containsKey(name)) return null;
      final value = map[name];
      if (value == null) return const SetTo(null);
      final parsed = AssistantDate.tryParse(_string(value, name));
      if (parsed == null) {
        throw AssistantToolException(
          '$name is not a valid date. Use 2026-12-31 or 2026-12-31T15:00, or '
          'null to clear it.',
        );
      }
      return SetTo(parsed);
    }

    switch (kind) {
      case AssistantChangeKind.complete ||
          AssistantChangeKind.moveToSomeday ||
          AssistantChangeKind.moveToNext ||
          AssistantChangeKind.addToToday ||
          AssistantChangeKind.removeFromToday:
        return AssistantItemChange(kind, id);
      case AssistantChangeKind.setContext:
        final value = needed('context');
        return AssistantItemChange(
          kind,
          id,
          targetId: value == null
              ? null
              : _resolve(
                  'context',
                  _string(value, 'context'),
                  contexts,
                  normalizeContextName,
                ),
        );
      case AssistantChangeKind.setProject:
        final value = needed('project');
        if (value == null) return AssistantItemChange(kind, id);
        final wanted = _string(value, 'project');
        // As in the app's project picker, only active Projects take Items.
        final open = {
          for (final p in projects.values)
            if (p.status == ProjectStatus.active) p.id: p.title,
        };
        if (!open.containsKey(wanted) && projects.containsKey(wanted)) {
          throw const AssistantToolException(_projectInactive);
        }
        return AssistantItemChange(
          kind,
          id,
          targetId: _resolve('active project', wanted, open, _nameKey),
        );
      case AssistantChangeKind.setDates:
        final (due, defer) = (date('due'), date('defer'));
        if (due == null && defer == null) {
          throw const AssistantToolException(
            'Give due, defer or both. A date left out stays as it is; null '
            'clears it.',
          );
        }
        return AssistantItemChange(kind, id, due: due, defer: defer);
      case AssistantChangeKind.rename:
        return AssistantItemChange(
          kind,
          id,
          text: _title(map['title'], 'title'),
        );
      case AssistantChangeKind.setNotes:
        final value = needed('notes');
        return AssistantItemChange(
          kind,
          id,
          text: value == null ? null : _text(value, 'notes'),
        );
    }
  }

  static const _projectInactive = 'This project is not active.';
  static const _notesOff =
      'The person does not share notes with assistants, so notes cannot be '
      'replaced.';
  static const _itemGone = 'This item was deleted meanwhile.';

  String? _problem(AssistantItemChange change, Item item, DateTime now) =>
      change.problemWith(
        item,
        now: now,
        todayEnabled: _todayEnabled(),
      );

  static String _nameKey(String name) => name.trim().toLowerCase();

  /// The id [idOrName] stands for. A name shared by several is refused: the
  /// change must go where the assistant meant.
  static String _resolve(
    String kind,
    String idOrName,
    Map<String, String> byId,
    String Function(String) key,
  ) {
    if (byId.containsKey(idOrName)) return idOrName;
    final wanted = key(idOrName);
    final ids = [
      for (final MapEntry(key: id, value: name) in byId.entries)
        if (key(name) == wanted) id,
    ];
    return switch (ids) {
      [final id] => id,
      [] => throw AssistantToolException('No $kind "$idOrName".'),
      _ => throw AssistantToolException(
        'More than one $kind is named "$idOrName". Use its id.',
      ),
    };
  }

  static String _string(Object? value, String name) {
    if (value is String && value.trim().isNotEmpty) return value.trim();
    throw AssistantToolException('$name must be text, and not empty.');
  }

  static String _title(Object? value, String name) {
    final title = assistantLine(_string(value, name));
    if (title.isEmpty) {
      throw AssistantToolException('$name must be text, and not empty.');
    }
    if (title.length > maxTitle) {
      throw AssistantToolException(
        '$name is longer than $maxTitle characters.',
      );
    }
    return title;
  }

  static String _text(Object? value, String name) {
    final text = assistantText(
      _string(value, name).replaceAll(RegExp(r'\r\n?'), '\n'),
    ).trim();
    if (text.isEmpty) {
      throw AssistantToolException('$name must be text, and not empty.');
    }
    if (text.length > maxText) {
      throw AssistantToolException('$name is longer than $maxText characters.');
    }
    return text;
  }

  static String? _reason(Object? value) {
    final line = value is String ? assistantLine(value, max: maxReason) : '';
    return line.isEmpty ? null : line;
  }

  // ---------- Applying ----------

  /// Applies [accepted] in order. Each is checked again first: one whose Item
  /// was completed, trashed, hidden or edited in the same field since the
  /// assistant asked is skipped, as is one that fails to save, or whose
  /// [record] does. Stops once [proceed] says no.
  Future<AssistantApplied> apply(
    List<AssistantProposal> accepted, {
    BesideEditor besideEditor = noEditor,
    AssistantRecordStep? record,
    bool Function()? proceed,
  }) async {
    final outcomes = <AssistantProposal, AssistantChangeOutcome>{};
    final steps = <(AssistantProposal, AssistantUndoStep)>[];
    // Fields these changes wrote, so a later one that finds a new value there
    // does not take it for the person's edit.
    final written = <(String, AssistantItemField), Item>{};
    for (final proposal in accepted) {
      if (proceed != null && !proceed()) {
        outcomes[proposal] = noLongerWanted;
        continue;
      }
      Future<void> keep(AssistantUndoStep step) async =>
          record?.call(proposal, step);
      try {
        switch (proposal) {
          case AssistantItemProposal():
            await besideEditor(proposal.change.itemId, () async {
              final (:outcome, :step) = await _applyToItem(
                proposal,
                written,
                keep,
              );
              outcomes[proposal] = outcome;
              if (step != null) steps.add((proposal, step));
            });
          case AssistantPlanProposal():
            final plan = proposal.plan;
            final created = plan.additions.map((item) => item.id).toSet();
            await _besideActions(
              plan.actions
                  .map((item) => item.id)
                  .where((id) => !created.contains(id)),
              besideEditor,
              () async {
                try {
                  final (:details, :step) = await _plans.apply(
                    proposal.prepared,
                    keep,
                  );
                  outcomes[proposal] = AssistantChangeOutcome(
                    AssistantChangeResult.applied,
                    null,
                    details,
                  );
                  if (step != null) steps.add((proposal, step));
                } on AssistantToolException catch (e) {
                  outcomes[proposal] = _skipped(e.message);
                }
              },
            );
          case AssistantProjectProposal():
            final (:outcome, :step) = await _applyProject(proposal, keep);
            outcomes[proposal] = outcome;
            if (step != null) steps.add((proposal, step));
        }
      } catch (e, s) {
        debugPrint('[assistant] change FAILED: $e\n$s');
      }
      outcomes[proposal] ??= const AssistantChangeOutcome(
        AssistantChangeResult.skipped,
        'Trayzero could not save this change.',
      );
    }
    return AssistantApplied(
      outcomes,
      steps,
      (besideEditor) async => (await undo([
        for (final (_, step) in steps) step,
      ], besideEditor: besideEditor)).kept,
    );
  }

  Future<({AssistantChangeOutcome outcome, AssistantUndoStep? step})>
  _applyToItem(
    AssistantItemProposal proposal,
    Map<(String, AssistantItemField), Item> written,
    Future<void> Function(AssistantUndoStep step) keep,
  ) async {
    final change = proposal.change;
    final id = change.itemId;
    // Reminders wait until the change is committed. Best effort: the change is
    // saved, and the launch re-arm heals a missed one.
    Future<void> Function()? reminders;
    final result = await _database.transaction(() async {
      final current = await _items.getById(id);
      // First, so nothing more is said about what the person has hidden.
      final problem =
          await _outOfSight(change, current) ??
          _movedOn(proposal, current, written) ??
          await _goneTarget(change);
      if (problem != null) return (outcome: _skipped(problem), step: null);
      final AssistantUndoStep step;
      String? nextOccurrence;
      if (change.kind == AssistantChangeKind.complete) {
        final completion = await _completeItem.write(id);
        if (completion == null) {
          return (
            outcome: _skipped('This item was completed meanwhile.'),
            step: null,
          );
        }
        reminders = () => _completeItem.reconcileReminders(completion);
        nextOccurrence = completion.successor?.id;
        final after = (await _items.getById(id))!;
        step = AssistantCompletionStep(
          id,
          completedAt: after.completedAt!,
          successorId: nextOccurrence,
          successorHash: nextOccurrence == null
              ? null
              : await _itemHash(nextOccurrence),
        );
        await keep(step);
        written[(id, AssistantItemField.list)] = after;
      } else {
        if (change.fields.contains(AssistantItemField.today)) {
          await _setTodayFocus.call([
            current!,
          ], focused: change.kind == AssistantChangeKind.addToToday);
        } else {
          await _saveItem.write(_applied(change, current!));
        }
        // Read back: SQLite keeps whole seconds, and the write may have
        // changed more (a move to Someday drops Today focus).
        final after = (await _items.getById(id))!;
        reminders = () => _reconcile(current, after);
        final fields = AssistantFieldStep(current, after);
        await keep(step = fields);
        for (final field in fields.changed) {
          written[(id, field)] = after;
        }
      }
      return (
        outcome: AssistantChangeOutcome(AssistantChangeResult.applied, null, {
          'nextOccurrenceId': ?nextOccurrence,
        }),
        step: step,
      );
    });
    try {
      await reminders?.call();
    } catch (e) {
      debugPrint('[assistant] reminders FAILED: $e');
    }
    return result;
  }

  static AssistantChangeOutcome _skipped(String reason) =>
      AssistantChangeOutcome(AssistantChangeResult.skipped, reason);

  Item _applied(AssistantItemChange change, Item item) => change.applyTo(
    item,
    now: _clock.now(),
  );

  /// Why [proposal] no longer fits [current], or null when it does.
  String? _movedOn(
    AssistantItemProposal proposal,
    Item? current,
    Map<(String, AssistantItemField), Item> written,
  ) {
    final change = proposal.change;
    if (current == null) return _itemGone;
    // Says "completed" or "in Trash" before the plainer reasons below.
    final problem = _problem(change, current, _clock.now());
    if (problem != null) return problem;
    for (final field in change.fields) {
      final expected = written[(change.itemId, field)] ?? proposal.before;
      if (!field.same(expected, current)) {
        return 'The ${field.label} of this item was changed in Trayzero '
            'meanwhile.';
      }
    }
    // The person accepted what the review showed. Declining an earlier change
    // of the same call can make this one mean something else: a due day on an
    // Item that stayed on the Calendar is all day.
    final exact = switch (change.kind) {
      AssistantChangeKind.complete ||
      AssistantChangeKind.addToToday ||
      AssistantChangeKind.removeFromToday => true,
      _ => change.fields.every(
        (f) => f.same(proposal.after, _applied(change, current)),
      ),
    };
    return exact ? null : 'This change no longer fits the item.';
  }

  /// The person may have hidden the Item's Area, or the notes, since the
  /// assistant asked (ADR 0023 §6).
  Future<String?> _outOfSight(AssistantItemChange change, Item? item) async {
    final (:visibility, :includeNotes) = await _library.check();
    if (item == null || !visibility.seesItem(item)) return _itemGone;
    return change.kind == AssistantChangeKind.setNotes && !includeNotes
        ? _notesOff
        : null;
  }

  /// The context or Project to move to may have gone, or been hidden, while
  /// the review waited.
  Future<String?> _goneTarget(AssistantItemChange change) async {
    final target = change.targetId;
    if (target == null) return null;
    if (change.kind == AssistantChangeKind.setContext) {
      final exists = (await _contexts.all()).any((c) => c.id == target);
      return exists ? null : 'This context no longer exists.';
    }
    final project = await _projects.getById(target);
    if (project == null ||
        !(await _library.check()).visibility.seesProject(project)) {
      return 'This project no longer exists.';
    }
    return project.status == ProjectStatus.active ? null : _projectInactive;
  }

  Future<({AssistantChangeOutcome outcome, AssistantUndoStep? step})>
  _applyProject(
    AssistantProjectProposal proposal,
    Future<void> Function(AssistantUndoStep step) keep,
  ) => _database.transaction(() async {
    final areaId = proposal.areaId;
    if (areaId != null) {
      final area = await _areas.getById(areaId);
      if (area == null || !(await _library.check()).visibility.seesArea(area)) {
        return (outcome: _skipped('This area no longer exists.'), step: null);
      }
    }
    final (:project, :actions) = await _createProject(
      title: proposal.title,
      outcome: proposal.outcome,
      areaId: areaId,
      actions: proposal.actions,
      addedBy: proposal.addedBy,
    );
    final ids = [for (final a in actions) a.id];
    final hashes = await importRowHashes(_database, {
      ImportRowGroup.projects: [project.id],
      ImportRowGroup.items: ids,
    });
    final step = AssistantProjectStep(
      project.id,
      projectHash: hashes[ImportRowGroup.projects]![project.id]!,
      actionHashes: hashes[ImportRowGroup.items]!,
    );
    await keep(step);
    return (
      outcome: AssistantChangeOutcome(AssistantChangeResult.applied, null, {
        'projectId': project.id,
        'actionIds': ids,
      }),
      step: step,
    );
  });

  /// Best effort: the change is saved, and the launch re-arm heals a missed
  /// reminder.
  Future<void> _reconcile(Item before, Item after) async {
    if (!reminderInputsChanged(before, after)) return;
    try {
      await _saveItem.reconcileReminders(after);
    } catch (e) {
      debugPrint('[assistant] reminders FAILED: $e');
    }
  }

  // ---------- Undo ----------

  /// Puts back [steps], newest first. Anything the person edited since is
  /// left as it is.
  Future<AssistantUndone> undo(
    List<AssistantUndoStep> steps, {
    BesideEditor besideEditor = noEditor,
  }) async {
    var kept = 0;
    final trashed = <Item>[];
    for (final step in steps.reversed) {
      var restored = false;
      try {
        switch (step) {
          case AssistantFieldStep():
            await besideEditor(step.after.id, () async {
              restored = await _undoFields(step);
            });
          case AssistantCompletionStep(:final successorId):
            Future<void> reopen() async =>
                restored = await _undoCompletion(step);
            // An editor open on the next occurrence saves its draft first,
            // which then counts as an edit.
            await besideEditor(
              step.itemId,
              () => successorId == null
                  ? reopen()
                  : besideEditor(successorId, reopen),
            );
          case AssistantPlanStep():
            await _besideActions(step.actionIds, besideEditor, () async {
              restored = await _plans.undo(step);
            });
          case AssistantProjectStep():
            restored = await _undoProject(step, besideEditor);
          case AssistantCaptureStep():
            // One step holds the whole capture; count its Items.
            kept += await _undoCapture(step, besideEditor, trashed);
            restored = true;
        }
      } catch (e, s) {
        debugPrint('[assistant] undo FAILED: $e\n$s');
      }
      if (!restored) kept++;
    }
    return (kept: kept, trashed: trashed);
  }

  /// What undoing the capture of [ids] takes. Call it in the transaction that
  /// captures them.
  Future<AssistantCaptureStep> captureStep(List<String> ids) async =>
      AssistantCaptureStep(await _captureHashes(ids));

  /// Moves the captured Items to Trash, except those the person has worked on.
  /// Returns how many stayed.
  Future<int> _undoCapture(
    AssistantCaptureStep step,
    BesideEditor besideEditor,
    List<Item> trashed,
  ) async {
    var kept = 0;
    for (final MapEntry(key: id, value: captured) in step.itemHashes.entries) {
      var stays = true;
      try {
        await besideEditor(id, () async {
          final hash = (await _captureHashes([id]))[id];
          if (hash == null) {
            stays = false; // Already deleted.
          } else if (hash == captured) {
            final item = await _trashItem(id);
            if (item != null) trashed.add(item);
            stays = false;
          } else {
            final item = await _items.getById(id);
            stays = item?.status != ItemStatus.trashed;
          }
        });
      } catch (e, s) {
        debugPrint('[assistant] undo FAILED: $e\n$s');
      }
      if (stays) kept++;
    }
    return kept;
  }

  /// Without the time of the last edit and the place in the Inbox: an Item
  /// taken back out of Trash, or dragged, is still as it was captured.
  Future<Map<String, String>> _captureHashes(List<String> ids) async =>
      (await importRowHashes(
        _database,
        {ImportRowGroup.items: ids},
        ignoring: const {'updated_at', 'sort_order'},
      ))[ImportRowGroup.items]!;

  /// Puts back each field the step changed that still has the value it left.
  /// False when some had to stay.
  Future<bool> _undoFields(AssistantFieldStep step) async {
    final AssistantFieldStep(:before, :after) = step;
    final id = after.id;
    final result = await _database.transaction(() async {
      final current = await _items.getById(id);
      if (current == null || current.status == ItemStatus.trashed) return null;
      final fields = {
        for (final f in step.changed)
          if (f.same(current, after)) f,
      };
      if (fields.contains(AssistantItemField.context) &&
          before.contextId != null &&
          !(await _contexts.all()).any((c) => c.id == before.contextId)) {
        fields.remove(AssistantItemField.context);
      }
      final projectId = before.projectId;
      if (fields.contains(AssistantItemField.project) &&
          projectId != null &&
          await _projects.getById(projectId) == null) {
        fields.remove(AssistantItemField.project);
      }
      // Back on the Calendar needs a date (the person may have cleared it).
      if (before.status == ItemStatus.calendar &&
          current.dueAt == null &&
          !(fields.contains(AssistantItemField.due) && before.dueAt != null)) {
        fields.remove(AssistantItemField.list);
      }
      final saved = {...fields}..remove(AssistantItemField.today);
      if (saved.isNotEmpty) {
        await _saveItem.write(
          saved.fold(current, (item, f) => f.copy(item, from: before)),
        );
        // Saving puts an Item that enters a Project at the end of its order.
        // Undo returns it to its place: in a sequential Project the order
        // decides which step is next.
        final rejoined = saved.contains(AssistantItemField.project);
        if (projectId != null &&
            (rejoined ||
                (before.projectSortOrder != after.projectSortOrder &&
                    current.projectId == projectId &&
                    current.projectSortOrder == after.projectSortOrder))) {
          await _items.reorderProjectActions([
            (id: id, order: before.projectSortOrder),
          ], _clock.now());
        }
      }
      if (fields.contains(AssistantItemField.today)) {
        await _setTodayFocus.restore({id: before.focusedAt});
      }
      return (
        current: current,
        restored: (await _items.getById(id))!,
        // A field that is back already needs nothing more.
        whole: step.changed.every(
          (f) => fields.contains(f) || f.same(current, before),
        ),
      );
    });
    if (result == null) return false;
    await _reconcile(result.current, result.restored);
    return result.whole;
  }

  /// Reopens the Item and removes the occurrence completing it created. Both
  /// stay when the person has reopened or completed it again themselves, or
  /// has worked on the next occurrence.
  Future<bool> _undoCompletion(AssistantCompletionStep step) async {
    final id = step.itemId;
    final current = await _items.getById(id);
    if (current == null ||
        current.status != ItemStatus.done ||
        current.completedAt != step.completedAt) {
      return false;
    }
    var successor = step.successorId;
    if (successor != null) {
      final hash = await _itemHash(successor);
      if (hash == null) {
        successor = null; // Already deleted.
      } else if (hash != step.successorHash) {
        return false;
      }
    }
    await _undoComplete(id, spawnedRecurrenceId: successor);
    return true;
  }

  /// Removes the Project and its actions, except those used since.
  Future<bool> _undoProject(
    AssistantProjectStep step,
    BesideEditor besideEditor,
  ) async {
    final projectId = step.projectId;
    for (final MapEntry(key: id, value: created) in step.actionHashes.entries) {
      await besideEditor(id, () async {
        if (await _itemHash(id) == created) await _deleteItem(id);
      });
    }
    final hash = (await importRowHashes(_database, {
      ImportRowGroup.projects: [projectId],
    }))[ImportRowGroup.projects]![projectId];
    if (hash == null) return true; // Already deleted.
    if (hash != step.projectHash ||
        await _items.anyReferencing(projectId: projectId) ||
        (await _sections.getForProject(projectId)).isNotEmpty) {
      return false;
    }
    await _projects.delete(projectId);
    return true;
  }

  /// A digest of the Item with its tags and attachments; null when it is gone.
  Future<String?> _itemHash(String id) async =>
      (await importRowHashes(_database, {
        ImportRowGroup.items: [id],
      }))[ImportRowGroup.items]![id];
}
