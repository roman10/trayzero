import 'dart:convert';

import '../../core/clock.dart';
import '../../core/id_generator.dart';
import '../../data/db/database.dart';
import '../../data/repositories/import_history.dart';
import '../../data/repositories/item_repository.dart';
import '../../data/repositories/project_repository.dart';
import '../../data/repositories/project_section_repository.dart';
import '../../domain/assistant/assistant_client.dart';
import '../../domain/assistant/assistant_undo.dart';
import '../../domain/entities/entities.dart';
import '../add_project_next_action.dart';
import '../delete_item.dart';
import '../save_item.dart';
import 'assistant_library.dart';
import 'assistant_tools.dart' show AssistantToolException;
import 'project_plan.dart';

/// A plan waiting for review, or the receipt of a previously committed call.
final class PreparedPlan {
  const PreparedPlan._(this._key, this._receipt, {this.plan, this.replay});

  final AssistantClientKey _key;
  final String _receipt;
  final ProjectPlan? plan;
  final Map<String, Object?>? replay;
}

/// Keeps the person's acceptance, the plan's effect, Undo, and the replay
/// receipt together. Even a second call already in review must recheck the
/// receipt inside the transaction before writing.
final class ProjectPlanStore {
  ProjectPlanStore({
    required this.database,
    required this.items,
    required this.projects,
    required this.sections,
    required this.saveItem,
    required this.library,
    required this.clock,
    required this.todayEnabled,
    required this.deleteItem,
    required this.ids,
  });

  final AppDatabase database;
  final ItemRepository items;
  final ProjectRepository projects;
  final ProjectSectionRepository sections;
  final SaveItem saveItem;
  final AssistantLibrary library;
  final Clock clock;
  final bool Function() todayEnabled;
  final DeleteItem deleteItem;
  final IdGenerator ids;

  static const _stale = AssistantToolException(
    'The project changed. Read it again before proposing another plan.',
  );
  static const _unavailable = AssistantToolException(
    'This plan is no longer available. Read the project again.',
  );

  Future<PreparedPlan> read(
    Map<String, Object?> args,
    AssistantClientKey key,
  ) => library.read((sight) => _prepare(sight, args, key));

  Future<PreparedPlan> _prepare(
    AssistantSight sight,
    Map<String, Object?> args,
    AssistantClientKey key, {
    ProjectPlan? reviewed,
  }) async {
    final id = args['projectId'];
    final request = args['requestId'];
    if (id is! String || request is! String || request.trim().isEmpty) {
      throw const AssistantToolException('Provide projectId and requestId.');
    }
    final project = sight.projects[id.trim()];
    if (project == null || project.status != ProjectStatus.active) {
      throw const AssistantToolException('Choose an active project.');
    }

    final receipt =
        'plan:v1:${ProjectPlan.hashPayload({'client': key.value, 'project': project.id, 'request': request.trim()})}';
    final saved = await (database.select(
      database.assistantSettings,
    )..where((t) => t.name.equals(receipt))).getSingleOrNull();
    final visible = await sight.sections(project.id);
    if (saved != null) {
      final data = jsonDecode(saved.value) as Map<String, Object?>;
      if (data['undone'] == true) throw _unavailable;
      if (data['hash'] != ProjectPlan.hashPayload(args)) {
        throw const AssistantToolException(
          'This requestId was already used for a different plan.',
        );
      }
      // Even opaque ids from an old receipt may no longer be shared.
      final sectionIds = visible.map((s) => s.id).toSet();
      if (!sectionIds.containsAll(data['sectionIds']! as List)) {
        throw _unavailable;
      }
      for (final a in (data['actions']! as List).cast<Map>()) {
        final action = await sight.item(a['id'] as String);
        if (action?.projectId != project.id ||
            (a['sectionId'] != null && !sectionIds.contains(a['sectionId']))) {
          throw _unavailable;
        }
      }
      data.remove('hash');
      return PreparedPlan._(
        key,
        receipt,
        replay: {...data, 'requestId': request.trim(), 'replayed': true},
      );
    }

    final before = await sight.ofProject(project.id);
    final generated = reviewed?.generatedIds.iterator;
    String nextId() {
      if (generated == null) return ids.newId();
      if (!generated.moveNext()) throw _stale;
      return generated.current;
    }

    final plan = ProjectPlan.simulate(
      args: args,
      project: project,
      sections: visible,
      items: before,
      now: clock.now(),
      todayEnabled: todayEnabled(),
      addedBy: key.displayName,
      newId: nextId,
    );
    // A partial project cannot safely be rewritten. Base this decision on
    // the person's settings, never on whether a guessed hidden id exists.
    final visibility = (await library.check()).visibility;
    if (visibility.limited &&
        (plan.structural ||
            project.phased ||
            plan.additions.any((item) => !visibility.seesItem(item)))) {
      throw const AssistantToolException(
        'While Areas are hidden, only append to a visible parallel or sequential project.',
      );
    }
    if (reviewed != null &&
        (reviewed.fingerprint != plan.fingerprint ||
            reviewed.payloadHash != plan.payloadHash)) {
      throw _stale;
    }
    return PreparedPlan._(key, receipt, plan: plan);
  }

  Future<({Map<String, Object?> details, AssistantPlanStep? step})> apply(
    PreparedPlan prepared,
    Future<void> Function(AssistantUndoStep) keep,
  ) => library.read((sight) async {
    final approved = prepared.plan!;
    final checked = await _prepare(
      sight,
      approved.args,
      prepared._key,
      reviewed: approved,
    );
    if (checked.replay case final replay?) return (details: replay, step: null);
    final plan = checked.plan!;
    final projectId = plan.project.id;
    final now = clock.now();
    final oldMode = plan.mode == plan.project.mode ? null : plan.project.mode;
    if (oldMode != null) await projects.setMode(projectId, plan.mode, now);

    final oldSections = <Section>[];
    final newSections = <String>[];
    if (plan.structural) {
      final existing = {for (final s in plan.originalSections) s.id: s};
      for (final s in plan.sections) {
        final prior = existing[s.id];
        if (prior == null) {
          await sections.create(projectId, s.title, id: s.id);
          newSections.add(s.id);
        } else if (prior.title != s.title ||
            prior.sortOrder != s.sortOrder ||
            prior.oneAtATime != s.oneAtATime) {
          oldSections.add(prior);
        } else {
          continue;
        }
        await sections.upsertAll([s]);
      }
    }

    final additions = plan.additions.map((a) => a.id).toSet();
    final add = AddProjectNextAction(
      projects: projects,
      saveItem: saveItem,
      clock: clock,
      ids: ids,
    );
    final oldPlaces = <String, ({int order, String? sectionId})>{};
    // Include completed rows when appending, exactly like SaveItem. Restore
    // the listed order across interleaved additions and moves in one batch.
    final first = await items.nextProjectOrder(projectId);
    for (final a in plan.actions) {
      if (additions.contains(a.id)) {
        if (await items.getById(a.id) != null) throw _stale;
        await add(
          projectId,
          a.title,
          sectionId: a.sectionId,
          notes: a.notes,
          addedBy: prepared._key.displayName,
          reservedId: a.id,
        );
      } else {
        final item = await sight.item(a.id);
        if (item == null || item.projectId != projectId) throw _stale;
        oldPlaces[item.id] = (
          order: item.projectSortOrder,
          sectionId: item.sectionId,
        );
      }
    }
    if (oldPlaces.isNotEmpty) {
      await items.reorderProjectActions(
        [
          for (final (i, a) in plan.actions.indexed)
            (id: a.id, order: first + i),
        ],
        now,
        sectionIds: {for (final a in plan.actions) a.id: a.sectionId},
      );
    }
    final step = AssistantPlanStep(
      projectId: projectId,
      receipt: checked._receipt,
      guard: await _guard(
        projectId,
        plan.actions.map((a) => a.id).toList(),
        newSections,
        appendOnly: !plan.structural,
      ),
      oldMode: oldMode,
      oldSections: oldSections,
      newSections: newSections,
      newActions: additions.toList(),
      oldPlaces: oldPlaces,
    );
    await keep(step);
    final details = {
      'projectId': projectId,
      'mode': plan.mode.name,
      'sectionIds': newSections,
      'actionIds': step.newActions,
      'actions': [
        for (final a in plan.actions)
          {
            'id': a.id,
            'sectionId': a.sectionId,
            'created': additions.contains(a.id),
          },
      ],
    };
    // Device-local idempotency keys outlive the activity log. Never persist
    // the client-supplied key, prose, action titles or notes in the receipt.
    await database
        .into(database.assistantSettings)
        .insert(
          AssistantSettingRow(
            name: checked._receipt,
            value: jsonEncode({...details, 'hash': plan.payloadHash}),
          ),
        );
    return (details: {...details, 'requestId': plan.requestId}, step: step);
  });

  // Keep existing unprefixed receipts on the original full-project guard.
  static const _appendGuard = 'append:v1:';

  /// Appending only creates items. Their row hashes include placement, labels
  /// and attachments. Structural edits also depend on the project's order and
  /// every member of a section Undo would delete.
  Future<String> _guard(
    String projectId,
    List<String> actionIds,
    List<String> newSections, {
    required bool appendOnly,
  }) async {
    if (appendOnly) {
      final hashes = await importRowHashes(database, {
        ImportRowGroup.items: actionIds,
      });
      return _appendGuard +
          ProjectPlan.hashPayload({
            'project': projectId,
            'items': hashes[ImportRowGroup.items],
          });
    }
    final hashes = await importRowHashes(database, {
      ImportRowGroup.projects: [projectId],
      ImportRowGroup.projectSections: [
        for (final s in await sections.getForProject(projectId)) s.id,
      ],
      ImportRowGroup.items: actionIds,
    });
    return ProjectPlan.hashPayload({
      for (final e in hashes.entries) e.key.name: e.value,
      'order': [
        for (final a in await items.getForProject(projectId))
          [a.id, a.sectionId, a.projectSortOrder],
      ],
      if (newSections.isNotEmpty)
        'members': {
          for (final place in await items.places(projectId: projectId))
            if (newSections.contains(place.sectionId))
              place.id: place.sectionId,
        },
    });
  }

  Future<bool> undo(AssistantPlanStep step) => database.transaction(() async {
    final appendOnly =
        step.guard.startsWith(_appendGuard) &&
        step.oldMode == null &&
        step.oldSections.isEmpty &&
        step.newSections.isEmpty &&
        step.oldPlaces.isEmpty;
    if (!step.receipt.startsWith('plan:v1:') ||
        await _guard(
              step.projectId,
              step.actionIds,
              step.newSections,
              appendOnly: appendOnly,
            ) !=
            step.guard) {
      return false;
    }
    for (final id in step.newActions) {
      await deleteItem(id);
    }
    final now = clock.now();
    await items.reorderProjectActions(
      [
        for (final e in step.oldPlaces.entries)
          (id: e.key, order: e.value.order),
      ],
      now,
      sectionIds: {
        for (final e in step.oldPlaces.entries) e.key: e.value.sectionId,
      },
    );
    for (final id in step.newSections) {
      await sections.delete(id);
    }
    await sections.upsertAll(step.oldSections);
    if (step.oldMode case final mode?) {
      await projects.setMode(step.projectId, mode, now);
    }
    await database
        .into(database.assistantSettings)
        .insertOnConflictUpdate(
          AssistantSettingRow(
            name: step.receipt,
            value: jsonEncode({'undone': true}),
          ),
        );
    return true;
  });
}
