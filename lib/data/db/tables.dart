import 'package:drift/drift.dart';

import '../../domain/entities/entities.dart';

class ItemStatusConverter extends TypeConverter<ItemStatus, String> {
  const ItemStatusConverter();
  @override
  ItemStatus fromSql(String fromDb) =>
      ItemStatus.values.firstWhere((e) => e.name == fromDb,
          orElse: () => ItemStatus.inbox);
  @override
  String toSql(ItemStatus value) => value.name;
}

class EnergyConverter extends TypeConverter<Energy, String> {
  const EnergyConverter();
  @override
  Energy fromSql(String fromDb) =>
      Energy.values.firstWhere((e) => e.name == fromDb,
          orElse: () => Energy.medium);
  @override
  String toSql(Energy value) => value.name;
}

class ProjectStatusConverter extends TypeConverter<ProjectStatus, String> {
  const ProjectStatusConverter();
  @override
  ProjectStatus fromSql(String fromDb) =>
      ProjectStatus.values.firstWhere((e) => e.name == fromDb,
          orElse: () => ProjectStatus.active);
  @override
  String toSql(ProjectStatus value) => value.name;
}

class ReviewTypeConverter extends TypeConverter<ReviewType, String> {
  const ReviewTypeConverter();
  @override
  ReviewType fromSql(String fromDb) =>
      ReviewType.values.firstWhere((e) => e.name == fromDb,
          orElse: () => ReviewType.weekly);
  @override
  String toSql(ReviewType value) => value.name;
}

class RecurrenceConverter extends TypeConverter<Recurrence, String> {
  const RecurrenceConverter();
  @override
  Recurrence fromSql(String fromDb) =>
      Recurrence.values.firstWhere((e) => e.name == fromDb,
          orElse: () => Recurrence.daily);
  @override
  String toSql(Recurrence value) => value.name;
}

/// Hot filters (schema v15): every project view filters on `project_id`, and
/// the list/count streams filter on `status` + `completed_at`.
@DataClassName('ItemRow')
@TableIndex(name: 'items_project_id', columns: {#projectId})
@TableIndex(name: 'items_status_completed_at', columns: {#status, #completedAt})
class Items extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get notes => text().nullable()();
  TextColumn get status =>
      text().map(const ItemStatusConverter())
          .withDefault(const Constant('inbox'))();
  TextColumn get projectId => text().nullable()();
  TextColumn get contextId => text().nullable()();
  DateTimeColumn get dueAt => dateTime().nullable()();
  DateTimeColumn get deferUntil => dateTime().nullable()();
  TextColumn get waitingOn => text().nullable()();
  TextColumn get energy =>
      text().map(const EnergyConverter()).nullable()();
  IntColumn get timeEstimateMinutes => integer().nullable()();
  BoolColumn get isTwoMin =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get completedAt => dateTime().nullable()();
  TextColumn get previousStatus =>
      text().map(const ItemStatusConverter()).nullable()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  /// Manual order within the owning project (isolated from [sortOrder], the
  /// Do/Engage key). Non-nullable with a `0` default so the v8→v9
  /// `addColumn` backfills every existing row to `0` — equivalent to the
  /// pre-feature `createdAt`-only project ordering until the first reorder.
  IntColumn get projectSortOrder => integer().withDefault(const Constant(0))();
  TextColumn get recurrence =>
      text().map(const RecurrenceConverter()).nullable()();
  IntColumn get recurrenceInterval =>
      integer().withDefault(const Constant(1))();

  /// Recurrence end condition. [recurrenceUntil] stops the series after this
  /// date; [recurrenceCount] caps total occurrences; [recurrenceDoneCount]
  /// tracks how many have completed so the cap can be enforced. Both caps
  /// null = repeats indefinitely.
  DateTimeColumn get recurrenceUntil => dateTime().nullable()();
  IntColumn get recurrenceCount => integer().nullable()();
  IntColumn get recurrenceDoneCount =>
      integer().withDefault(const Constant(0))();

  /// Structured pattern qualifiers. [recurrenceByWeekdays] is a CSV of
  /// weekday ints (1=Mon..7=Sun) for weekly rules; null/empty = anchor's
  /// own weekday. [recurrenceMonthlyWeek] (1..5 or -1=last) +
  /// [recurrenceMonthlyWeekday] express "Nth weekday of month"; both null =
  /// day-of-month. See domain RecurrenceRule.
  TextColumn get recurrenceByWeekdays => text().nullable()();
  IntColumn get recurrenceMonthlyWeek => integer().nullable()();
  IntColumn get recurrenceMonthlyWeekday => integer().nullable()();

  /// Platform event id of the calendar event this item is mirrored to, if
  /// any. Owned by the calendar-sync feature; lets mirror-out update the
  /// same event in place instead of duplicating it on every run.
  TextColumn get calendarEventId => text().nullable()();

  /// Derived, normalised "title\nnotes" for accent/case-insensitive search
  /// (see core/search_text.dart). Never read back into the `Item` entity —
  /// a persistence concern only. Kept in sync exclusively via
  /// `ItemMapper.toCompanion()`, which recomputes it on every upsert; the
  /// partial updates (markCompleted/reopen/setCalendarEventId) don't touch
  /// title/notes, so they correctly leave this untouched.
  TextColumn get searchText => text().withDefault(const Constant(''))();

  /// When the Item was committed to Today (ADR 0007). In Today while this
  /// falls on the current local day; an earlier day means carried over.
  DateTimeColumn get focusedAt => dateTime().nullable()();

  TextColumn get areaId =>
      text().nullable().references(Areas, #id, onDelete: KeyAction.setNull)();
  TextColumn get priority => textEnum<ActionPriority>().nullable()();

  /// The project section this Item is grouped under (ADR 0015). Deleting the
  /// section ungroups its Items rather than deleting them.
  TextColumn get sectionId => text().nullable().references(
    ProjectSections,
    #id,
    onDelete: KeyAction.setNull,
  )();

  /// Attendance-only Calendar item that completes itself once ended
  /// (ADR 0016). Defaults to `false`, so the v23→v24 column add keeps every
  /// existing Calendar item an action that waits to be checked off.
  BoolColumn get isAppointment =>
      boolean().withDefault(const Constant(false))();

  /// Calendar item for a day, not a time (ADR 0019); its day is [dueDate]
  /// (ADR 0032). Defaults to `false`, so the v24→v25 column add keeps every
  /// existing Calendar item timed.
  BoolColumn get isAllDay => boolean().withDefault(const Constant(false))();

  /// The user's manual place in Today (ADR 0021), lowest first. Only read
  /// while [focusedAt] is set; a fresh star clears it so the Item joins the
  /// end of Today. Null for every row the v29→v30 column add touches.
  IntColumn get focusRank => integer().nullable()();

  /// The AI assistant that captured the Item, by its client name ("Claude
  /// Code"; ADR 0023 §7). Null for everything the person added. Synced, so
  /// other devices show where an Inbox item came from.
  TextColumn get addedBy => text().nullable()();

  /// The day of a date-only [dueAt], [deferUntil] and [recurrenceUntil]
  /// (ADR 0032), `YYYY-MM-DD`: the same day in every time zone. The instant
  /// column beside each then holds that day's local midnight where it was
  /// saved, for versions before schema v37, the home-screen widget's quick
  /// checks and `IS NULL` tests; this version reads the day. Null: the
  /// instant is a moment (or there is no value). Empty: written by a version
  /// before v37 and received through sync, so the instant is read as such
  /// versions read it, until this device saves the Item again. Kept last,
  /// matching the v36 → v37 column add.
  TextColumn get dueDate => text().nullable()();
  TextColumn get deferDate => text().nullable()();
  TextColumn get recurrenceUntilDate => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// The lines of an Item's checklist (ADR 0037). Deleting the Item deletes
/// them. One row per line, so two devices can tick different ones.
@DataClassName('ChecklistItemRow')
@TableIndex(name: 'checklist_items_item_id', columns: {#itemId})
class ChecklistItems extends Table {
  TextColumn get id => text()();
  TextColumn get itemId =>
      text().references(Items, #id, onDelete: KeyAction.cascade)();
  TextColumn get title => text()();
  BoolColumn get done => boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  /// [title] normalised for search, as [Items.searchText]. Device-local.
  TextColumn get searchText => text().withDefault(const Constant(''))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('ProjectRow')
class Projects extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get outcome => text().nullable()();
  TextColumn get areaId => text().nullable()();
  TextColumn get status =>
      text().map(const ProjectStatusConverter())
          .withDefault(const Constant('active'))();
  DateTimeColumn get dueAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  /// Last time the Project was marked reviewed in the Weekly Review.
  DateTimeColumn get lastReviewedAt => dateTime().nullable()();

  /// Sequential projects surface only their first open step as a next
  /// action (see `domain/project_sequence.dart`). False = parallel.
  BoolColumn get sequential => boolean().withDefault(const Constant(false))();

  /// The AI assistant that created the Project (ADR 0023 §7), or null.
  TextColumn get addedBy => text().nullable()();

  /// The context new next actions of this Project get (ADR 0027), or null
  /// for none.
  TextColumn get defaultContextId => text().nullable()();
  BoolColumn get phased => boolean().withDefault(const Constant(false))();

  /// The day of a date-only [dueAt], as on Items (ADR 0032).
  TextColumn get dueDate => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Named groups inside one Project (ADR 0015). Deleting the Project deletes
/// its sections.
@DataClassName('ProjectSectionRow')
@TableIndex(name: 'project_sections_project_id', columns: {#projectId})
class ProjectSections extends Table {
  TextColumn get id => text()();
  TextColumn get projectId =>
      text().references(Projects, #id, onDelete: KeyAction.cascade)();
  TextColumn get title => text()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get oneAtATime => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('ContextRow')
class Contexts extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get icon => text().withDefault(const Constant('label'))();
  IntColumn get color =>
      integer().withDefault(const Constant(0xFF6750A4))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('AreaRow')
class Areas extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('AttachmentRow')
class Attachments extends Table {
  TextColumn get id => text()();
  TextColumn get itemId => text()();
  TextColumn get kind => text()(); // image | audio | file
  TextColumn get path => text()(); // relative to app docs dir
  TextColumn get name => text().nullable()(); // optional display name
  IntColumn get sizeBytes => integer().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  // v28, device sync (ADR 0020 §5): the file's SHA-256 (hex), naming its
  // blob in a sync space, and the extension a device stores it under. Null
  // until a device that has the file hashes it.
  TextColumn get contentHash => text().nullable()();
  TextColumn get fileExtension => text().nullable()();
  // Device-local: the SHA-256 of the file at [path], so a changed
  // contentHash (another device's new file under the same id) is fetched.
  TextColumn get localHash => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Files of attachments that a sync removed, waiting to be deleted from
/// this device (ADR 0020 §5). Device-local; filled by a trigger, so rows a
/// cascade removed are caught too.
@DataClassName('AttachmentFileRemovalRow')
class AttachmentFileRemovals extends Table {
  TextColumn get path => text()();

  @override
  Set<Column<Object>> get primaryKey => {path};
}

@DataClassName('ReviewRow')
class Reviews extends Table {
  TextColumn get id => text()();
  TextColumn get type =>
      text().map(const ReviewTypeConverter())();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get completedAt => dateTime().nullable()();
  TextColumn get notes => text().nullable()();
  TextColumn get currentStep => text().withDefault(const Constant('capture'))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Native calendar ownership, retained independently of the Item row.
@DataClassName('CalendarMirrorRow')
class CalendarMirrors extends Table {
  TextColumn get calendarId => text()();
  TextColumn get eventId => text()();
  TextColumn get itemId => text()();
  BoolColumn get isCurrent => boolean().withDefault(const Constant(true))();

  @override
  Set<Column<Object>> get primaryKey => {calendarId, eventId};
}

/// Free-form labels (ADR 0010). Names are unique ignoring case; enforced by
/// the repository with Unicode lowercase (SQLite NOCASE is ASCII-only).
@DataClassName('TagRow')
class Tags extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();

  /// A person: the tag also keeps an Agenda.
  BoolColumn get isPerson => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Item ↔ Tag links. Both sides cascade, so deleting an Item or a Tag never
/// leaves a dangling link.
@DataClassName('ItemTagRow')
@TableIndex(name: 'item_tags_tag_id', columns: {#tagId})
class ItemTags extends Table {
  TextColumn get itemId =>
      text().references(Items, #id, onDelete: KeyAction.cascade)();
  TextColumn get tagId =>
      text().references(Tags, #id, onDelete: KeyAction.cascade)();

  @override
  Set<Column<Object>> get primaryKey => {itemId, tagId};
}

/// Device-local history of successful imports; omitted from portable backups.
@DataClassName('ImportBatchRow')
@TableIndex(name: 'import_batches_fingerprint', columns: {#fingerprint})
class ImportBatches extends Table {
  TextColumn get id => text()();
  TextColumn get fingerprint => text()();

  /// Encoded `ImportHistory` for an undoable import from any source. The SQL
  /// column keeps its legacy name from Mindwtr, the first source to keep
  /// one, so renaming it needs no schema change.
  TextColumn get receipt => text().named('mindwtr_receipt').nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Device-local ownership for the last Inbox widget completion of an Item.
/// This receipt and the completion commit together, so replay and Undo also
/// work after a process restart.
@DataClassName('InboxWidgetReceiptRow')
@TableIndex(name: 'inbox_widget_successor', columns: {#successorId})
class InboxWidgetReceipts extends Table {
  TextColumn get itemId =>
      text().references(Items, #id, onDelete: KeyAction.cascade)();
  TextColumn get token => text()();
  TextColumn get successorId => text().nullable()();
  BoolColumn get canUndo => boolean()();

  @override
  Set<Column<Object>> get primaryKey => {itemId};
}

@DataClassName('ReferenceSectionRow')
class ReferenceSections extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('ReferenceFilingRow')
class ReferenceFilings extends Table {
  TextColumn get itemId =>
      text().references(Items, #id, onDelete: KeyAction.cascade)();
  TextColumn get sectionId =>
      text().references(ReferenceSections, #id, onDelete: KeyAction.cascade)();
  @override
  Set<Column<Object>> get primaryKey => {itemId};
}

/// Sections of the Someday / Maybe list (ADR 0025). A namespace of their
/// own: "Books" here and "Books" in Reference are two sections. Ids are the
/// lowercase names, as Reference's are, so two devices that name the same
/// section meet in one row.
@DataClassName('SomedaySectionRow')
class SomedaySections extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// The Someday section an Item is in, if any: one per Item.
@DataClassName('SomedayFilingRow')
class SomedayFilings extends Table {
  TextColumn get itemId =>
      text().references(Items, #id, onDelete: KeyAction.cascade)();
  TextColumn get sectionId =>
      text().references(SomedaySections, #id, onDelete: KeyAction.cascade)();
  @override
  Set<Column<Object>> get primaryKey => {itemId};
}

/// AI assistant apps the person approved on this device (ADR 0023 §3).
/// Device-local: a grant belongs to the computer whose app was approved.
@DataClassName('AssistantClientRow')
class AssistantClients extends Table {
  /// The client key: `clientInfo.name` and the helper's parent executable
  /// path, joined (see `AssistantClientKey`).
  TextColumn get clientKey => text()();
  TextColumn get name => text()();
  TextColumn get parentPath => text().nullable()();

  /// An `AssistantAccess` name.
  TextColumn get access => text()();
  DateTimeColumn get approvedAt => dateTime()();
  DateTimeColumn get lastUsedAt => dateTime().nullable()();

  /// False once the person chose not to be asked about this app's changes
  /// (ADR 0023 §5). Every approval starts with asking.
  BoolColumn get asksFirst => boolean().withDefault(const Constant(true))();

  @override
  Set<Column<Object>> get primaryKey => {clientKey};
}

/// Areas the person hid from every AI assistant on this device (ADR 0023
/// §6). No reference to `areas`: a row must outlive its Area, because what
/// was in a deleted Area must not become visible by itself.
@DataClassName('AssistantHiddenAreaRow')
class AssistantHiddenAreas extends Table {
  TextColumn get areaId => text()();

  /// The Area's name, kept current by a trigger. An Area with this name
  /// counts as hidden too, as when a restore or sync brings it back under
  /// another id.
  TextColumn get name => text()();

  @override
  Set<Column<Object>> get primaryKey => {areaId};
}

/// The other limits on AI assistants (ADR 0023 §6), by name. Device-local.
@DataClassName('AssistantSettingRow')
class AssistantSettings extends Table {
  TextColumn get name => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {name};
}

/// What AI assistants read and changed on this device (ADR 0023 §7). Kept 30
/// days. Holds structured data; the UI puts it into words.
@DataClassName('AssistantActivityRow')
class AssistantActivities extends Table {
  @override
  String get tableName => 'assistant_activity';

  IntColumn get id => integer().autoIncrement()();

  /// An `AssistantClientKey` value.
  TextColumn get clientKey => text()();

  /// The MCP tool's name.
  TextColumn get tool => text()();

  /// The latest call the row stands for.
  DateTimeColumn get at => dateTime()();

  /// How many reads the row stands for.
  IntColumn get calls => integer().withDefault(const Constant(1))();

  /// An `AssistantActivityState` name.
  TextColumn get state => text()();

  /// JSON: what was asked, never what was found.
  TextColumn get detail => text()();
}

/// What undoing an `assistant_activity` row takes, one step per change.
/// Apart from it, so listing the activity does not read them.
@DataClassName('AssistantUndoStepRow')
@TableIndex(name: 'assistant_undo_steps_activity', columns: {#activityId})
class AssistantUndoSteps extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get activityId => integer().references(
    AssistantActivities,
    #id,
    onDelete: KeyAction.cascade,
  )();

  /// An encoded `AssistantUndoStep`.
  TextColumn get step => text()();
}
