import 'dart:async';

import 'package:cleartray/application/providers.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/item_edit/item_edit_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

class _DelayedItems extends ItemRepository {
  _DelayedItems(super.db, super.clock);
  Completer<void>? entered;
  Completer<void>? release;
  bool fail = false;
  int writes = 0;

  @override
  Future<void> upsert(Item item) async {
    writes++;
    final gate = release;
    if (gate != null) {
      release = null;
      entered!.complete();
      await gate.future;
    }
    if (fail) throw StateError('write failed');
    await super.upsert(item);
  }
}

void main() {
  late TestEnv env;
  late _DelayedItems items;
  setUp(() async {
    env = await TestEnv.create();
    items = _DelayedItems(env.db, env.clock);
    await items.upsert(
      anItem(id: 'a', title: 'Original', status: ItemStatus.nextAction),
    );
    items.writes = 0;
  });
  tearDown(() => env.dispose());

  for (final change in ['complete', 'reopen', 'edit', 'delete']) {
    test('a new editor visit reloads after $change', () async {
      final c = env.container([
        itemRepositoryProvider.overrideWithValue(items),
      ]);
      final provider = itemEditControllerProvider('a');
      if (change == 'reopen') await c.read(completeItemProvider).call('a');
      final visit = c.listen(provider, (_, _) {});
      await c.read(provider.future);
      visit.close();
      await c.pump();
      switch (change) {
        case 'complete':
          await c.read(completeItemProvider).call('a');
        case 'reopen':
          await c.read(reopenItemProvider).call('a');
        case 'edit':
          await items.upsert(
            (await items.getById('a'))!.copyWith(title: 'External edit'),
          );
        case 'delete':
          await items.delete('a');
      }
      final nextVisit = c.listen(provider, (_, _) {});
      addTearDown(nextVisit.close);
      if (change == 'delete') {
        await expectLater(c.read(provider.future), throwsStateError);
        return;
      }
      final loaded = await c.read(provider.future);
      final stored = (await items.getById('a'))!;
      expect(loaded.status, stored.status);
      expect(loaded.completedAt, stored.completedAt);
      expect(loaded.title, stored.title);
      c
          .read(provider.notifier)
          .updateDraft((i) => i.copyWith(notes: 'New notes'));
      await c.read(provider.notifier).commit();
      expect((await items.getById('a'))!.status, stored.status);
      expect((await items.getById('a'))!.completedAt, stored.completedAt);
    });
  }

  group('external changes while the editor stays open', () {
    final provider = itemEditControllerProvider('a');
    late ProviderContainer c;
    late ItemEditController editor;
    late Item original;

    setUp(() async {
      c = env.container([itemRepositoryProvider.overrideWithValue(items)]);
      final visit = c.listen(provider, (_, _) {});
      addTearDown(visit.close);
      original = await c.read(provider.future);
      editor = c.read(provider.notifier);
    });

    test(
      'a notes edit preserves a synced title and date across saves',
      () async {
        final due = DateTime(2027, 1, 5);
        await items.upsert(
          original.copyWith(title: 'Remote', dueAt: due, dueDateOnly: true),
        );
        editor.updateDraft((i) => i.copyWith(notes: 'Local'));
        await editor.commit();
        expect(c.read(provider).requireValue.title, 'Remote');
        expect((await items.getById('a'))!.notes, 'Local');

        editor.updateDraft((i) => i.copyWith(clearNotes: true));
        await editor.commit();
        final saved = (await items.getById('a'))!;
        expect(saved.notes, isNull);
        expect(saved.title, 'Remote');
        expect(saved.dueAt, due);
        expect(saved.dueIsDate, isTrue);
      },
    );

    test(
      'local title wins a conflict without reverting completion or repeat',
      () async {
        editor.updateDraft((i) => i.copyWith(title: 'Local'));
        await items.upsert(
          original.copyWith(
            title: 'Remote',
            status: ItemStatus.done,
            previousStatus: ItemStatus.nextAction,
            completedAt: env.clock.now(),
            recurrence: Recurrence.weekly,
            recurrenceByWeekdays: [1, 3],
          ),
        );
        await editor.commit();
        final saved = (await items.getById('a'))!;
        expect(saved.title, 'Local');
        expect(saved.status, ItemStatus.done);
        expect(saved.completedAt, isNotNull);
        expect(saved.recurrenceByWeekdays, [1, 3]);
      },
    );

    test('a clean editor gives a list action the latest row', () async {
      await items.upsert(original.copyWith(title: 'Remote'));
      await editor.writeBeside(
        (latest) => items.upsert(latest.copyWith(notes: 'Local')),
      );
      final saved = (await items.getById('a'))!;
      expect(saved.title, 'Remote');
      expect(saved.notes, 'Local');
    });

    test('a list action cannot reinsert a missing row, but Undo can', () async {
      await items.delete('a');
      await editor.writeBeside((latest) => items.upsert(latest));
      expect(await items.getById('a'), isNull);
      await editor.withDraftHeld(() => items.upsert(original));
      editor.updateDraft((i) => i.copyWith(notes: 'After Undo'));
      await editor.commit();
      expect((await items.getById('a'))!.notes, 'After Undo');
    });

    for (final trashed in [true, false]) {
      final gone = trashed ? 'trashed' : 'deleted';
      Future<void> remove() => trashed
          ? items.upsert(original.copyWith(status: ItemStatus.trashed))
          : items.delete('a');

      test(
        'never restores a $gone row: drops the draft, says so once',
        () async {
          var told = 0;
          editor.onDeleted = () => told++;
          await remove();
          editor.updateDraft((i) => i.copyWith(notes: 'Too late'));
          expect(await editor.commit(), isFalse);
          expect((editor.isDeleted, editor.hasUnsavedDraft), (true, false));
          // Still on screen until the editor closes.
          expect(c.read(provider).requireValue.notes, 'Too late');
          editor.updateDraft((i) => i.copyWith(notes: 'Later still'));
          expect(await editor.commit(), isFalse);
          expect(told, 1);

          // Nothing done from the editor brings it back either.
          expect(await editor.complete(), isNull);
          await editor.reopen();
          await editor.delete();
          final stored = await items.getById('a');
          expect(stored?.status, trashed ? ItemStatus.trashed : null);
          expect(stored?.notes, original.notes);
        },
      );

      test('Undo still restores a row $gone while it was edited', () async {
        await remove();
        editor.updateDraft((i) => i.copyWith(notes: 'Too late'));
        await editor.withDraftHeld(() => items.upsert(original));
        expect(editor.isDeleted, isFalse);
        editor.updateDraft((i) => i.copyWith(notes: 'After Undo'));
        await editor.commit();
        expect((await items.getById('a'))!.notes, 'After Undo');
      });
    }

    test('typing beside an outside rename keeps both changes', () async {
      await editor.writeBeside((latest) async {
        editor.updateDraft((i) => i.copyWith(notes: 'Local'));
        await items.upsert(latest.copyWith(title: 'Remote'));
      });
      final saved = (await items.getById('a'))!;
      expect(saved.title, 'Remote');
      expect(saved.notes, 'Local');
    });

    test('typing during save rebases only the later edits', () async {
      await items.upsert(original.copyWith(title: 'Remote'));
      editor.updateDraft((i) => i.copyWith(notes: 'First'));
      items.entered = Completer<void>();
      final release = items.release = Completer<void>();
      final saving = editor.commit();
      await items.entered!.future;
      editor.updateDraft((i) => i.copyWith(clearNotes: true));
      release.complete();
      await saving;
      final saved = (await items.getById('a'))!;
      expect(saved.title, 'Remote');
      expect(saved.notes, isNull);
    });
  });

  test('leaving during a save finishes every pending draft revision', () async {
    final c = env.container([itemRepositoryProvider.overrideWithValue(items)]);
    final provider = itemEditControllerProvider('a');
    final visit = c.listen(provider, (_, _) {});
    await c.read(provider.future);
    final editor = c.read(provider.notifier);
    editor.updateDraft((i) => i.copyWith(title: 'First edit'));
    items.entered = Completer<void>();
    final release = items.release = Completer<void>();
    final saving = editor.commit();
    await items.entered!.future;
    editor.updateDraft((i) => i.copyWith(notes: 'Last edit'));
    visit.close();
    await c.pump();
    release.complete();
    await saving;
    await c.pump();
    expect((await items.getById('a'))!.title, 'First edit');
    expect((await items.getById('a'))!.notes, 'Last edit');
  });

  test(
    'overlapping commits preserve and persist edits made during a save',
    () async {
      final c = env.container([
        itemRepositoryProvider.overrideWithValue(items),
      ]);
      await c.read(itemEditControllerProvider('a').future);
      final n = c.read(itemEditControllerProvider('a').notifier);
      n.updateDraft((i) => i.copyWith(title: 'First edit'));
      items.entered = Completer<void>();
      final release = items.release = Completer<void>();
      final first = n.commit();
      await items.entered!.future;
      n.updateDraft(
        (i) => i.copyWith(title: 'Latest edit', notes: 'Latest notes'),
      );
      final overlapping = n.commit();
      release.complete();
      expect(await first, isTrue);
      expect(await overlapping, isTrue);
      final saved = await items.getById('a');
      expect(saved!.title, 'Latest edit');
      expect(saved.notes, 'Latest notes');
      expect(
        c.read(itemEditControllerProvider('a')).valueOrNull!.title,
        'Latest edit',
      );
      expect(n.hasUnsavedDraft, isFalse);
      expect(items.writes, 2);
    },
  );

  test('a failed save retains the draft and can be retried', () async {
    final c = env.container([itemRepositoryProvider.overrideWithValue(items)]);
    await c.read(itemEditControllerProvider('a').future);
    final n = c.read(itemEditControllerProvider('a').notifier);
    n.updateDraft((i) => i.copyWith(title: 'Keep this draft'));
    items.fail = true;
    await expectLater(n.commit(), throwsStateError);
    expect(n.hasUnsavedDraft, isTrue);
    expect(
      c.read(itemEditControllerProvider('a')).valueOrNull!.title,
      'Keep this draft',
    );
    items.fail = false;
    expect(await n.commit(), isTrue);
    expect((await items.getById('a'))!.title, 'Keep this draft');
  });

  test(
    'completion waits for an in-flight save and cannot be overwritten by it',
    () async {
      final c = env.container([
        itemRepositoryProvider.overrideWithValue(items),
      ]);
      await c.read(itemEditControllerProvider('a').future);
      final n = c.read(itemEditControllerProvider('a').notifier);
      n.updateDraft((i) => i.copyWith(title: 'Final title'));
      items.entered = Completer<void>();
      final release = items.release = Completer<void>();
      final saving = n.commit();
      await items.entered!.future;
      final completing = n.complete();
      release.complete();
      await saving;
      await completing;
      final saved = await items.getById('a');
      expect(saved!.title, 'Final title');
      expect(saved.status, ItemStatus.done);
    },
  );

  group('a write beside the editor', () {
    test('gets the saved draft, and the draft never saves over it', () async {
      final c = env.container([
        itemRepositoryProvider.overrideWithValue(items),
      ]);
      final provider = itemEditControllerProvider('a');
      final visit = c.listen(provider, (_, _) {});
      addTearDown(visit.close);
      await c.read(provider.future);
      final n = c.read(provider.notifier);
      n.updateDraft((i) => i.copyWith(title: 'Typed title'));

      final gate = Completer<void>();
      Item? seen;
      final writing = n.writeBeside((latest) async {
        seen = latest;
        await gate.future;
        await items.upsert(latest.copyWith(projectId: 'p'));
      });
      await pumpEventQueue();
      expect(seen!.title, 'Typed title');
      expect((await items.getById('a'))!.title, 'Typed title');

      // Text typed while the write runs is held, not saved over it.
      n.updateDraft((i) => i.copyWith(notes: 'Typed meanwhile'));
      expect(await n.commit(), isFalse);
      gate.complete();
      await writing;

      final stored = (await items.getById('a'))!;
      expect(stored.projectId, 'p');
      expect(stored.notes, 'Typed meanwhile');
      expect(stored.title, 'Typed title');
      expect(n.hasUnsavedDraft, isFalse);
      expect(c.read(provider).valueOrNull!.projectId, 'p');
    });

    test('a draft that cannot be saved stops the write', () async {
      final c = env.container([
        itemRepositoryProvider.overrideWithValue(items),
      ]);
      final provider = itemEditControllerProvider('a');
      final visit = c.listen(provider, (_, _) {});
      addTearDown(visit.close);
      await c.read(provider.future);
      final n = c.read(provider.notifier);
      n.updateDraft((i) => i.copyWith(title: 'Typed title'));
      items.fail = true;
      var wrote = false;
      await expectLater(
        n.writeBeside((_) async => wrote = true),
        throwsStateError,
      );
      expect(wrote, isFalse);
      expect(n.hasUnsavedDraft, isTrue);
    });

    test('a row deleted by the write is not saved back', () async {
      final c = env.container([
        itemRepositoryProvider.overrideWithValue(items),
      ]);
      final provider = itemEditControllerProvider('a');
      final visit = c.listen(provider, (_, _) {});
      addTearDown(visit.close);
      await c.read(provider.future);
      final n = c.read(provider.notifier);
      await n.writeBeside((_) => items.delete('a'));
      n.updateDraft((i) => i.copyWith(title: 'Too late'));
      expect(await n.commit(), isFalse);
      expect(await items.getById('a'), isNull);
    });
  });
}
