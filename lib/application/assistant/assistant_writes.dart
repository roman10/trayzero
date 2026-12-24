import 'dart:async';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:synchronized/synchronized.dart';

import '../../core/clock.dart';
import '../../data/db/database.dart';
import '../../data/repositories/assistant_activity_repository.dart';
import '../../domain/assistant/assistant_activity.dart';
import '../../domain/assistant/assistant_client.dart';
import '../../domain/assistant/assistant_undo.dart';
import '../../domain/entities/entities.dart';
import 'assistant_activity_log.dart';
import 'assistant_changes.dart';
import 'assistant_reviews.dart';
import 'assistant_tools.dart';

/// Changes an app made without asking, for a quiet notice to the person.
typedef AssistantNotice = ({AssistantClientKey key, int entry, int applied});

/// What undoing an entry of the activity log did. [done] is false when it
/// could not be undone (any more), and nothing was changed.
typedef AssistantEntryUndone = ({bool done, int kept, List<Item> trashed});

/// Every write an assistant causes, and its Undo, goes through here, so each
/// leaves an entry in the activity log (ADR 0023 §5, §7).
///
/// What each entry's Undo needs is saved in the transaction that makes the
/// change. A change the person accepted is made even if that fails; one made
/// unattended, a capture included, is not.
final class AssistantWrites {
  AssistantWrites({
    required AppDatabase database,
    required AssistantActivityRepository activity,
    required AssistantActivityLog log,
    required AssistantChanges Function() changes,
    required Clock clock,
  }) : _database = database,
       _activity = activity,
       _log = log,
       _changes = changes,
       _clock = clock;

  final AppDatabase _database;
  final AssistantActivityRepository _activity;
  final AssistantActivityLog _log;

  /// Read for each use, so a write follows the current settings.
  final AssistantChanges Function() _changes;
  final Clock _clock;

  /// One at a time: an Undo never meets changes half made, or itself.
  final _writing = Lock();

  final _notices = StreamController<AssistantNotice>.broadcast();

  /// Changes made without asking, as they are made.
  Stream<AssistantNotice> get notices => _notices.stream;

  static const _noRecord =
      'Trayzero could not keep what it needs to undo this, so it did nothing.';

  // ---------- Capture ----------

  /// Captures [entries] for [key], all or none.
  Future<Map<String, Object?>> capture(
    AssistantClientKey key,
    AssistantTools tools,
    List<AssistantCapture> entries,
  ) => _writing.synchronized(() async {
    final result = await _database.transaction(
      () => tools.capture(
        entries,
        clientName: key.displayName,
        saved: (items) async {
          try {
            final entry = await _activity.add(
              key,
              'capture',
              at: _clock.now(),
              state: AssistantActivityState.applied,
              detail: AssistantActivityDetail(
                titles: _titles([for (final i in items) i.title]),
                count: items.length,
                applied: items.length,
              ),
            );
            await _activity.addStep(
              entry,
              await _changes().captureStep([for (final i in items) i.id]),
            );
          } catch (e, s) {
            debugPrint('[assistant] activity FAILED: $e\n$s');
            throw const AssistantToolException(_noRecord);
          }
        },
      ),
    );
    unawaited(_log.wrote());
    return result;
  });

  // ---------- Changes ----------

  /// Applies what the person [accepted] of [calls], which they answered
  /// together.
  Future<AssistantApplied> applyReviewed(
    List<AssistantReviewCall> calls,
    Set<AssistantProposal> accepted,
    BesideEditor besideEditor,
  ) => _writing.synchronized(() async {
    final entries = <AssistantReviewCall, int>{};
    for (final call in calls) {
      if (!call.proposals.any(accepted.contains)) continue;
      await _bestEffort(() async => entries[call] = await _begin(call));
    }
    final callOf = {
      for (final call in calls)
        for (final p in call.proposals) p: call,
    };
    final unrecorded = <AssistantUndoStep>{};
    final applied = await _changes().apply(
      [
        for (final call in calls)
          for (final p in call.proposals)
            if (accepted.contains(p)) p,
      ],
      besideEditor: besideEditor,
      record: (proposal, step) async {
        final entry = entries[callOf[proposal]];
        if (entry == null ||
            !await _bestEffort(() => _activity.addStep(entry, step))) {
          if (proposal is AssistantPlanProposal) {
            throw const AssistantToolException(_noRecord);
          }
          unrecorded.add(step);
        }
      },
    );
    for (final call in calls) {
      await _bestEffort(() async {
        final entry = entries[call];
        if (entry != null) {
          await _end(entry, call, applied.outcomes);
        } else if (!call.proposals.any(accepted.contains)) {
          await closed(call, AssistantActivityState.declined);
        }
      });
    }
    unawaited(_log.wrote());
    return AssistantApplied(applied.outcomes, applied.steps, (editor) async {
      // Newest first, as one Undo does.
      var kept = (await _changes().undo([
        for (final (_, step) in applied.steps)
          if (unrecorded.contains(step)) step,
      ], besideEditor: editor)).kept;
      for (final MapEntry(key: call, value: entry)
          in entries.entries.toList().reversed) {
        try {
          kept += (await undo(entry, besideEditor: editor)).kept;
        } catch (e) {
          debugPrint('[assistant] activity FAILED: $e');
          // What is in memory still serves.
          kept += (await _changes().undo([
            for (final (proposal, step) in applied.steps)
              if (callOf[proposal] == call && !unrecorded.contains(step)) step,
          ], besideEditor: editor)).kept;
        }
      }
      return kept;
    });
  });

  /// Applies [call] without asking, for an app the person chose not to be
  /// asked about. Stops once [proceed] says no.
  Future<AssistantOutcomes> applyUnattended(
    AssistantReviewCall call, {
    required BesideEditor besideEditor,
    required bool Function() proceed,
  }) => _writing.synchronized(() async {
    if (!proceed()) {
      return {
        for (final p in call.proposals) p: AssistantChanges.noLongerWanted,
      };
    }
    final int entry;
    try {
      entry = await _begin(call);
    } catch (e, s) {
      debugPrint('[assistant] activity FAILED: $e\n$s');
      throw const AssistantToolException(_noRecord);
    }
    final applied = await _changes().apply(
      call.proposals,
      besideEditor: besideEditor,
      record: (_, step) => _activity.addStep(entry, step),
      proceed: proceed,
    );
    await _bestEffort(() => _end(entry, call, applied.outcomes));
    unawaited(_log.wrote());
    final count = applied.count(AssistantChangeResult.applied);
    if (count > 0 && !_notices.isClosed) {
      _notices.add((key: call.key, entry: entry, applied: count));
    }
    return applied.outcomes;
  });

  Future<int> _begin(AssistantReviewCall call) => _activity.add(
    call.key,
    _toolOf(call),
    at: _clock.now(),
    // Already so before the first change: what is recorded can be undone,
    // also when the app stops halfway.
    state: AssistantActivityState.applied,
    detail: _detailOf(call),
  );

  Future<void> _end(
    int entry,
    AssistantReviewCall call,
    AssistantOutcomes outcomes,
  ) {
    int count(AssistantChangeResult result) =>
        call.proposals.where((p) => outcomes[p]?.result == result).length;
    final applied = count(AssistantChangeResult.applied);
    final skipped = count(AssistantChangeResult.skipped);
    return _activity.setState(
      entry,
      applied > 0
          ? AssistantActivityState.applied
          : AssistantActivityState.notApplied,
      _detailOf(call).copyWith(
        applied: applied,
        skipped: skipped,
        declined: call.proposals.length - applied - skipped,
      ),
    );
  }

  /// Logs a review that ended without the person accepting anything.
  Future<void> closed(AssistantReviewCall call, AssistantActivityState state) =>
      _bestEffort(
        () => _activity.add(
          call.key,
          _toolOf(call),
          at: _clock.now(),
          state: state,
          detail: _detailOf(call).copyWith(declined: call.proposals.length),
        ),
      );

  static String _toolOf(AssistantReviewCall call) =>
      call.proposals.first is AssistantPlanProposal
      ? 'plan_project'
      : call.proposals.first is AssistantProjectProposal
      ? 'create_project'
      : 'change_items';

  static AssistantActivityDetail _detailOf(AssistantReviewCall call) {
    final kinds = {
      for (final p in call.proposals)
        if (p is AssistantItemProposal) p.change.kind.wireName,
    };
    return AssistantActivityDetail(
      titles: _titles([
        for (final p in call.proposals)
          switch (p) {
            AssistantItemProposal(:final before) => before.title,
            AssistantPlanProposal(:final plan) => plan.project.title,
            AssistantProjectProposal(:final title) => title,
          },
      ]),
      count: call.proposals.length,
      kind: kinds.length == 1 ? kinds.single : null,
      reason: call.reason,
    );
  }

  static List<String> _titles(List<String> titles) => [
    for (final t in titles.toSet().take(AssistantActivityDetail.maxTitles))
      assistantLine(t, max: 200),
  ];

  Future<bool> _bestEffort(Future<void> Function() write) async {
    try {
      await write();
      return true;
    } catch (e) {
      debugPrint('[assistant] activity FAILED: $e');
      return false;
    }
  }

  // ---------- Undo ----------

  /// Undoes [entry] of the activity log, once.
  Future<AssistantEntryUndone> undo(
    int entry, {
    BesideEditor besideEditor = noEditor,
  }) => _writing.synchronized(() async {
    final activity = await _activity.get(entry);
    if (activity == null || !activity.canUndo) {
      return (done: false, kept: 0, trashed: const <Item>[]);
    }
    final steps = await _activity.steps(entry);
    final (:kept, :trashed) = await _changes().undo(
      steps,
      besideEditor: besideEditor,
    );
    await _activity.setState(
      entry,
      kept == 0
          ? AssistantActivityState.undone
          : AssistantActivityState.partlyUndone,
      activity.detail.copyWith(kept: kept),
    );
    // What was there before is not kept longer than needed. A capture's step
    // has none of it, and is used again when its Items leave Trash.
    if (trashed.isEmpty) await _activity.removeSteps(entry);
    return (done: true, kept: kept, trashed: trashed);
  });

  /// The person took the captured Items of [entry] back out of Trash.
  Future<void> restored(int entry) => _writing.synchronized(() async {
    final activity = await _activity.get(entry);
    if (activity == null) return;
    await _activity.setState(
      entry,
      AssistantActivityState.applied,
      activity.detail.copyWith(kept: 0),
    );
  });

  Future<void> dispose() => _notices.close();
}
