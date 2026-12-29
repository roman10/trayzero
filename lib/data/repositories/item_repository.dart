import 'package:drift/drift.dart';

import '../../core/clock.dart';
import '../../core/home_widget_bridge.dart';
import '../../core/search_text.dart';
import '../../domain/calendar_date.dart';
import '../../domain/entities/entities.dart';
import '../../domain/item_invariants.dart';
import '../../domain/recurrence/successor_id.dart';
import '../../domain/sectioned_list.dart';
import '../../domain/today_focus.dart';
import '../date_columns.dart';
import '../db/database.dart';
import '../db/keep_date_instants.dart';
import '../mappers.dart';
import 'list_section_repository.dart';
import '../db/distinct_rows.dart';

typedef ReferenceDetach = ({
  String itemId,
  String projectId,
  String? sectionId,
  DateTime detachedAt,
});

/// Where an Item is, without its text (see [ItemRepository.places]).
typedef ItemPlace = ({
  String id,
  ItemStatus status,
  bool open,
  String? areaId,
  String? projectId,
  String? sectionId,
  String? contextId,
});

class ItemRepository {
  ItemRepository(this._db, this._clock);
  final AppDatabase _db;
  final Clock _clock;

  /// Runs [body] as one transaction: its writes commit together, so watched
  /// queries run once for all of them, or not at all when it throws. The
  /// repository's own transactions nest inside it. Keep device effects
  /// (files, notifications) out of [body]; it may still roll back.
  Future<T> inTransaction<T>(Future<T> Function() body) =>
      _db.transaction(body);

  /// Items due before [at] here (ADR 0032): a date-only due date when its
  /// day's local midnight is, a moment when it is. The stored instant of a
  /// date-only value is midnight where it was saved, so its day decides.
  static Expression<bool> _dueBefore($ItemsTable t, DateTime at) {
    // A day's local midnight is before [at] exactly when the day is before
    // the first day whose midnight is not.
    final local = at.toLocal();
    final firstDayNotBefore = isLocalMidnight(local)
        ? local
        : DateTime(local.year, local.month, local.day + 1);
    final hasDay = t.dueDate.isNotNull() & t.dueDate.equals('').not();
    return (hasDay & t.dueDate.isSmallerThanValue(isoDateOf(firstDayNotBefore))) |
        (hasDay.not() & t.dueAt.isSmallerThanValue(at));
  }

  /// [items] in due order as dated here: SQL orders by the stored instant,
  /// which for a date-only value saved in another zone is not its local
  /// midnight. Stable, so ties keep SQL's order.
  static List<Item> _byDueAt(List<Item> items) {
    final indexed = items.indexed.toList()
      ..sort((a, b) {
        final x = a.$2.dueAt;
        final y = b.$2.dueAt;
        final byDue = x == null || y == null
            ? (x == null ? (y == null ? 0 : 1) : -1)
            : x.compareTo(y);
        return byDue != 0 ? byDue : a.$1.compareTo(b.$1);
      });
    return [for (final (_, item) in indexed) item];
  }

  // SQLite stores these dates to the second. A widget batch is inserted in
  // queue order, so its newest receipt wins a tie. Ordinary captures keep
  // their original insertion order in Process Inbox.
  static const _widgetCaptureTie =
      "CASE WHEN id GLOB 'widget-capture-*' THEN rowid END";

  /// Saves [item] filed in section [sectionId] of [list], or in a new
  /// section named [newSection]; null for neither files it in no section.
  Future<Item> saveSectionFiling(
    Item item,
    SectionedList list,
    String? sectionId, {
    String? newSection,
  }) =>
      _db.transaction(() async {
        final sections = ListSectionRepository(_db, list);
        final saved = await saveEdit(item);
        final destination = newSection == null ? sectionId : await sections.create(newSection);
        await sections.file(item.id, destination);
        return saved;
      });

  Stream<List<Item>> watchInbox() {
    final query = _db.select(_db.items)
      ..where((t) => t.status.equals(ItemStatus.inbox.name))
      ..orderBy([
        (t) => OrderingTerm.asc(t.sortOrder),
        (t) => OrderingTerm.desc(t.createdAt),
        (_) => OrderingTerm.desc(const CustomExpression<int>(_widgetCaptureTie)),
        (t) => OrderingTerm.asc(t.rowId),
      ]);
    return query.watch().distinctRows().map((rows) => rows.map((r) => r.toEntity()).toList());
  }

  /// Highest occupied manual position in each project, including deferred
  /// and completed items so reopening one keeps its position.
  Future<Map<String, int>> lastProjectOrders() async {
    final items = _db.items;
    final last = items.projectSortOrder.max();
    final query = _db.selectOnly(items)
      ..addColumns([items.projectId, last])
      ..where(items.projectId.isNotNull())
      ..groupBy([items.projectId]);
    return {
      for (final row in await query.get())
        row.read(items.projectId)!: row.read(last)!,
    };
  }

  /// The manual position that puts an Item at the end of [projectId].
  Future<int> nextProjectOrder(String projectId) async {
    final items = _db.items;
    final last = items.projectSortOrder.max();
    final query = _db.selectOnly(items)
      ..addColumns([last])
      ..where(items.projectId.equals(projectId));
    final top = (await query.getSingle()).read(last);
    return top == null ? 0 : top + 1;
  }

  /// Whether [sectionId] still is one of [projectId]'s sections (ADR 0015).
  Future<bool> isSectionOf(String sectionId, String projectId) async {
    final query = _db.select(_db.projectSections)
      ..where((s) => s.id.equals(sectionId) & s.projectId.equals(projectId));
    return await query.getSingleOrNull() != null;
  }

  Future<Set<String>> existingIds(List<String> ids) async {
    final found = <String>{};
    // Stay within SQLite's parameter limit on older devices.
    for (var start = 0; start < ids.length; start += 500) {
      final chunk = ids.skip(start).take(500);
      final query = _db.selectOnly(_db.items)
        ..addColumns([_db.items.id])
        ..where(_db.items.id.isIn(chunk));
      found.addAll(await query.map((row) => row.read(_db.items.id)!).get());
    }
    return found;
  }

  /// Read only reminder dates so opening a large receipt skips task notes.
  Stream<({DateTime? dueAt, bool dueIsDate, DateTime? deferUntil})>
  activeReminderDates(
    List<String> ids,
  ) async* {
    final items = _db.items;
    for (var start = 0; start < ids.length; start += 500) {
      final query = _db.selectOnly(items)
        ..addColumns([
          items.dueAt,
          items.dueDate,
          items.deferUntil,
          items.deferDate,
          items.isAllDay,
          items.status,
        ])
        ..where(
          items.id.isIn(ids.skip(start).take(500)) &
              items.status.isNotIn([
                ItemStatus.done.name,
                ItemStatus.trashed.name,
              ]) &
              items.completedAt.isNull() &
              (items.dueAt.isNotNull() | items.deferUntil.isNotNull()),
        );
      for (final row in await query.get()) {
        yield (
          dueIsDate: row.read(items.dueDate) != null,
          dueAt: readStoredDate(
            row.read(items.dueAt),
            row.read(items.dueDate),
            snapToDay:
                (row.read(items.isAllDay) ?? false) &&
                row.read(items.status) == ItemStatus.calendar.name,
          ).at,
          deferUntil: readStoredDate(
            row.read(items.deferUntil),
            row.read(items.deferDate),
          ).at,
        );
      }
    }
  }

  /// The summary and list are from one SQLite snapshot. Fetch just the
  /// visible IDs/titles, including when notes in a large Inbox are lengthy.
  Selectable<QueryRow> _inboxWidgetQuery() => _db.customSelect(
    '''SELECT id, title,
         (SELECT COUNT(*) FROM items WHERE status = 'inbox') AS total
       FROM items WHERE status = 'inbox'
       ORDER BY sort_order ASC, created_at DESC, $_widgetCaptureTie DESC, rowid ASC LIMIT ?''',
    variables: [Variable.withInt(InboxWidgetSnapshot.maxRows)],
    readsFrom: {_db.items},
  );

  InboxWidgetSnapshot _inboxSnapshot(List<QueryRow> rows) =>
      InboxWidgetSnapshot(
        count: rows.isEmpty ? 0 : rows.first.read<int>('total'),
        items: [
          for (final row in rows)
            (id: row.read<String>('id'), title: row.read<String>('title')),
        ],
      );

  Stream<InboxWidgetSnapshot> watchInboxWidget() =>
      _inboxWidgetQuery().watch().map(_inboxSnapshot);

  Future<InboxWidgetSnapshot> getInboxWidget() async =>
      _inboxSnapshot(await _inboxWidgetQuery().get());

  /// Weekly Review includes deferred Next Actions as well as available ones.
  Stream<List<Item>> watchActiveForReview() {
    final query = _db.select(_db.items)
      ..where(
        (t) =>
            t.completedAt.isNull() &
            t.status.isNotIn([ItemStatus.done.name, ItemStatus.trashed.name]),
      )
      ..orderBy([
        (t) => OrderingTerm.asc(t.sortOrder),
        (t) => OrderingTerm.desc(t.createdAt),
      ]);
    return query.watch().distinctRows().map((rows) => rows.map((r) => r.toEntity()).toList());
  }

  Stream<List<Item>> watchByStatus(ItemStatus status, {DateTime? now}) {
    final query = _db.select(_db.items)
      ..where((t) => t.status.equals(status.name))
      ..where((t) => t.completedAt.isNull())
      ..orderBy([
        (t) => OrderingTerm.asc(t.sortOrder),
        (t) => OrderingTerm.asc(t.dueAt),
        (t) => OrderingTerm.desc(t.createdAt),
      ]);
    return query.watch().distinctRows().map((rows) {
      final mapped = rows.map((r) => r.toEntity()).toList();
      if (now != null) {
        return mapped.where((i) {
          if (i.deferUntil == null) return true;
          return !i.deferUntil!.isAfter(now);
        }).toList();
      }
      return mapped;
    });
  }

  /// Re-evaluate against the current clock whenever the rows change.
  /// Application read models also refresh when time passes without a write.
  Stream<List<Item>> watchNextActions() =>
      watchByStatus(ItemStatus.nextAction).map((items) {
        final now = _clock.now();
        return items
            .where((i) => i.deferUntil == null || !i.deferUntil!.isAfter(now))
            .toList();
      });

  Stream<List<Item>> watchForProject(String projectId) =>
      _openForProject(projectId)
          .watch()
          .distinctRows()
          .map((rows) => rows.map((r) => r.toEntity()).toList());

  /// One-shot [watchForProject].
  Future<List<Item>> getForProject(String projectId) async =>
      (await _openForProject(projectId).get()).map((r) => r.toEntity()).toList();

  SimpleSelectStatement<$ItemsTable, ItemRow> _openForProject(
    String projectId,
  ) =>
      _db.select(_db.items)
        ..where((t) => t.projectId.equals(projectId))
        ..where((t) => t.completedAt.isNull())
        ..where((t) => t.status.equals(ItemStatus.trashed.name).not())
        ..orderBy([
          (t) => OrderingTerm.asc(t.projectSortOrder),
          (t) => OrderingTerm.asc(t.createdAt),
          (t) => OrderingTerm.asc(t.id),
        ]);

  /// The open steps (next actions, waiting-for and calendar Items) of every
  /// sequential Project, for `domain/project_sequence.dart`. Deferred next
  /// actions are included: an unstarted step still holds its place in line.
  Stream<List<Item>> watchSequentialProjectSteps() {
    final query = _db.select(_db.items)
      ..where(
        (t) =>
            t.completedAt.isNull() &
            t.status.isIn([
              ItemStatus.nextAction.name,
              ItemStatus.waiting.name,
              ItemStatus.calendar.name,
            ]) &
            t.projectId.isInQuery(
              _db.selectOnly(_db.projects)
                ..addColumns([_db.projects.id])
                ..where(_db.projects.sequential.equals(true)),
            ),
      )
      ..orderBy([
        (t) => OrderingTerm.asc(t.projectSortOrder),
        (t) => OrderingTerm.asc(t.createdAt),
        (t) => OrderingTerm.asc(t.id),
      ]);
    return query.watch().distinctRows().map((rows) => rows.map((r) => r.toEntity()).toList());
  }

  /// Items finished while assigned to [projectId], most recently completed
  /// first. The completion history counterpart to [watchForProject] (which
  /// only ever surfaces *open* items): the project detail screen renders this
  /// as a separate, collapsed "Completed" section so progress is visible
  /// without the active lists carrying done rows.
  Stream<List<Item>> watchCompletedForProject(String projectId) {
    final query = _db.select(_db.items)
      ..where((t) => t.projectId.equals(projectId))
      ..where((t) => t.completedAt.isNotNull())
      ..where((t) => t.status.equals(ItemStatus.trashed.name).not())
      ..orderBy([(t) => OrderingTerm.desc(t.completedAt)]);
    return query.watch().distinctRows().map((rows) => rows.map((r) => r.toEntity()).toList());
  }

  /// Scheduled work, optionally including deadlines for the Calendar view in
  /// Review. Next Actions retain their status and stay available in Do.
  Stream<List<Item>> watchCalendar({bool includeDeadlines = false}) {
    final query = _db.select(_db.items)
      ..where(
        (t) =>
            t.status.isIn([
              ItemStatus.calendar.name,
              if (includeDeadlines) ItemStatus.nextAction.name,
            ]) &
            t.completedAt.isNull() &
            t.dueAt.isNotNull(),
      )
      ..orderBy([(t) => OrderingTerm.asc(t.dueAt)]);
    return query.watch().distinctRows().map(
      (rows) => _byDueAt(rows.map((r) => r.toEntity()).toList()),
    );
  }

  Stream<int> watchInboxCount() {
    final query = _db.selectOnly(_db.items)
      ..addColumns([_db.items.id.count()])
      ..where(_db.items.status.equals(ItemStatus.inbox.name));
    return query
        .map((row) => row.read(_db.items.id.count()) ?? 0)
        .watchSingle()
        .distinct();
  }

  /// How many open (not completed) Items are in each status: the length of
  /// [watchByStatus] without reading a row. Only statuses that have Items
  /// appear.
  Stream<Map<ItemStatus, int>> watchOpenCountsByStatus() {
    final count = _db.items.id.count();
    final query = _db.selectOnly(_db.items)
      ..addColumns([_db.items.status, count])
      ..where(_db.items.completedAt.isNull())
      ..groupBy([_db.items.status]);
    return query.watch().map((rows) {
      return {
        for (final row in rows)
          row.readWithConverter(_db.items.status)!: row.read(count) ?? 0,
      };
    }).distinctDeep();
  }

  /// Everything the user has captured and kept, done items included: not
  /// trashed and not a project's umbrella row. Used to judge whether there is
  /// enough data to be worth backing up (ADR 0013).
  Stream<int> watchKeptCount() {
    final query = _db.selectOnly(_db.items)
      ..addColumns([_db.items.id.count()])
      ..where(
        _db.items.status.isNotIn([
          ItemStatus.trashed.name,
          ItemStatus.project.name,
        ]),
      );
    return query
        .map((row) => row.read(_db.items.id.count()) ?? 0)
        .watchSingle()
        .distinct();
  }

  /// Unlinks a Reference without touching its library filing or attachments.
  Future<ReferenceDetach?> detachReference(String id, String projectId) =>
      _db.transaction(() async {
        final item = await getById(id);
        if (item == null ||
            item.status != ItemStatus.reference ||
            item.projectId != projectId) {
          return null;
        }
        final detachedAt = _clock.now();
        await (_db.update(_db.items)..where((row) => row.id.equals(id))).write(
          ItemsCompanion(
            projectId: const Value(null),
            sectionId: const Value(null),
            updatedAt: Value(detachedAt),
          ),
        );
        return (
          itemId: id,
          projectId: projectId,
          sectionId: item.sectionId,
          detachedAt: detachedAt,
        );
      });

  /// Reattach only the still-detached Reference and only to a live Project.
  Future<bool> undoReferenceDetach(ReferenceDetach removal) =>
      _db.transaction(() async {
        final (:itemId, :projectId, :sectionId, :detachedAt) = removal;
        final project = await (_db.select(
          _db.projects,
        )..where((row) => row.id.equals(projectId))).getSingleOrNull();
        if (project == null) return false;
        final restoreSection =
            sectionId != null && await isSectionOf(sectionId, projectId);
        final count =
            await (_db.update(_db.items)..where(
                  (row) =>
                      row.id.equals(itemId) &
                      row.status.equals(ItemStatus.reference.name) &
                      row.projectId.isNull() &
                      row.updatedAt.equals(detachedAt),
                ))
                .write(
                  ItemsCompanion(
                    projectId: Value(projectId),
                    sectionId: Value(restoreSection ? sectionId : null),
                    updatedAt: Value(_clock.now()),
                  ),
                );
        return count == 1;
      });

  Future<Item?> getById(String id) async {
    final row = await (_db.select(_db.items)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    return row?.toEntity();
  }

  /// The items among [ids] that exist, by id: one query per 500 ids.
  Future<Map<String, Item>> getByIds(Iterable<String> ids) async {
    final all = ids.toSet().toList();
    final found = <String, Item>{};
    // Stay within SQLite's parameter limit on older devices.
    for (var start = 0; start < all.length; start += 500) {
      final chunk = all.skip(start).take(500);
      final rows = await (_db.select(
        _db.items,
      )..where((t) => t.id.isIn(chunk))).get();
      for (final row in rows) {
        found[row.id] = row.toEntity();
      }
    }
    return found;
  }

  // Escape LIKE metacharacters so titles and queries are compared literally.
  String _searchNeedle(String query) => normalizeForSearch(query)
      .replaceAll('!', '!!')
      .replaceAll('%', '!%')
      .replaceAll('_', '!_');

  /// Builds the search select. Matches against the pre-normalised
  /// [Items.searchText] (folded title+notes) so search is accent- and
  /// case-insensitive across scripts; the query is folded through the same
  /// [normalizeForSearch] so the two sides can never diverge. Trashed items
  /// are never surfaced — a hard invariant enforced here in the query (same
  /// idiom as [allActive]/[watchCalendar]), not a tunable filter. `done`
  /// rows *are* returned so callers can opt them in via their own filtering.
  ///
  /// Items carrying any of [tagIds] also match (ADR 0010: a query matches
  /// tag names; the caller resolves which tags those are).
  SimpleSelectStatement<$ItemsTable, ItemRow> _searchQuery(
    String query, {
    Iterable<String> tagIds = const [],
  }) {
    final pattern = '%${_searchNeedle(query)}%';
    return _db.select(_db.items)
      ..where((t) {
        Expression<bool> matches = t.searchText.like(pattern, escapeChar: '!');
        if (tagIds.isNotEmpty) {
          matches = matches |
              t.id.isInQuery(
                _db.selectOnly(_db.itemTags)
                  ..addColumns([_db.itemTags.itemId])
                  ..where(_db.itemTags.tagId.isIn(tagIds)),
              );
        }
        // A checklist line finds its Item (ADR 0037).
        matches = matches |
            t.id.isInQuery(
              _db.selectOnly(_db.checklistItems)
                ..addColumns([_db.checklistItems.itemId])
                ..where(
                  _db.checklistItems.searchText.like(pattern, escapeChar: '!'),
                ),
            );
        return matches & t.status.equals(ItemStatus.trashed.name).not();
      });
  }

  /// One-shot search. See [_searchQuery] for the surfaced/excluded rules.
  Future<List<Item>> search(
    String query, {
    Iterable<String> tagIds = const [],
  }) async {
    if (query.trim().isEmpty) return const [];
    final rows = await _searchQuery(query, tagIds: tagIds).get();
    return rows.map((r) => r.toEntity()).toList();
  }

  /// Reactive search: re-emits whenever any `items` row changes, so a
  /// delete/edit/complete made elsewhere (e.g. the item detail screen
  /// opened from a result) is reflected without re-querying. The reactive
  /// counterpart to [search], mirroring [watchInbox]/[watchByStatus].
  Stream<List<Item>> watchSearch(
    String query, {
    Iterable<String> tagIds = const [],
  }) {
    if (query.trim().isEmpty) return Stream.value(const []);
    return _searchQuery(query, tagIds: tagIds)
        .watch()
        .distinctRows()
        .map((rows) => rows.map((r) => r.toEntity()).toList());
  }

  /// Bounded search for the command palette. Apply its default filters
  /// before the limit, including hiding captures represented by Projects.
  Stream<List<Item>> watchSearchPreview(
    String query, {
    required int limit,
    required Set<String> matchingProjectIds,
    Iterable<String> tagIds = const [],
  }) {
    if (query.trim().isEmpty) return Stream.value(const []);
    final needle = _searchNeedle(query);
    final select = _searchQuery(query, tagIds: tagIds)
      ..where((t) => t.status.equals(ItemStatus.done.name).not())
      ..orderBy([
        (t) => OrderingTerm.desc(t.searchText.like('$needle\n%', escapeChar: '!')),
        (t) => OrderingTerm.desc(t.searchText.like('$needle%', escapeChar: '!')),
        (t) => OrderingTerm.desc(t.updatedAt),
        (t) => OrderingTerm.asc(t.id),
      ])
      ..limit(limit);
    if (matchingProjectIds.isNotEmpty) {
      select.where((t) {
        final representedByProject =
            t.status.equals(ItemStatus.project.name) &
            t.projectId.isNotNull() &
            t.projectId.isIn(matchingProjectIds);
        return representedByProject.not();
      });
    }
    return select
        .watch()
        .distinctRows()
        .map((rows) => rows.map((row) => row.toEntity()).toList());
  }

  /// Browse one project, or a context (including unassigned) across projects.
  /// With [anyContext], every non-trashed item, for filters applied afterwards.
  Stream<List<Item>> watchSearchScope({
    required String? projectId,
    String? contextId,
    bool anyContext = false,
  }) {
    final query = _db.select(_db.items)
      ..where(
        (t) =>
            (projectId != null
                ? t.projectId.equals(projectId)
                : anyContext
                ? const Constant(true)
                : t.contextId.equalsNullable(contextId)) &
            t.status.equals(ItemStatus.trashed.name).not(),
      )
      ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]);
    return query.watch().distinctRows().map((rows) => rows.map((r) => r.toEntity()).toList());
  }

  /// Inserts or saves an ordinary edit of [item].
  ///
  /// An existing row keeps its stored Today focus and Today place: callers
  /// save from an in-memory copy (an open edit screen, a list snapshot) that
  /// may predate a star tapped or a drag elsewhere, so `focusedAt` is written
  /// only by [setFocusedAt] and `focusRank` only by [setFocusedAt] and
  /// [setFocusRanks]. The one exception is the focus invariant — moving the
  /// row to a status that cannot hold focus still clears it. A new row is
  /// inserted whole.
  Future<void> upsert(Item item) async {
    final row = enforceItemInvariants(item);
    final companion = row.toCompanion();
    await _db.transaction(() async {
      await _db.into(_db.items).insert(
        companion,
        onConflict: DoUpdate(
          (_) => keepingDateInstants(
            _db.items,
            companion.copyWith(
              focusedAt: canHoldFocus(row.status)
                  ? const Value.absent()
                  : const Value(null),
              focusRank: const Value.absent(),
            ),
          ),
        ),
      );
      // A Reference or Someday section only means something while the item
      // is in that list. Drop the filing on leaving so coming back later does
      // not resurrect it. Trash keeps it so Undo restores the item to its
      // section; the purge removes it with the row.
      if (row.status != ItemStatus.trashed) {
        if (row.status != ItemStatus.reference) {
          await (_db.delete(_db.referenceFilings)
                ..where((f) => f.itemId.equals(row.id)))
              .go();
        }
        if (row.status != ItemStatus.someday) {
          await (_db.delete(_db.somedayFilings)
                ..where((f) => f.itemId.equals(row.id)))
              .go();
        }
      }
    });
  }

  /// Saves a draft that may still point to an Area or project section
  /// deleted since it opened, or to a section of another Project.
  Future<Item> saveEdit(Item item) async {
    final areaId = item.areaId;
    final sectionId = item.sectionId;
    if (areaId == null && sectionId == null) {
      await upsert(item);
      return item;
    }
    return _db.transaction(() async {
      var current = item;
      if (areaId != null) {
        final area = await (_db.select(_db.areas)
              ..where((row) => row.id.equals(areaId)))
            .getSingleOrNull();
        if (area == null) current = current.copyWith(clearArea: true);
      }
      if (sectionId != null) {
        final section = await (_db.select(
          _db.projectSections,
        )..where((row) => row.id.equals(sectionId))).getSingleOrNull();
        if (section?.projectId != current.projectId) {
          current = current.copyWith(clearSection: true);
        }
      }
      await upsert(current);
      return current;
    });
  }

  /// Bulk upsert in a single batched transaction, writing every column
  /// including Today focus: a restore replaces rows wholesale. Restoring a
  /// large backup (e.g. thousands of imported Google tasks) one row at a time
  /// is far too slow; [batch] collapses it into one round trip.
  Future<void> upsertAll(List<Item> rows) async {
    if (rows.isEmpty) return;
    await _db.batch((b) {
      for (final row in rows) {
        final companion = enforceItemInvariants(row).toCompanion();
        b.insert(
          _db.items,
          companion,
          onConflict: DoUpdate(
            (_) => keepingDateInstants(_db.items, companion),
          ),
        );
      }
    });
  }

  /// Rewrites the manual within-project order for the given items in one
  /// batched round trip. Each entry sets `projectSortOrder` (and stamps
  /// `updatedAt`) for one row; ids in [sectionIds] also move to that section
  /// of the same Project (null: no section), as a drag across a section
  /// header does.
  ///
  /// This deliberately writes only those columns via a targeted
  /// `b.update` and does NOT route through [upsert]/`toCompanion()`, so it
  /// also bypasses [enforceItemInvariants]. That is safe *only* because
  /// it touches no invariant-bearing column (status / dueAt / deferUntil).
  /// Do not widen this method to other columns without going through
  /// [upsert] instead.
  Future<void> reorderProjectActions(
    List<({String id, int order})> updates,
    DateTime now, {
    Map<String, String?> sectionIds = const {},
  }) async {
    if (updates.isEmpty) return;
    await _db.batch((b) {
      for (final u in updates) {
        b.update(
          _db.items,
          ItemsCompanion(
            projectSortOrder: Value(u.order),
            updatedAt: Value(now),
            sectionId: sectionIds.containsKey(u.id)
                ? Value(sectionIds[u.id])
                : const Value.absent(),
          ),
          where: (t) => t.id.equals(u.id),
        );
      }
    });
  }

  /// Sets or clears Today focus (ADR 0007) for several Items in one batch.
  /// Like [reorderProjectActions] this writes a single non-invariant column
  /// and deliberately does not stamp `updatedAt`: focus is daily planning
  /// state, not an edit, so it neither reorders lists nor counts as Project
  /// activity. A non-null stamp only lands on statuses that can hold focus,
  /// so a stale tap on an Item filed to Someday meanwhile is a no-op.
  ///
  /// [resetRank] also clears each Item's manual Today place (ADR 0021), so a
  /// fresh star joins the end of Today. Without it the place is kept: an
  /// Undo that restores an earlier stamp puts the Item back where it was.
  Future<void> setFocusedAt(
    Map<String, DateTime?> updates, {
    bool resetRank = false,
  }) async {
    if (updates.isEmpty) return;
    final focusable = ItemStatus.values
        .where(canHoldFocus)
        .map((s) => s.name)
        .toList();
    await _db.batch((b) {
      for (final MapEntry(key: id, value: at) in updates.entries) {
        b.update(
          _db.items,
          ItemsCompanion(
            focusedAt: Value(at),
            focusRank: resetRank ? const Value(null) : const Value.absent(),
          ),
          where: (t) => at == null
              ? t.id.equals(id)
              : t.id.equals(id) & t.status.isIn(focusable),
        );
      }
    });
  }

  /// Saves the user's manual Today order (ADR 0021): each id gets its index
  /// in [orderedIds] as its place. Like [setFocusedAt] it writes one
  /// non-invariant column and does not stamp `updatedAt`, since the order of
  /// Today is daily planning state, not an edit.
  Future<void> setFocusRanks(List<String> orderedIds) async {
    if (orderedIds.isEmpty) return;
    await _db.batch((b) {
      for (final (rank, id) in orderedIds.indexed) {
        b.update(
          _db.items,
          ItemsCompanion(focusRank: Value(rank)),
          where: (t) => t.id.equals(id),
        );
      }
    });
  }

  /// Items carrying a Today focus stamp (ADR 0007): open ones of any day, so
  /// carry-over stays visible, plus those completed since [since] for the
  /// "done today" count. Older done rows keep their stamp for Undo but are
  /// excluded so the stream does not grow with history.
  ///
  /// In Today order (ADR 0021): Items the user placed by dragging first, by
  /// place, then the rest in the order they were starred.
  Stream<List<Item>> watchFocused({required DateTime since}) =>
      _focusedItems(since).watch().distinctRows().map(
        (rows) => rows.map((r) => r.toEntity()).toList(),
      );

  /// Reads the committed rows even while the app's reactive UI is suspended.
  Future<List<Item>> getFocused({required DateTime since}) async =>
      (await _focusedItems(since).get()).map((r) => r.toEntity()).toList();

  SimpleSelectStatement<$ItemsTable, ItemRow> _focusedItems(DateTime since) {
    final focusable = ItemStatus.values
        .where(canHoldFocus)
        .map((s) => s.name)
        .toList();
    final query = _db.select(_db.items)
      ..where(
        (t) =>
            t.focusedAt.isNotNull() &
            t.status.isIn(focusable) &
            (t.completedAt.isNull() | t.completedAt.isBiggerOrEqualValue(since)),
      )
      ..orderBy([
        // Unranked last, spelled portably (no NULLS LAST).
        (t) => OrderingTerm.asc(t.focusRank.isNull()),
        (t) => OrderingTerm.asc(t.focusRank),
        (t) => OrderingTerm.asc(t.focusedAt),
        (t) => OrderingTerm.asc(t.createdAt),
        (t) => OrderingTerm.asc(t.rowId),
      ]);
    return query;
  }

  /// Latest `updatedAt` per Project across its non-trashed Items, open or
  /// done. Creation and completion both stamp `updatedAt`, so this is the
  /// Project's last action activity for stalled-project detection.
  Stream<Map<String, DateTime>> watchProjectActivity() {
    final latest = _db.items.updatedAt.max();
    final query = _db.selectOnly(_db.items)
      ..addColumns([_db.items.projectId, latest])
      ..where(
        _db.items.projectId.isNotNull() &
            _db.items.status.equals(ItemStatus.trashed.name).not(),
      )
      ..groupBy([_db.items.projectId]);
    return query.watch().map(
      (rows) => {
        for (final row in rows)
          if (row.read(latest) != null)
            row.read(_db.items.projectId)!: row.read(latest)!,
      },
    ).distinctDeep();
  }

  /// Open-Item counts per status for every Project, with the same open filter
  /// as [watchForProject]. One grouped stream lets the Projects list render
  /// every tile without a per-Project item query.
  Stream<Map<String, Map<ItemStatus, int>>> watchProjectStatusCounts() {
    final count = _db.items.id.count();
    final query = _db.selectOnly(_db.items)
      ..addColumns([_db.items.projectId, _db.items.status, count])
      ..where(
        _db.items.projectId.isNotNull() &
            _db.items.completedAt.isNull() &
            _db.items.status.equals(ItemStatus.trashed.name).not(),
      )
      ..groupBy([_db.items.projectId, _db.items.status]);
    return query.watch().map((rows) {
      final result = <String, Map<ItemStatus, int>>{};
      for (final row in rows) {
        final projectId = row.read(_db.items.projectId)!;
        final status = row.readWithConverter(_db.items.status)!;
        final byStatus = result.putIfAbsent(projectId, () => {});
        byStatus[status] = (byStatus[status] ?? 0) + (row.read(count) ?? 0);
      }
      return result;
    }).distinctDeep();
  }

  /// Where every Item is, in any status, or every Item of [projectId]. Reads
  /// no titles or notes, so it stays light on a large database.
  Future<List<ItemPlace>> places({String? projectId}) async {
    final items = _db.items;
    final query = _db.selectOnly(items)
      ..addColumns([
        items.id,
        items.status,
        items.completedAt,
        items.areaId,
        items.projectId,
        items.sectionId,
        items.contextId,
      ]);
    if (projectId != null) query.where(items.projectId.equals(projectId));
    return [
      for (final row in await query.get())
        (
          id: row.read(items.id)!,
          status: row.readWithConverter(items.status)!,
          // As in [watchForProject].
          open:
              row.read(items.completedAt) == null &&
              row.readWithConverter(items.status) != ItemStatus.trashed,
          areaId: row.read(items.areaId),
          projectId: row.read(items.projectId),
          sectionId: row.read(items.sectionId),
          contextId: row.read(items.contextId),
        ),
    ];
  }

  /// Deletes the row. Its tag links and checklist cascade; deleting them
  /// explicitly too lets Drift streams over those tables notice (ADR 0010).
  Future<void> delete(String id) => _db.transaction(() async {
    await (_db.delete(_db.itemTags)..where((t) => t.itemId.equals(id))).go();
    await (_db.delete(
      _db.checklistItems,
    )..where((t) => t.itemId.equals(id))).go();
    await (_db.delete(_db.items)..where((t) => t.id.equals(id))).go();
  });

  /// Whether any Item (in any status) still points at [projectId] or
  /// [contextId]. Lets an import Undo keep a Project or Context the user
  /// has started using meanwhile.
  Future<bool> anyReferencing({
    String? projectId,
    String? contextId,
    String? areaId,
    String? sectionId,
  }) async {
    final query = _db.selectOnly(_db.items)
      ..addColumns([_db.items.id])
      ..where(
        projectId != null
            ? _db.items.projectId.equals(projectId)
            : areaId != null
            ? _db.items.areaId.equals(areaId)
            : sectionId != null
            ? _db.items.sectionId.equals(sectionId)
            : _db.items.contextId.equals(contextId ?? ''),
      )
      ..limit(1);
    return (await query.get()).isNotEmpty;
  }

  /// Bulk delete in a single batched transaction. Triaging a large imported
  /// backlog (e.g. thousands of Google tasks) one row at a time is far too
  /// slow; [batch] collapses it into one round trip — the delete counterpart
  /// to [upsertAll].
  Future<void> deleteAll(List<String> ids) async {
    if (ids.isEmpty) return;
    await _db.batch((b) {
      b.deleteWhere(_db.itemTags, (t) => t.itemId.isIn(ids));
      b.deleteWhere(_db.checklistItems, (t) => t.itemId.isIn(ids));
      b.deleteWhere(_db.items, (t) => t.id.isIn(ids));
    });
  }

  /// Marks the row as done. Recurrence rollover is the responsibility of
  /// the `CompleteItem` use case in `lib/application/` — the repo only owns
  /// the persistent write.
  Future<void> markCompleted(String id, DateTime now) async {
    final current = await getById(id);
    // Don't clobber a captured prior status if the row is somehow already
    // done — only remember the status we're completing *from*.
    final prior = (current != null && current.status != ItemStatus.done)
        ? current.status
        : null;
    await (_db.update(_db.items)..where((t) => t.id.equals(id))).write(
      ItemsCompanion(
        status: const Value(ItemStatus.done),
        completedAt: Value(now),
        previousStatus: Value(prior),
        updatedAt: Value(now),
      ),
    );
  }

  /// Completion and its optional successor are one durable change. The
  /// callback supplies recurrence policy from the application layer;
  /// device effects run only after this transaction commits.
  Future<({Item original, Item? successor})?> completeWithSuccessor(
    String id,
    DateTime now,
    Item? Function(Item current) successorOf,
  ) => _db.transaction(() async {
    final current = await getById(id);
    if (current == null ||
        current.status == ItemStatus.done ||
        current.status == ItemStatus.project) {
      return null;
    }
    final planned = successorOf(current);
    // Successor ids are derived from the completed Item (ADR 0020), so a
    // completion after a reopen finds the occurrence the first one created.
    // That occurrence may have become real work: keep it, and report no new
    // successor so an Undo never deletes it.
    final successor = planned == null || await getById(planned.id) != null
        ? null
        : planned;
    await markCompleted(id, now);
    if (successor != null) {
      await upsert(successor);
      // The next occurrence carries the same tags (ADR 0010).
      await _db.customStatement(
        'INSERT OR IGNORE INTO item_tags (item_id, tag_id) '
        'SELECT ?, tag_id FROM item_tags WHERE item_id = ?',
        [successor.id, id],
      );
      _db.notifyUpdates({TableUpdate.onTable(_db.itemTags)});
      // And the same checklist, with every box empty (ADR 0037).
      final lines = await _checklistRows([id]);
      await _db.batch(
        (b) => b.insertAll(_db.checklistItems, [
          for (final line in lines)
            line.copyWith(
              id: checklistSuccessorId(successor.id, line.id),
              itemId: successor.id,
              done: false,
            ),
        ], mode: InsertMode.insertOrIgnore),
      );
    }
    return (original: current, successor: successor);
  });

  /// Applies a widget action and records ownership in the same transaction as
  /// completion/rollover. Only the exact completion can later be undone.
  /// Returns IDs whose device reminders need reconciling, including on replay
  /// after a crash between the database commit and native acknowledgment.
  Future<List<String>> applyWidgetAction({
    required bool today,
    required QueuedInboxAction command,
    required DateTime completedAt,
    required Item? Function(Item) successorOf,
  }) => _db.transaction(() async {
    final id = command.id;
    final receipt = await (_db.select(
      _db.inboxWidgetReceipts,
    )..where((t) => t.itemId.equals(id))).getSingleOrNull();
    final current = await getById(id);
    if (receipt?.token == command.token) {
      if (command.action == InboxWidgetAction.complete && !receipt!.canUndo) {
        return []; // Replayed after an intervening user edit or Undo.
      }
      final successorId = receipt!.successorId;
      if (command.action == InboxWidgetAction.undo &&
          receipt.canUndo &&
          current?.status == ItemStatus.done &&
          (today || current?.previousStatus == ItemStatus.inbox)) {
        await reopen(id, _clock.now());
        if (successorId != null &&
            await _canDiscardWidgetSuccessor(id, successorId)) {
          await delete(successorId);
        }
      }
      return [id, ?successorId];
    }
    if (command.action == InboxWidgetAction.undo ||
        current == null ||
        current.completedAt != null ||
        (today
            ? !canFocus(current) || !isFocusedToday(current, command.at)
            : current.status != ItemStatus.inbox)) {
      return [];
    }
    final completion = await completeWithSuccessor(
      id,
      completedAt,
      successorOf,
    );
    if (completion == null) return [];
    final successorId = completion.successor?.id;
    await _db
        .into(_db.inboxWidgetReceipts)
        .insertOnConflictUpdate(
          InboxWidgetReceiptsCompanion.insert(
            itemId: id,
            token: command.token,
            successorId: Value(successorId),
            canUndo: true,
          ),
        );
    return [id, ?successorId];
  });

  Future<List<ChecklistItemRow>> _checklistRows(List<String> itemIds) =>
      (_db.select(_db.checklistItems)
            ..where((t) => t.itemId.isIn(itemIds))
            ..orderBy([
              (t) => OrderingTerm.asc(t.sortOrder),
              (t) => OrderingTerm.asc(t.id),
            ]))
          .get();

  // Attachments, tag and checklist edits do not update the Item row.
  // A fresh recurrence has no attachments, inherits the original tags and
  // repeats its checklist with nothing ticked.
  Future<bool> _canDiscardWidgetSuccessor(
    String original,
    String successor,
  ) async {
    final attachments =
        await (_db.select(_db.attachments)
              ..where((t) => t.itemId.equals(successor))
              ..limit(1))
            .get();
    if (attachments.isNotEmpty) return false;
    final links = await (_db.select(
      _db.itemTags,
    )..where((t) => t.itemId.isIn([original, successor]))).get();
    final sourceTags = {
      for (final l in links)
        if (l.itemId == original) l.tagId,
    };
    final nextTags = {
      for (final l in links)
        if (l.itemId == successor) l.tagId,
    };
    if (nextTags.length != sourceTags.length ||
        !nextTags.containsAll(sourceTags)) {
      return false;
    }
    final lines = await _checklistRows([original, successor]);
    final source = [
      for (final l in lines)
        if (l.itemId == original) l,
    ];
    final next = [
      for (final l in lines)
        if (l.itemId == successor) l,
    ];
    if (source.length != next.length) return false;
    for (final (i, line) in next.indexed) {
      if (line.done || line.title != source[i].title) return false;
    }
    return true;
  }

  /// Reverses a completion: restores the item to whatever list it was on
  /// before (captured in [Item.previousStatus]), falling back to
  /// `nextAction` for rows completed before this was tracked.
  Future<void> reopen(String id, DateTime now) async {
    final current = await getById(id);
    final restored = current?.previousStatus ?? ItemStatus.nextAction;
    await (_db.update(_db.items)..where((t) => t.id.equals(id))).write(
      ItemsCompanion(
        status: Value(restored),
        completedAt: const Value(null),
        previousStatus: const Value(null),
        updatedAt: Value(now),
      ),
    );
  }

  /// Items finished on or after [since], most recently completed first.
  /// Used by the Review screen's "Completed this week" section.
  Stream<List<Item>> watchCompletedSince(DateTime since) {
    final query = _db.select(_db.items)
      ..where((t) => t.status.equals(ItemStatus.done.name))
      ..where((t) => t.completedAt.isBiggerOrEqualValue(since))
      ..orderBy([(t) => OrderingTerm.desc(t.completedAt)]);
    return query.watch().distinctRows().map((rows) => rows.map((r) => r.toEntity()).toList());
  }

  /// Open appointments (ADR 0016) that started before [startedBefore],
  /// earliest first. Slots differ in length (ADR 0019), so the caller filters
  /// the ones that have ended.
  Future<List<Item>> openAppointmentsStartedBefore(DateTime startedBefore) {
    final query = _db.select(_db.items)
      ..where(
        (t) =>
            t.status.equals(ItemStatus.calendar.name) &
            t.completedAt.isNull() &
            t.isAppointment.equals(true) &
            _dueBefore(t, startedBefore),
      )
      ..orderBy([(t) => OrderingTerm.asc(t.dueAt)]);
    return query.get().then(
      (rows) => _byDueAt(rows.map((r) => r.toEntity()).toList()),
    );
  }

  /// Completed Calendar items scheduled in `[from, to)`, earliest first: the
  /// "previous calendar" the Weekly Review looks back at.
  Stream<List<Item>> watchCompletedCalendar({
    required DateTime from,
    required DateTime to,
  }) {
    final query = _db.select(_db.items)
      ..where(
        (t) =>
            t.status.equals(ItemStatus.done.name) &
            t.previousStatus.equalsValue(ItemStatus.calendar) &
            _dueBefore(t, from).not() &
            _dueBefore(t, to),
      )
      ..orderBy([(t) => OrderingTerm.asc(t.dueAt)]);
    return query.watch().distinctRows().map(
      (rows) => _byDueAt(rows.map((r) => r.toEntity()).toList()),
    );
  }

  /// Candidates for calendar mirror-out. The service checks the current row
  /// before publishing each event.
  Future<List<String>> calendarMirrorCandidateIds() {
    final query = _db.selectOnly(_db.items)
      ..addColumns([_db.items.id])
      ..where(
        _db.items.status.equals(ItemStatus.calendar.name) &
            _db.items.completedAt.isNull() &
            _db.items.dueAt.isNotNull(),
      );
    return query.map((row) => row.read(_db.items.id)!).get();
  }

  /// Items that currently hold a mirrored calendar event id, regardless of
  /// status. Cleanup can look up just the event being reconciled.
  Future<List<Item>> withCalendarEventId({String? eventId}) async {
    final query = _db.select(_db.items)
      ..where(
        (t) => eventId == null
            ? t.calendarEventId.isNotNull()
            : t.calendarEventId.equals(eventId),
      );
    final rows = await query.get();
    return rows.map((r) => r.toEntity()).toList();
  }

  /// Stores (or clears, when [eventId] is null) the mirrored calendar event
  /// id for [id]. A sync-bookkeeping write — deliberately does not touch
  /// `updatedAt` so it is not mistaken for a user edit.
  Future<void> setCalendarEventId(String id, String? eventId) async {
    await (_db.update(_db.items)..where((t) => t.id.equals(id)))
        .write(ItemsCompanion(calendarEventId: Value(eventId)));
  }

  /// Ids of soft-deleted rows awaiting `PurgeTrash`.
  Future<List<String>> trashedIds() async {
    final rows = await (_db.select(_db.items)
          ..where((t) => t.status.equals(ItemStatus.trashed.name)))
        .get();
    return rows.map((r) => r.id).toList();
  }

  Future<List<Item>> allActive() async {
    final rows = await (_db.select(_db.items)
          ..where((t) =>
              t.status.equals(ItemStatus.trashed.name).not() &
              t.status.equals(ItemStatus.done.name).not()))
        .get();
    return rows.map((r) => r.toEntity()).toList();
  }

  /// IDs for the launch reminder pass. Keep past dates in scope so the pass
  /// can cancel stale reminders while preserving unexpired snoozes.
  Future<List<String>> reminderCandidateIds({
    required String importedCalendarIdPrefix,
  }) {
    final items = _db.items;
    final query = _db.selectOnly(items)
      ..addColumns([items.id])
      ..where(
        items.status.isNotIn([ItemStatus.done.name, ItemStatus.trashed.name]) &
            items.completedAt.isNull() &
            (items.dueAt.isNotNull() | items.deferUntil.isNotNull()) &
            items.id
                .substr(1, importedCalendarIdPrefix.length)
                .equals(importedCalendarIdPrefix)
                .not(),
      );
    return query.map((row) => row.read(items.id)!).get();
  }

  /// Ids of every item that is neither finished nor trashed, imported
  /// calendar events included.
  Future<List<String>> openItemIds() {
    final items = _db.items;
    final query = _db.selectOnly(items)
      ..addColumns([items.id])
      ..where(
        items.status.isNotIn([ItemStatus.done.name, ItemStatus.trashed.name]) &
            items.completedAt.isNull(),
      );
    return query.map((row) => row.read(items.id)!).get();
  }

  /// Rows that should survive an export/import round trip. Completed items
  /// are user history, so they belong in backups; trashed items remain
  /// excluded because every user-facing surface treats trash as discarded.
  Future<List<Item>> allRestorable({bool includeTrash = false}) async {
    final query = _db.select(_db.items);
    if (!includeTrash) {
      query.where((t) => t.status.equals(ItemStatus.trashed.name).not());
    }
    return [for (final r in await query.get()) r.toEntity()];
  }
}
