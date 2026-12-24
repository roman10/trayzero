import 'package:cleartray/application/process_inbox_decision.dart';
import 'package:cleartray/application/providers.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/common/added_by_filter.dart';
import 'package:cleartray/features/engage/engage_controller.dart';
import 'package:cleartray/features/inbox/inbox_filter_controller.dart';
import 'package:cleartray/features/inbox/inbox_selection.dart';
import 'package:cleartray/features/process/process_inbox_controller.dart';
import 'package:cleartray/features/projects/projects_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

final _now = DateTime(2026, 5, 14, 9);
const _claude = AddedByFilter.app('Claude Code');

Item _item(
  String id, {
  String? by,
  ItemStatus status = ItemStatus.inbox,
  DateTime? dueAt,
  DateTime? deferUntil,
  int minutesAgo = 0,
}) => anItem(
  id: id,
  title: id,
  status: status,
  dueAt: dueAt,
  deferUntil: deferUntil,
  createdAt: _now.subtract(Duration(minutes: minutesAgo)),
).copyWith(addedBy: by);

Item _next(String id, {String? by, DateTime? dueAt, DateTime? deferUntil}) =>
    _item(
      id,
      by: by,
      status: ItemStatus.nextAction,
      dueAt: dueAt,
      deferUntil: deferUntil,
    );

List<String> _ids(Iterable<Item> items) => [for (final i in items) i.id];

void main() {
  group('AddedByFilter', () {
    test('each choice matches whose rows it names', () {
      const people = [null, 'Claude Code', 'Codex'];
      List<String?> left(AddedByFilter f) => people.where(f.matches).toList();
      expect(left(AddedByFilter.anyone), people);
      expect(left(AddedByFilter.me), [null]);
      expect(left(AddedByFilter.assistants), ['Claude Code', 'Codex']);
      expect(left(_claude), ['Claude Code']);
    });

    test('turns off once it has nothing left to tell apart', () {
      expect(AddedByFilter.me.within([]), AddedByFilter.anyone);
      expect(AddedByFilter.assistants.within([]), AddedByFilter.anyone);
      expect(_claude.within(['Codex']), AddedByFilter.anyone);
      expect(_claude.within(['Claude Code']), _claude);
      expect(AddedByFilter.me.within(['Codex']), AddedByFilter.me);
    });

    test('names each assistant once, by name', () {
      expect(assistantsIn([null, 'codex', 'Claude Code', 'codex']), [
        'Claude Code',
        'codex',
      ]);
    });
  });

  group('applyEngageFilter', () {
    test('keeps late and due-today actions whoever added them', () {
      final items = [
        _next('mine'),
        _next('theirs', by: 'Codex'),
        _next('late', by: 'Codex', dueAt: DateTime(2026, 5, 12)),
        _next('today', by: 'Codex', dueAt: DateTime(2026, 5, 14)),
        _next('later', by: 'Codex', dueAt: DateTime(2026, 5, 20)),
        _next('my-late', dueAt: DateTime(2026, 5, 12)),
      ];
      List<String> left(EngageFilter f) =>
          _ids(applyEngageFilter(items, f, now: _now));
      expect(left(const EngageFilter(addedBy: AddedByFilter.me)), [
        'mine',
        'late',
        'today',
        'my-late',
      ]);
      expect(left(const EngageFilter(addedBy: AddedByFilter.assistants)), [
        'theirs',
        'late',
        'today',
        'later',
        'my-late',
      ]);
      // The other filters still apply to them.
      expect(
        left(const EngageFilter(addedBy: AddedByFilter.me, contextId: 'x')),
        isEmpty,
      );
    });

    test('counts as a filter that is on', () {
      const filter = EngageFilter(addedBy: AddedByFilter.me);
      expect(filter.isEmpty, isFalse);
      expect(filter.isEmptyButContext, isFalse);
      expect(filter == const EngageFilter(), isFalse);
      expect(filter.withContext('x').addedBy, AddedByFilter.me);
    });
  });

  group('with stored items', () {
    late TestEnv env;
    late ProviderContainer c;

    setUp(() async {
      env = await TestEnv.create(now: _now);
      c = env.container();
    });
    tearDown(() => env.dispose());

    Future<void> put(Item item) => c.read(itemRepositoryProvider).upsert(item);
    Future<void> settle() => pumpEventQueue(times: 60);

    test('Next actions: resets for good when the last one leaves', () async {
      await put(_next('mine'));
      await put(_next('theirs', by: 'Codex'));
      final filter = c.read(engageFilterProvider.notifier);
      filter.setAddedBy(AddedByFilter.me);
      // Loading must not reset it, and no page is watching the list.
      expect(c.read(engageFilterProvider).addedBy, AddedByFilter.me);
      await settle();
      expect(c.read(engageFilterProvider).addedBy, AddedByFilter.me);

      await put(_item('theirs', by: 'Codex', status: ItemStatus.done));
      await settle();
      expect(c.read(engageFilterProvider).addedBy, AddedByFilter.anyone);

      await put(_next('theirs', by: 'Codex'));
      await settle();
      expect(c.read(engageFilterProvider).addedBy, AddedByFilter.anyone);

      // And it can be chosen again.
      filter.setAddedBy(const AddedByFilter.app('Codex'));
      await settle();
      expect(c.read(engageFilterProvider).addedBy.app, 'Codex');
      await put(_next('other', by: 'Claude Code'));
      await put(_item('theirs', by: 'Codex', status: ItemStatus.done));
      await settle();
      expect(c.read(engageFilterProvider).addedBy, AddedByFilter.anyone);
    });

    test('Next actions: upcoming ones count, Calendar items do not', () async {
      c.listen(engageAssistantsProvider, (_, _) {});
      await put(_next('mine'));
      await put(
        _item(
          'due',
          by: 'Codex',
          status: ItemStatus.calendar,
          dueAt: DateTime(2026, 5, 14, 11),
        ),
      );
      await settle();
      expect(c.read(engageAssistantsProvider).value, isEmpty);
      await put(_next('soon', by: 'Codex', deferUntil: DateTime(2026, 5, 20)));
      await settle();
      expect(c.read(engageAssistantsProvider).value, ['Codex']);
    });

    test('Next actions: clearing the filters clears it', () {
      final filter = c.read(engageFilterProvider.notifier);
      filter
        ..setContext('x')
        ..setAddedBy(AddedByFilter.me)
        ..clearKeepingContext();
      expect(c.read(engageFilterProvider), const EngageFilter(contextId: 'x'));
      filter
        ..setAddedBy(AddedByFilter.me)
        ..clear();
      expect(c.read(engageFilterProvider).isEmpty, isTrue);
    });

    test('Projects: filters the page only, and resets for good', () async {
      Project project(String id, String? by, ProjectStatus status) => Project(
        id: id,
        title: id,
        status: status,
        createdAt: _now,
        updatedAt: _now,
        addedBy: by,
      );
      final projects = c.read(projectRepositoryProvider);
      await projects.upsert(project('mine', null, ProjectStatus.active));
      await projects.upsert(project('theirs', 'Codex', ProjectStatus.active));
      await projects.upsert(project('old', 'Codex', ProjectStatus.done));
      c.listen(projectsPageSectionsProvider, (_, _) {});
      List<String> listed(AsyncValue<List<ProjectSection>> sections) => [
        for (final s in sections.value!)
          for (final p in s.projects) p.id,
      ];
      await settle();
      c.read(projectsAddedByFilterProvider.notifier).set(AddedByFilter.me);
      expect(listed(c.read(projectsPageSectionsProvider)), ['mine']);
      expect(listed(c.read(projectSectionsProvider)), hasLength(3));
      c
          .read(projectsAddedByFilterProvider.notifier)
          .set(AddedByFilter.assistants);
      expect(listed(c.read(projectsPageSectionsProvider)), ['theirs', 'old']);

      await projects.upsert(project('theirs', null, ProjectStatus.active));
      await projects.upsert(project('old', null, ProjectStatus.done));
      await settle();
      expect(c.read(projectsAddedByFilterProvider), AddedByFilter.anyone);
    });

    test('Clarify follows the Inbox page only while asked to', () async {
      await put(_item('a', minutesAgo: 1));
      await put(_item('b', by: 'Codex', minutesAgo: 2));
      await put(_item('c', minutesAgo: 3));
      await put(_item('d', by: 'Codex', minutesAgo: 4));
      c.listen(processInboxControllerProvider, (_, _) {});
      final clarify = c.read(processInboxControllerProvider.notifier);
      String? current() => c.read(processInboxControllerProvider).itemId;
      await settle();
      expect(_ids(clarify.queue!), ['a', 'b', 'c', 'd']);

      // `/process` ignores the page's filter.
      final filter = c.read(inboxAddedByFilterProvider.notifier);
      filter.set(AddedByFilter.assistants);
      await settle();
      expect(clarify.queue, hasLength(4));
      expect(current(), 'a');

      // The page's queue is what it lists: a hidden item is never current.
      clarify.followInboxPage(true);
      expect(_ids(clarify.queue!), ['b', 'd']);
      expect(current(), 'b');
      await clarify.decide(clarify.queue!.first, const TrashDecision());
      await settle();
      expect(current(), 'd');

      // The last one gone, the filter resets and the rest are there.
      await clarify.decide(clarify.queue!.first, const TrashDecision());
      await settle();
      expect(c.read(inboxAddedByFilterProvider), AddedByFilter.anyone);
      expect(_ids(clarify.queue!), ['a', 'c']);
      expect(current(), 'a');
    });

    test('Clarify has no current item while the filter hides all', () async {
      await put(_item('b', by: 'Codex'));
      c.listen(processInboxControllerProvider, (_, _) {});
      final clarify = c.read(processInboxControllerProvider.notifier)
        ..followInboxPage(true);
      await settle();
      c.read(inboxAddedByFilterProvider.notifier).set(AddedByFilter.me);
      await settle();
      expect(c.read(inboxAddedByFilterProvider), AddedByFilter.me);
      expect(clarify.queue, isEmpty);
      expect(c.read(processInboxControllerProvider).itemId, isNull);
      clarify.followInboxPage(false);
      expect(c.read(processInboxControllerProvider).itemId, 'b');
    });
  });

  test('InboxSelection keeps to the rows shown', () {
    final all = [_item('a'), _item('b', by: 'Codex'), _item('c')];
    final shown = visibleInboxItems(all, AddedByFilter.me);
    final selection = InboxSelection()..enterWith(all);
    addTearDown(selection.dispose);
    expect(_ids(selection.pickedIn(shown)), ['a', 'c']);
    selection.keepOnly(shown);
    expect(selection.ids, {'a', 'c'});
    // As many picked as shown is not the same as all of them picked.
    expect(selection.allPicked([all[0], all[1]]), isFalse);
  });
}
