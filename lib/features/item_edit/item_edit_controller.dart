import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/complete_item.dart';
import '../../application/providers.dart';
import '../../application/save_item.dart';
import '../../data/repositories/item_repository.dart';
import '../../domain/entities/entities.dart';
import '../../domain/item_draft.dart';
import '../../domain/item_invariants.dart';

/// State container for the Item Edit screen.
///
/// Holds the loaded [Item] as `AsyncValue<Item>`. UI sections call
/// [updateDraft] to mutate the draft locally; [commit] flushes the draft
/// through the [SaveItem] use case so notification reconciliation happens
/// in one place. The Save button is removed; the screen calls [commit]
/// from text-field blur handlers and from immediate-select pickers.
class ItemEditController extends AutoDisposeFamilyAsyncNotifier<Item, String> {
  // The version the current draft was edited against.
  late Item _base;
  bool _dirty = false;
  int _revision = 0;
  Future<bool>? _pendingCommit;
  int _holds = 0;
  bool _gone = false;

  /// Whether the item was found deleted, so its draft can't be saved. It was
  /// dropped, and [commit] does nothing: leaving the editor must stay possible.
  bool get isDeleted => _gone;

  /// Told when [commit] finds the item deleted and drops the draft.
  void Function()? onDeleted;

  bool get hasUnsavedDraft => _dirty;

  /// Saves what the editor holds beside the Item itself: its checklist's
  /// text (ADR 0037). Runs with every [commit], so all that saves the draft
  /// before acting on the Item saves this too.
  Future<void> Function()? saveBeside;

  /// A save is being written (see [commit]).
  bool get isSaving => _pendingCommit != null;

  @override
  Future<Item> build(String id) async {
    final item = await ref.read(itemRepositoryProvider).getById(id);
    if (item == null) {
      throw StateError('Item $id not found');
    }
    _base = item;
    return item;
  }

  /// Locally update the draft. Does not write to the DB. UI should call
  /// [commit] to persist; text fields commit on blur, immediate-selection
  /// pickers commit straight after calling this.
  void updateDraft(Item Function(Item current) update) {
    final cur = state.valueOrNull;
    if (cur == null) return;
    _dirty = true;
    _revision++;
    state = AsyncData(update(cur));
  }

  /// Persist the current draft through [SaveItem]. Idempotent.
  /// Returns `true` when a write actually happened so the UI can flash a
  /// "Saved" indicator only on real saves.
  Future<bool> commit() {
    final pending = _pendingCommit;
    if (pending != null) return pending;
    // A write from beside the editor is in flight (see [writeBeside]), or the
    // row is gone: keep the draft, which [writeBeside] rebases when it ends.
    if (_holds > 0 || _gone) return Future.value(false);
    // Back navigation flushes the draft while the screen is leaving. Keep
    // this visit alive until all revisions finish, including reminder IO;
    // the next visit must then load current database state.
    final saving = ref.keepAlive();
    return _pendingCommit = _flushAll().whenComplete(() {
      _pendingCommit = null;
      saving.close();
    });
  }

  Future<bool> _flushAll() async {
    // Started first: a closing editor frees its text fields right after.
    final beside = saveBeside?.call();
    beside?.ignore();
    final wrote = await _flushDraft();
    await beside;
    return wrote;
  }

  Future<bool> _flushDraft() async {
    var wrote = false;
    while (_dirty) {
      final cur = state.valueOrNull;
      if (cur == null) break;
      final revision = _revision;
      final Item saved;
      try {
        saved = await ref.read(saveItemProvider).saveDraft(_base, cur);
      } on ItemDeletedException {
        _gone = true;
        _dirty = false;
        onDeleted?.call();
        break;
      }
      _base = saved;
      wrote = true;
      // Edits made during the await remain dirty and are saved next. Never
      // replace a newer draft with the result of an older save.
      if (revision == _revision) {
        _dirty = false;
        state = AsyncData(saved);
      } else {
        // Only edits since this save started are still pending.
        state = AsyncData(rebaseItemDraft(cur, state.requireValue, saved));
      }
    }
    return wrote;
  }

  /// Persist the current draft regardless of [_dirty] — used when callers
  /// want to force a save (e.g. immediate-selection pickers).
  Future<bool> commitNow() async {
    _dirty = true;
    _revision++;
    return commit();
  }

  /// Runs [write], a change to this item made outside the editor (a list
  /// row's star, move, reschedule, completion or delete while the item is
  /// open beside its list), so the two cannot overwrite each other.
  ///
  /// The draft is saved first and [write] receives that saved row, so a
  /// write built from an item snapshot cannot drop the typed text. While
  /// [write] runs, the draft is held: [commit] keeps edits instead of saving
  /// a stale row over the write. Afterwards the editor reloads the row from
  /// the database and saves any text typed meanwhile on top of it.
  ///
  /// Throws, without running [write], when the draft cannot be saved.
  Future<void> writeBeside(Future<void> Function(Item latest) write) =>
      withDraftHeld(() async {
        // A clean draft can still be older than the row after sync.
        final latest = await ref.read(itemRepositoryProvider).getById(arg);
        if (latest == null || latest.status == ItemStatus.trashed) return;
        await write(latest);
      });

  /// For actions that read their own data, including Undo of a deletion.
  Future<T> withDraftHeld<T>(Future<T> Function() write) async {
    final keepAlive = ref.keepAlive();
    try {
      await commit();
      _holds++;
      try {
        return await write();
      } finally {
        await _releaseHold();
      }
    } finally {
      keepAlive.close();
    }
  }

  Future<void> _releaseHold() async {
    // Keep commits on hold during the read too: a debounce firing
    // mid-reload must not race the replacement of the draft.
    try {
      if (_holds == 1) await _reload();
    } finally {
      _holds--;
    }
    if (_holds == 0) await _saveHeldEdits();
  }

  /// Saves edits made during the hold:
  /// a save the debounce asked for during the hold did not run, and the
  /// editor may already have closed. A failure keeps the draft dirty for
  /// the editor's next save, which reports it.
  Future<void> _saveHeldEdits() async {
    if (!_dirty) return;
    try {
      await commit();
    } on Object {
      // Reported by the editor's next save.
    }
  }

  Future<void> _reload() async {
    final fresh = await ref.read(itemRepositoryProvider).getById(arg);
    if (fresh == null) {
      // Deleted for good: a later save must not bring the row back.
      _gone = true;
      _dirty = false;
      return;
    }
    _gone = false;
    final draft = state.valueOrNull;
    final next = _dirty && draft != null
        ? rebaseItemDraft(_base, draft, fresh)
        : fresh;
    _base = fresh;
    state = AsyncData(next);
  }

  Future<ReferenceDetach?> detachReference(String projectId) async {
    final keepAlive = ref.keepAlive();
    try {
      await commit();
      if (_gone) return null;
      final removal = await ref
          .read(itemRepositoryProvider)
          .detachReference(arg, projectId);
      final current = state.valueOrNull;
      if (removal != null && current != null) {
        _base = _base.copyWith(clearProject: true, clearSection: true);
        state = AsyncData(
          current.copyWith(
            clearProject: true,
            clearSection: true,
            updatedAt: removal.detachedAt,
          ),
        );
      }
      return removal;
    } finally {
      keepAlive.close();
    }
  }

  Future<void> delete() async {
    await commit();
    final cur = state.valueOrNull;
    if (cur == null || _gone) return;
    await ref.read(deleteItemProvider).call(cur.id);
  }

  /// Saves the draft and completes the item, without the completion's
  /// reminders: the caller passes the result, which Undo also needs, to
  /// [CompleteItem.reconcileReminders].
  Future<WrittenCompletion?> complete() async {
    await commit();
    final cur = state.valueOrNull;
    if (cur == null || _gone) return null;
    return ref.read(completeItemProvider).write(cur.id);
  }

  Future<void> reopen() async {
    await commit();
    final cur = state.valueOrNull;
    if (cur == null || _gone) return;
    await ref.read(reopenItemProvider).call(cur.id);
  }
}

final itemEditControllerProvider = AsyncNotifierProvider.autoDispose
    .family<ItemEditController, Item, String>(ItemEditController.new);

/// Undo for taking a Calendar item off the calendar (issue #18). Restores the
/// schedule through the item's edit controller, so an editor that is still
/// open shows it and its draft cannot later save over it; a closed editor's
/// controller is rebuilt from the database for the duration of the write.
/// Does nothing if the item has gone meanwhile.
Future<void> undoUnschedule(ProviderContainer container, Item before) async {
  final provider = itemEditControllerProvider(before.id);
  final keepAlive = container.listen(provider, (previous, next) {});
  try {
    await container.read(provider.future);
    final controller = container.read(provider.notifier);
    controller.updateDraft((current) => restoreSchedule(current, before));
    await controller.commitNow();
  } on StateError {
    // Deleted since: nothing to restore.
  } finally {
    keepAlive.close();
  }
}
