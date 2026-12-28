import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:sqlite3_flutter_libs/sqlite3_flutter_libs.dart';

import '../../core/platform_capabilities.dart';
import '../../domain/entities/entities.dart';
import '../app_data_directory.dart';
import '../sync/alias_moves.dart';
import '../sync/away_journal.dart';
import '../sync/capture_triggers.dart';
import '../sync/sync_tables.dart';
import 'backfill_search_text.dart';
import 'merge_duplicate_contexts.dart';
import 'migrate_date_only_values.dart';
import 'migrate_next_action_due_dates.dart';
import 'tables.dart';

part 'database.g.dart';

@DriftDatabase(tables: [
  Items, Projects, Contexts, Areas, Attachments, Reviews, CalendarMirrors,
  Tags, ItemTags, ImportBatches, InboxWidgetReceipts,
  ReferenceSections, ReferenceFilings, ProjectSections,
  SomedaySections, SomedayFilings, ChecklistItems,
  // Sync engine (ADR 0020).
  SyncState, SyncOutbox, SyncRows, SyncLog, SyncPeers, SyncParked, IdAliases,
  AttachmentFileRemovals, SyncBlobCandidates, SyncAway,
  // AI assistant connector (ADR 0023).
  AssistantClients, AssistantHiddenAreas, AssistantSettings,
  AssistantActivities, AssistantUndoSteps,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase()
    : captureClockSql = wallClockMillisSql,
      super(_openConnection());
  AppDatabase.forTesting(
    super.e, {
    this.captureClockSql = wallClockMillisSql,
  });

  /// SQL for the time the sync capture triggers record with a change
  /// (`capture_triggers.dart`): SQLite's wall clock, or a simulated one in
  /// tests.
  final String captureClockSql;

  @override
  int get schemaVersion => 40;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        // The desktop can quit while the first window is opening. Commit the
        // schema and version together so another launch never sees half a
        // schema with user_version = 0 and tries to recreate its indexes.
        onCreate: (m) => transaction(() async {
          await m.createAll();
          await _createInboxWidgetTriggers();
          await _createAssistantTriggers();
          await customStatement('PRAGMA user_version = $schemaVersion');
        }),
        onUpgrade: (m, from, to) => transaction(() async {
          // v20 → v21: per-project sequential mode. Pure additive column
          // with a `false` default, so every existing project stays parallel.
          if (from < 21) {
            await _addColumnIfMissing(m, projects, projects.sequential);
          }
          // Older import history holds fingerprints only. Leave those receipts absent.
          if (from >= 14 && from < 20) {
            await _addColumnIfMissing(m, importBatches, importBatches.receipt);
          }
          if (from < 18) {
            await m.createTable(referenceSections);
            await m.createTable(referenceFilings);
          }
          // Add before older migrations that read full Item rows.
          if (from < 17) {
            await _addColumnIfMissing(m, items, items.areaId);
          }
          if (from < 19) {
            await _addColumnIfMissing(m, items, items.priority);
          }
          // v21 → v22: sections inside projects (ADR 0015). A new table and a
          // nullable column, so every existing Item stays in no section. The
          // column follows `priority`, matching a fresh install's order.
          if (from < 22) {
            await m.createTable(projectSections);
            await _createIndexIfMissing(projectSectionsProjectId);
            await _addColumnIfMissing(m, items, items.sectionId);
          }
          // v23 → v24: appointments (ADR 0016). Additive with a `false`
          // default, hoisted so the full-row Item helpers below see it;
          // existing Calendar items keep waiting to be checked off.
          if (from < 24) {
            await _addColumnIfMissing(m, items, items.isAppointment);
          }
          // v24 → v25: all-day Calendar items (ADR 0019). Additive with a
          // `false` default, hoisted like isAppointment; every existing
          // Calendar item keeps its time.
          if (from < 25) {
            await _addColumnIfMissing(m, items, items.isAllDay);
          }
          // v29 → v30: manual Today order (ADR 0021). A nullable column, so
          // Today keeps its starred order until the user drags. Hoisted with
          // the other Item column adds and kept last, matching a fresh
          // install's column order.
          if (from < 30) {
            await _addColumnIfMissing(m, items, items.focusRank);
          }
          // v30 → v31: AI assistants (ADR 0023). Which app captured an Item
          // or created a Project: nullable, so every existing row reads as
          // added by the person. Kept after focusRank, as on a fresh
          // install.
          if (from < 31) {
            await _addColumnIfMissing(m, items, items.addedBy);
            await _addColumnIfMissing(m, projects, projects.addedBy);
          }
          // v33 → v34: a Project's default context (ADR 0027). Nullable, so
          // every existing Project has none. Hoisted because the v22 → v23
          // context merge below repoints it.
          if (from < 34) {
            await _addColumnIfMissing(m, projects, projects.defaultContextId);
          }
          // v35: existing projects keep their current sequencing behavior.
          if (from < 35) {
            await _addColumnIfMissing(m, projects, projects.phased);
            await _addColumnIfMissing(m, projectSections, projectSections.oneAtATime);
          }
          // v36 → v37: the day of each date-only value (ADR 0032). Nullable
          // columns, hoisted with the other column adds and kept last, as on
          // a fresh install; filled in at the end of the upgrade.
          if (from < 37) {
            await _addColumnIfMissing(m, items, items.dueDate);
            await _addColumnIfMissing(m, items, items.deferDate);
            await _addColumnIfMissing(m, items, items.recurrenceUntilDate);
            await _addColumnIfMissing(m, projects, projects.dueDate);
          }
          // v25 → v26: sync engine bookkeeping (ADR 0020). New tables only;
          // nothing is recorded until sync is turned on.
          // v26 → v27: sync_state gained the space, device name and
          // location before sync could be turned on, so a v26 sync_state is
          // always empty: recreate it with the new columns.
          if (from == 26) {
            await dropCaptureTriggers(this);
            await m.deleteTable(syncState.actualTableName);
            await m.createTable(syncState);
          }
          if (from < 26) {
            for (final TableInfo table in [
              syncState, syncOutbox, syncRows, syncLog, syncPeers, syncParked,
              idAliases,
            ]) {
              await m.createTable(table);
            }
          }
          if (from < 16) {
            await m.createTable(inboxWidgetReceipts);
            await _createIndexIfMissing(inboxWidgetSuccessor);
            await _createInboxWidgetTriggers();
          }
          // v14 → v15: indexes for the hot Item filters. Index-only: no
          // table is created, altered or rewritten, so every row survives
          // unchanged. `IF NOT EXISTS` keeps a re-run harmless.
          if (from < 15) {
            await _createIndexIfMissing(itemsProjectId);
            await _createIndexIfMissing(itemsStatusCompletedAt);
          }
          // v13 → v14: local import history, committed with imported rows.
          if (from < 14) {
            await m.createTable(importBatches);
            await _createIndexIfMissing(importBatchesFingerprint);
          }
          // v12 → v13: tags, people, and Agendas (ADR 0010). New tables
          // only; no existing row changes.
          if (from < 13) {
            await m.createTable(tags);
            await m.createTable(itemTags);
            await _createIndexIfMissing(itemTagsTagId);
          }
          // v11 → v12: Today focus and per-project review (ADR 0007). Pure
          // additive nullable columns, hoisted with the other column adds so
          // the full-row item helpers below see every current column.
          if (from < 12) {
            await _addColumnIfMissing(m, items, items.focusedAt);
            await _addColumnIfMissing(m, projects, projects.lastReviewedAt);
          }
          // v10 → v11: persist a resumable Weekly Review step.
          if (from < 11) {
            await _addColumnIfMissing(m, reviews, reviews.currentStep);
          }
          if (from < 10) await m.createTable(calendarMirrors);
          // v8 → v9: per-project manual action order. Pure additive column
          // with a `0` default — SQLite ADD COLUMN does not rewrite the
          // table, so every existing row is preserved and reads back `0`,
          // which (with the `projectSortOrder ASC, createdAt ASC` ordering)
          // reproduces the previous createdAt-only project order exactly.
          //
          // Hoisted above every block below: the v6→v7 / v7→v8 helpers do a
          // full-row `select(items)` that maps through the *current*
          // generated `ItemRow`, so every column the build knows about —
          // including this one — must already exist before they run. A user
          // upgrading straight from ≤v8 runs those helpers in the same pass,
          // so the column has to be added first.
          if (from < 9) {
            await _addColumnIfMissing(m, items, items.projectSortOrder);
          }
          // v1 → v2: recurring actions + attachments.
          if (from < 2) {
            await _addColumnIfMissing(m, items, items.recurrence);
            await _addColumnIfMissing(m, items, items.recurrenceInterval);
            await m.createTable(attachments);
          }
          // v2 → v3: remember the pre-completion status so reopening an
          // item restores it to the list it came from.
          if (from < 3) {
            await _addColumnIfMissing(m, items, items.previousStatus);
          }
          // v3 → v4: remember the mirrored calendar event id so calendar
          // sync can update events in place instead of duplicating them.
          if (from < 4) {
            await _addColumnIfMissing(m, items, items.calendarEventId);
          }
          // v4 → v5: recurrence end conditions (until-date / count cap and
          // the completed-occurrence counter that enforces the cap).
          if (from < 5) {
            await _addColumnIfMissing(m, items, items.recurrenceUntil);
            await _addColumnIfMissing(m, items, items.recurrenceCount);
            await _addColumnIfMissing(m, items, items.recurrenceDoneCount);
          }
          // v5 → v6: structured recurrence (weekly by-weekday, monthly
          // Nth-weekday). Existing rows have null qualifiers and keep their
          // original simple cadence behaviour.
          if (from < 6) {
            await _addColumnIfMissing(m, items, items.recurrenceByWeekdays);
            await _addColumnIfMissing(m, items, items.recurrenceMonthlyWeek);
            await _addColumnIfMissing(m, items, items.recurrenceMonthlyWeekday);
          }
          // v6 → v7: derived normalised search column for accent/case-
          // insensitive search. Backfill so existing rows stay searchable
          // immediately instead of waiting until each is next edited.
          if (from < 7) {
            await _addColumnIfMissing(m, items, items.searchText);
            await backfillSearchText(this);
          }
          // v7 → v8: GTD Option A — a next action's only date anchor is
          // `deferUntil`. No schema change; retire stray `dueAt` values from
          // existing next actions (moved to `deferUntil` when free).
          if (from < 8) {
            await migrateNextActionDueDates(this);
          }
          if (from < 10) {
            // Bind legacy ownership to the saved selection before it can
            // change; retain it even if its Item is deleted before syncing.
            await customStatement(
              'INSERT INTO calendar_mirrors '
              '(calendar_id, event_id, item_id, is_current) '
              "SELECT '', calendar_event_id, MIN(id), 1 FROM items "
              'WHERE calendar_event_id IS NOT NULL GROUP BY calendar_event_id '
              'ON CONFLICT (calendar_id, event_id) DO NOTHING',
            );
          }
          // v22 → v23: no schema change. Through 1.0.10 a restore onto a
          // fresh install kept the seeded contexts beside the backup's, so
          // each was listed twice. Merge exact-name duplicates once.
          if (from < 23) {
            await mergeDuplicateContexts(this);
          }
          // v27 → v28: attachment files travel with device sync (ADR 0020
          // §5). Nullable; sync hashes existing files when it next runs.
          if (from < 28) {
            await m.createTable(attachmentFileRemovals);
            await _addColumnIfMissing(m, attachments, attachments.contentHash);
            await _addColumnIfMissing(
              m,
              attachments,
              attachments.fileExtension,
            );
            await _addColumnIfMissing(m, attachments, attachments.localHash);
          }
          // v28 → v29: housekeeping of the sync bookkeeping (ADR 0020 §11).
          if (from < 29) {
            await _addColumnIfMissing(m, syncPeers, syncPeers.appliedHlc);
            await _addColumnIfMissing(m, syncState, syncState.forgotten);
            await m.createTable(syncBlobCandidates);
          }
          // v30 → v31: approved AI assistant apps, device-local.
          if (from < 31) {
            await m.createTable(assistantClients);
          }
          // v31 → v32: hidden Areas, limits and the activity log of AI
          // assistants, all device-local. Nothing is hidden and every
          // approved app keeps asking.
          if (from < 32) {
            await _addColumnIfMissing(
              m,
              assistantClients,
              assistantClients.asksFirst,
            );
            for (final TableInfo table in [
              assistantHiddenAreas, assistantSettings, assistantActivities,
              assistantUndoSteps,
            ]) {
              await m.createTable(table);
            }
            await _createIndexIfMissing(assistantUndoStepsActivity);
            await _createAssistantTriggers();
          }
          // v32 → v33: sections in Someday / Maybe (ADR 0025). New tables
          // only, so every existing Someday item is in no section.
          if (from < 33) {
            await m.createTable(somedaySections);
            await m.createTable(somedayFilings);
          }
          // v35 → v36: when each change waiting to sync was made (ADR 0020
          // §2). Changes already waiting count as made now; opening
          // reinstalls the triggers, which record it from now on.
          if (from < 36) {
            await _addColumnIfMissing(m, syncOutbox, syncOutbox.changedAt);
            await customStatement(
              'UPDATE sync_outbox SET changed_at = $captureClockSql '
              'WHERE changed_at IS NULL',
            );
          }
          // v36 → v37: date-only values get their day, read in this
          // device's zone now (ADR 0032). Last, after every older step that
          // writes dates.
          if (from < 37) {
            await migrateDateOnlyValues(this);
          }
          // v37 → v38: the space this device left, so changes made since
          // are kept for joining it again (ADR 0020 §9). Device-local; a
          // device out of sync before the update left before it existed.
          if (from < 38) {
            await m.createTable(syncAway);
          }
          // v38 → v39: checklists (ADR 0037). A new table only; `[ ]` lines
          // in notes stay there until the person turns them into one.
          if (from < 39) {
            await m.createTable(checklistItems);
            await _createIndexIfMissing(checklistItemsItemId);
          }
          // v39 → v40: merged values the tables do not show (ADR 0020 §3).
          // Null for every row but the links shown under another key.
          if (from < 40) {
            await _addColumnIfMissing(m, syncRows, syncRows.withheld);
            await withholdMovedLinks(this);
          }
          // Commit the version with the schema and backfills. Drift also
          // writes it after onUpgrade returns.
          await customStatement('PRAGMA user_version = $to');
        }),
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
          // Derived from the schema, so kept current on every open.
          await installCaptureTriggers(this);
          await expireAwayJournal(this);
        },
      );

  Future<void> _createInboxWidgetTriggers() async {
    // A subsequent user save (including restore), or a reopen followed by
    // another completion within the same second, takes ownership from Undo.
    // Device bookkeeping only updates calendar_event_id and skips the trigger.
    await customStatement('''CREATE TRIGGER IF NOT EXISTS inbox_widget_reopened
      AFTER UPDATE OF status ON items
      WHEN OLD.status = 'done'
      BEGIN
        UPDATE inbox_widget_receipts SET can_undo = 0 WHERE item_id = NEW.id;
      END''');
    // A successor edited independently is now real work. Preserve it on Undo.
    await customStatement('''CREATE TRIGGER IF NOT EXISTS inbox_widget_successor_edited
      AFTER UPDATE OF updated_at, focused_at, sort_order, project_sort_order, status ON items
      BEGIN
        UPDATE inbox_widget_receipts SET successor_id = NULL WHERE successor_id = NEW.id;
      END''');
  }

  /// Hidden Areas are also matched by name (ADR 0023 §6), so the name follows
  /// a rename, from this device or from sync.
  Future<void> _createAssistantTriggers() =>
      customStatement('''CREATE TRIGGER IF NOT EXISTS assistant_hidden_area_renamed
      AFTER UPDATE OF name ON areas
      BEGIN
        UPDATE assistant_hidden_areas SET name = NEW.name WHERE area_id = NEW.id;
      END''');

  // Resume upgrades interrupted before schema changes were transactional.
  Future<void> _addColumnIfMissing(
    Migrator m,
    TableInfo table,
    GeneratedColumn<Object> column,
  ) async {
    final columns = await customSelect(
      'PRAGMA table_info("${table.actualTableName}")',
    ).get();
    if (!columns.any((row) => row.read<String>('name') == column.name)) {
      await m.addColumn(table, column);
    }
  }

  Future<void> _createIndexIfMissing(Index index) => customStatement(
        index.createStatementsByDialect[SqlDialect.sqlite]!.replaceFirst(
          'CREATE INDEX ',
          'CREATE INDEX IF NOT EXISTS ',
        ),
      );
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    if (Platform.isAndroid) {
      await applyWorkaroundToOpenSqlite3OnOldAndroidVersions();
    }
    final dbFolder = await getAppDataDirectory();
    final file = File(p.join(dbFolder.path, 'cleartray.sqlite'));
    final tempDir = await getTemporaryDirectory();
    // On macOS the sandboxed Caches/<bundle id> folder is not created up
    // front, so make sure it exists before pointing SQLite at it. Mobile
    // temp dirs always exist; leave that path untouched.
    if (isDesktop) await tempDir.create(recursive: true);
    sqlite3.tempDirectory = tempDir.path;
    return NativeDatabase.createInBackground(file);
  });
}
