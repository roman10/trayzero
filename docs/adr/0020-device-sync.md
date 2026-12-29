# ADR 0020 — Device sync through storage the user controls

- Status: Accepted (phase 1 built)
- Date: 2026-12-05
- Amended by: ADR 0032 (a date without a time is a day)
- Builds on: ADR 0006 (automatic folder backups), ADR 0013 (backup restore
  and context identity), ADR 0018 (no Trayzero server holds task data).

## Context

People use Trayzero on more than one device: an iPhone and an Android phone,
a phone and a Mac, a phone and a Linux or Windows desktop. Today the only way
to move data between them is a backup and a manual restore. Restore updates
matching rows and never deletes, so it cannot keep two devices in step.

Constraints:

- **Privacy promise.** The listings and privacy policy say task data never
  leaves the device unless the user sends it, and that Trayzero runs no cloud
  sync. Sync must keep the data under the user's control.
- **Free, self-hosted.** Sync is free. Trayzero provides no hosted service for
  it. Paid tiers and a managed relay are a separate, later decision; this
  design must not rule them out.
- **F-Droid build.** The FOSS variant cannot ship proprietary SDKs.
- **Every platform.** iOS, Android, macOS, Windows and Linux, with the
  iPhone ↔ Android pair as the hardest case: iCloud Drive does not reach
  Android, and no single folder provider works well on both.
- **Mobile lifecycles.** No always-running service. Sync happens while the app
  is in use, like ADR 0006's folder backups.
- **The schema has no sync metadata.** Ids are random UUID text, which is
  enough for identity. Only Items and Projects carry `updatedAt`; nothing
  records deletions.

## Decision

Sync has two layers: a **sync engine** that records and merges changes, and
**transports** that move encrypted files between devices. The engine never
depends on the transport.

### 1. What syncs

Synced tables: `items`, `projects`, `project_sections`, `contexts`, `areas`,
`attachments` (row and file), `reviews`, `tags`, `item_tags`,
`reference_sections`, `reference_filings`, `checklist_items` (ADR 0037).

Device-local, never synced:

- Tables: `calendar_mirrors`, `import_batches`, `inbox_widget_receipts`.
- Columns: `items.calendar_event_id` (a device calendar's event id),
  `items.search_text` (derived; recomputed on apply), `attachments.path`
  (a local file location).
- SharedPreferences (Today opt-in, appearance, backup folder, reminders
  settings), scheduled notifications, widget state.

Synced settings may come later as their own small table.

### 2. Change capture

Schema v26 adds sync tables and leaves the domain tables unchanged
(`lib/data/sync/sync_tables.dart`):

- `sync_outbox(seq, table_name, row_id, kind, changed_columns, changed_at)`
  — filled by SQLite `AFTER INSERT/UPDATE/DELETE` triggers on every synced
  table. The update trigger lists only columns where `OLD.c IS NOT NEW.c`,
  so the mappers' whole-row upserts record only real changes; a changed
  primary key is recorded as a delete of the old row and an insert of the
  new one. `changed_at` is when the change was made (schema v36, below).
- `sync_rows(table_name, row_id, hlc, deleted, field_clocks, withheld)` — merge state
  of every synced row: the hybrid logical clock (HLC) stamp of its last
  insert or delete, and a JSON map of the stamps of fields changed since. One
  row per entity, not one per field. `withheld` (schema v40) holds merged
  values the domain tables do not show (§3, *Merged state and what the tables
  show*).
- `sync_log(seq, payload, published)` — this device's own segments.
- `sync_peers(device_id, applied_seq)` — how far each other device's log has
  been applied.
- `sync_parked(payload)` — remote changes this app version cannot apply yet
  (§6).
- `sync_state` — one row: this device's id, whether sync is on, its HLC, and
  an `applying` flag. The triggers record only while sync is on and
  `applying` is off, so applying remote changes does not echo them back.
- `id_aliases(table_name, from_id, to_id)` — forwarding addresses left by
  merging duplicates (§3). It syncs like user data.
- `sync_away(id, space_id, left_at)` — one row while this device is out of
  a space it left (schema v38, §9). While it exists and `sync_state` does
  not, the triggers keep recording into `sync_outbox`, so the changes made
  since leaving can go out when the device joins that space again.
  Device-local, not in backups.

`SyncSchema` (`synced_schema.dart`) declares which tables sync, their
device-local columns and every reference between synced rows. It reads
columns and keys from the Drift schema, so a column added later syncs without
further work. Opening sync fails if a table is declared neither synced nor
device-local, and a test fails if a foreign key is not declared as a
reference with the same action.

Triggers, not repository code, are the capture point, so every write path
(editor, Clarify, importers, restore, migrations, widgets, notification
actions) is covered without changes. Their SQL is generated from
`SyncSchema` and reinstalled on open whenever it differs. Nothing is
captured until sync is turned on (or after leaving a space, while
`sync_away` exists, §9); turning it on records every existing row once.

Draining the outbox stamps each changed row with an HLC (wall-clock
milliseconds, a counter and the device id; monotonic on this device), reads
the row's current values and appends one **op**: an insert carrying every
synced column, an update carrying the changed ones, or a delete. Ops carry
SQLite storage values by SQL name, not domain entities, so a device can
carry columns and tables it does not know. Drained ops form one segment in
`sync_log`.

**Stamped when made, not when sent (schema v36, 2026-12-20).** The drain
runs only inside a sync, and stamped with the time of the drain an edit
made offline on Monday and sent on Wednesday beat one made elsewhere on
Tuesday, on every device; so did edits from widgets and notification
actions made while the app was closed. The triggers now record SQLite's
wall clock in Unix milliseconds in `changed_at` (plain SQL, so every
connection that writes the database records it, whatever opened it), and
the drain stamps each op with `Hlc.send(last stamp, changed_at)`:

- *Never backwards.* The stamp is later than every stamp this device issued
  or read before. A sync logs local changes before it applies remote ones,
  so every change waiting in the outbox was made after everything the
  device had read: an edit made after reading a change stamped by a clock
  that runs ahead still wins over it (the far-future rule is unchanged).
  So the time only matters between the last sync and the next: an edit made
  long after the last sync keeps its own time; one made just after it, or
  under a clock that was behind, is stamped just after what was read.
- *Never later than now.* `changed_at` is capped at the drain's time, so a
  clock set back since the edit cannot stamp it ahead of the device's time;
  a wrong clock does what it did before and no more.
- *Folding.* Several changes to one row still become as few ops as their
  times allow, with the row's current values: an insert stamped when the
  row was made, then one update per time for the columns edited after it,
  each stamped when it was last edited (so a deterministic repeating
  successor made on Monday and renamed on Wednesday does not bring Monday's
  other fields in at Wednesday's stamp). Ops are stamped in time order, a
  row's insert before its updates; a column edited twice keeps the last
  edit's time.
- *Upgrade.* Changes waiting when the app updates get the migration's time,
  which is what they would have been stamped with soon after anyway; a
  change without a time counts as made at the drain.

The ops and segments are as before: only the stamps' times differ, so
1.0.12 and later read and merge them unchanged.

### 3. Merge rules

- **Fields: last writer wins per field.** A remote field value is applied when
  its HLC is greater than the field's stored clock. Two devices editing
  different fields of one Item (title on one, context on the other) both keep
  their edit.
- **Deletes win over edits.** A delete removes the row, and field edits
  to that id are not shown afterwards. Only an insert, which carries the whole
  row, with a later stamp than the delete brings the id back (Undo of a
  completion deletes the successor; completing again recreates the same
  deterministic id, below). User-facing deletes are already soft (Trash), so
  a permanent delete is otherwise final. Foreign-key cascades of a remote
  delete are not sent: every device derives them.
- **An insert of a row a device still holds** (added 2026-12-20). The row's
  stamp is the one of its *last* insert, also where the row never went:
  saving an Item's tags deletes and inserts its links, which reaches others
  as one insert of a link they hold, and so does completing a repeating Item
  again after Undo. Before, such an insert left the row's stamp as it was,
  and three devices could part for good: a link L on A, B and C; C deletes
  it (t5) but is heard of late; A saves the tags keeping L (t6). B takes A's
  insert of a row it holds, then C's delete (t5 is later than L's old
  stamp) and drops L; A and C keep it (t6 beats t5). Now B takes t6 as L's
  stamp and C's delete loses there too. Fields keep their own clocks where
  they changed after t6 (`RowState.insertedAgain`), and every other field
  takes the insert's value, which only an insert carrying every column
  gives: so the stamp moves only for such an insert, as this version and
  later ones send. An insert from a version without some column (1.0.12,
  schema v33, lacks the newest Project and section columns) leaves the
  stamp, so no clock moves past a value it did not bring; the three-device
  split stays possible for those, and for devices still on 1.0.12, which
  never move the stamp.
- **Link rows** (`item_tags`, `reference_filings`) use the joined key as the
  row id, so adding and removing a link is an ordinary insert or tombstone.
- **Order of arrival (causal delivery).** Each segment lists, for every
  other device, the last of its segments the writer had applied. A reader
  applies a device's segments in order, and each only once it holds those
  dependencies, so a change never arrives before a row it refers to. Ready
  segments are applied in stamp order in one transaction with
  `PRAGMA defer_foreign_keys = ON`. The merge itself does not depend on
  order: field stamps decide.
- **Merged state and what the tables show** (added 2026-12-27, schema v40).
  The merge decides on the *merged state*: for each row the last insert or
  delete, for each field the last value, by stamp alone. Some merged states
  cannot be shown (the next bullets say which). What the tables show is then
  **derived** from the whole merged state, and what is not shown as merged is
  kept in `sync_rows.withheld`, never dropped. Two devices that read the same
  changes hold the same merged state in whatever order they came, so they
  show the same.
  - *Before*, a repair or a foreign-key cascade wrote over the merged value
    and left its stamp, so the result depended on what a device had seen on
    the way. A tags an Item while C deletes it, and B, unaware, makes the
    same Item again (a repeating Item's successor): the Item survives, but C,
    which saw it deleted first, had lost the link for good. The same for a
    Today focus cleared under a status that later gave way, a section, a
    Project brought back by a restore, and a tag link whose merged-away
    original was deleted.
  - *Deriving* (`Reconciler.derive`) goes through the tables parents first and
    looks only at rows with something withheld and rows that break a rule. It
    runs, with capture paused, after every sync that applied or logged
    anything: also after local changes only, because an Item made again here
    shows what others added to it meanwhile. Removing a row
    (`Reconciler.remove`) first withholds what the rows referring to it hold.
  - *Withheld* is, for a live row, the columns shown with another value, or
    the whole row when it is not shown. For a deleted row it is the edits
    stamped after the delete: they stay lost unless an insert stamped between
    the two arrives, which other devices may have read before the edit.
  - *A person's change settles what they saw.* Where someone changes an Item's
    status while its focus is withheld, or its Project while its section is,
    the change carries the empty focus or section too
    (`SyncedTable.governs`), so a value nobody saw does not appear later.
    Other edits leave what is withheld alone, so a change of the title does
    not undo a move made elsewhere.
  - *Kept for good.* A row whose parent was deleted stays withheld, also when
    the parent's delete is forgotten (§11), and goes into snapshots: devices
    forget at different times, so dropping it there would let them differ if
    the parent came back. Only rows added elsewhere before that device read
    the delete are left like this; the deleting device sends deletes for the
    ones it knew. An attachment withheld this way gives up its local file, and
    its blob after §13's 14 days.
  - *Other versions.* Segments and snapshots carry merged values in the ops
    they always had, so earlier versions read them, but a space with a device
    before v40 can still part as before. The upgrade does not mend rows that
    parted earlier: they agree again when the field is next edited, the row is
    made again, or the device starts from a snapshot that has it.
- **References.** Merging can still leave a row pointing at a row another
  device deleted (an Item added to a Project deleted elsewhere). A reference
  to a missing row is shown empty, or its row is not shown, as the reference
  declares, mirroring what the local delete does (a Project's Items keep no
  Project and no section). An Item shows a section only of the Project it
  shows.
- **Name identity.** Two devices can each create `@home` offline. After apply,
  contexts with the same name (ADR 0013) and tags with the same name ignoring
  case (ADR 0010) merge. Under sync the survivor is the **lowest id**, not the
  context with most Items: every device must pick the same survivor even
  before it has seen every change. Restore and upgrades keep the most-used
  rule. A merge records a forwarding address in `id_aliases` and deletes the
  merged-away row; both sync. Every device shows references to it as
  references to the survivor, from the address, and withholds the original:
  an edit made elsewhere before the merge (an Item put in the merged-away
  context) still lands on the survivor, and a concurrent edit of the same
  field is not overwritten by the move. A link is shown under the survivor's
  key while any link sent under it or under a merged-away key is live;
  removing it by hand deletes all of those.
- **Repeating actions.** Completing a repeating Item creates its next
  occurrence with a **deterministic id** (UUIDv5 of the completed Item's id;
  an Item has at most one successor) instead of a random one. If two devices complete the
  same occurrence offline, they create the same successor and it merges, not
  duplicates.
- **Invariants.** A merged row can combine fields no single device wrote
  together (a Today focus from one device, a move to Someday from another).
  The focus is withheld while the merged status cannot hold one, and shown
  again if a later merge brings one that can. Search text is recomputed for
  the Items written.
- **Manual order.** `sortOrder`, `projectSortOrder` and section order stay
  integers merged per field, with ties broken by id. Two devices reordering
  the same list offline get a stable but possibly mixed order. Fractional
  order keys are deferred until this is shown to matter.

### 4. Device effects after apply

Applying remote changes is a data write like an import. A sync reports the
rows it wrote or removed (`SyncChanges`), and `RunSync` hands them to
`ApplySyncEffects`:

- **Reminders** for the Items written or removed are re-armed by the launch
  re-arm's rules (`RearmItemReminders.forItems`): scheduled, moved or
  cancelled to match edits, completions and deletions made elsewhere. A
  snooze set on this device stays while the date it delays is still past,
  and gives way when another device moves that date ahead. Events imported
  from a calendar get none. Reminders stay per device: each device
  schedules its own. Only Items whose reminder fields changed are touched
  (`SyncChanges.itemsBefore` holds the Items the incoming changes name as
  they were; `reminderInputsChanged` compares): every schedule or cancel
  rewrites the platform's whole saved schedule, so re-arming every row a
  snapshot or a join wrote would grow quadratically.
- **Calendar mirror, widgets, folder backup** need no call: they follow
  Drift change streams, and a sync notifies the tables it changed like any
  local write, and the tables referring to them, which SQLite's own
  foreign-key actions may have changed. Each device publishes to its own device calendar (the event
  id is a device-local column).

A failure in the effects does not fail the sync: the changes stand
(`SyncResult.effectsFailed`), and the next launch re-arms every reminder.

### 5. Sync space and log format

A **sync space** is a directory the devices share:

```
Trayzero Sync/
  space.json                  layout format, space id, key check (plain JSON)
  devices/<deviceId>/
    device.tzdev              name, platform, last seen, segments applied
    log-<seq>.tzlog           op segments, immutable once published
    snapshot-<n>.tzsnap        full merged state + per-device positions (§12)
  blobs/<keyed hash>          attachment files
```

Everything but `space.json` is sealed with the space's key (§7).
`SyncSpace` (`lib/data/sync/sync_space.dart`) owns this layout; it opens a
space only with the right key and, for a device already in a space, only that
space. A device rewrites its record when its name or applied positions change,
and otherwise hourly, so idle devices do not churn a folder sync tool.

Problems a person can act on are `SyncProblem`s
(`lib/domain/sync/sync_problem.dart`): no space here, a space already here,
wrong key, missing key, another space, a newer format, a damaged file. The
Sync settings turn each into a message and a repair.

- **Each device writes only its own directory** (and new blobs, whose names
  are their content hashes). No two devices write the same file, so the
  storage needs no locking and folder tools never create conflict copies.
- Files are written to a hidden temporary name and published by rename after
  the write closes, as in ADR 0006.
- **Snapshots** (§12) let a new or long-absent device start without every
  log ever written, and let devices remove the segments a snapshot covers.
  Segments, snapshots and blobs are all removed by housekeeping (§11 to §13),
  and only ever by the device that owns the file (blobs: any device, by the
  rule in §13).
- **Attachments** gain synced `content_hash` (SHA-256 of the file) and
  `file_extension` columns (schema v28); `path` stays device-local, with
  `local_hash`, the hash of the file this device holds there. A restore
  that rewrites a row clears all three, so the new file is hashed again.
  `SyncAttachments`, run by every sync:
  - hashes files this device has but has not hashed (existing files,
    restores, imports) before logging, so the hashes go out with its changes;
  - uploads the blobs the space lacks, sealed like every file and named by
    an HMAC of the hash under a key derived from the space key, so the
    folder's host cannot test for a file it knows; equal files are one blob.
    Files over 64 MiB stay on their device for now (each is sealed whole in
    memory);
  - downloads every file this device lacks, or holds older content of
    (`local_hash` differs), as soon as its blob is there
    (not on demand: backups made on any device stay complete), checks it
    against the hash, and stores it as `attachments/synced/<sha256><ext>`,
    named by content, never by ids another device chose; a blob not there
    yet is fetched at a later sync, one that does not open is removed so a
    device holding the file writes it again, and backups leave out an
    attachment whose file has not arrived;
  - deletes the files of attachments a sync removed. A trigger records the
    path of every attachment row deleted while applying, cascades included
    (`attachment_file_removals`, device-local); a file another attachment
    still uses stays, here and when deleting locally.
  Failures with files never fail the sync; they are tried again next time.
  Blobs no attachment uses any more are left for housekeeping.

**One device id per copy of the database.** An OS backup restored to a new
phone, a cloned disk, or an older backup restored to the same phone carries
the database and with it the device's sync id and log. Two copies writing
under one id would replace each other's segments, and devices that applied
the first version would never see the second. So every sync starts with a
cheap check (`DeviceIdentity`): the space must hold nothing past this
device's last logged segment, and its last published segment as logged.

- Its own segments gone from the space (a folder cleaned up): they are
  published again under the same id, which is safe.
- Anything else (the space is ahead, or holds a different or damaged last
  segment): the device takes a new id (`SyncStore.reidentify`). The old id
  becomes a peer, read from the start like any other device, so what either
  copy wrote under it is applied. Readers stop at a gap, so the old id's
  log must stay unbroken: its own segments missing or damaged there are
  written back first (content any reader may already have). From the first
  segment another copy replaced, its logged segments are stamped again
  under the new id (same clock times, new node; a moved change could win a
  same-millisecond tie it lost before, accepted) and published as its first
  segments, depending on the old id's kept ones. Field clocks are kept, so
  nothing newer is overwritten. Before publishing, a logged segment the
  space already holds is compared too, so a copy never writes over another
  copy's segment; a segment written but not marked published (a sync cut
  short) is recognized as its own.

The old id's record stays in the space as a device last seen before the
split; the Sync settings can offer to forget devices not seen for a long
time. Pruning must drop a segment from `sync_log` when it removes it from
the space, so a pruned segment is never taken for one a copy replaced:
`dropLogThrough` does so, and the missing-segment check starts at the first
segment still logged.

### 6. Version skew

Ops name columns and tables, so they survive schema changes. A device on an
older app version parks (`sync_parked`) what it cannot store: an unknown
table, an unknown column, or a value of the wrong type or that a column's
converter does not know (a new enum value, which the converter would
otherwise read as its fallback). An insert missing a required column is
parked whole; otherwise only the unreadable fields are, and the rest
applies. An update to a row the device has never received waits in the same
place for its insert. Parked changes are retried on every sync, so an app
update applies them. `space.json` will carry a log format version; a segment
in a newer format (`SyncFormatException`) stops sync until the app is
updated.

### 7. Encryption and pairing

Every file in a sync space is encrypted, also on a self-hosted server: a
"self-hosted" folder often sits on someone else's cloud, and it keeps a later
hosted option able to store data it cannot read.

- Creating a space generates a random 256-bit **sync key** (`SyncKey`).
  Files use XChaCha20-Poly1305 with a random 24-byte nonce per file, through
  the pure-Dart `cryptography` package (allowed in the F-Droid build). A
  sealed file is `TZS` + a format byte, the nonce, the ciphertext and the tag.
  The space id and the file's path are authenticated with it
  (`SpaceCipher`), so a file copied over another (an old segment in place of
  a new one) or from another space does not open.
- The key's text form is `TZ1-` and Crockford base32 in groups of five, with
  a two-byte checksum so a typo is caught before the key is tried; case,
  spaces, dashes and O/I/L for 0/1 are forgiven. The QR code carries the
  same text.
- A second device joins by choosing the same folder or WebDAV account and
  **asking to join through it** (pairing): nothing to type or scan.
  1. The new device writes `pairing/<id>/request.json`: its name, an
     ephemeral X25519 public key and a commitment to a random nonce.
  2. A member (any device in the space, showing its join requests) answers
     with its own X25519 key and nonce, once per request.
  3. The new device takes the first answer and reveals its nonce. Both show
     a six-digit code hashed from both keys and both nonces.
  4. When the person sees the same code on both and approves on the member,
     the member seals the space key for the new device (X25519, HKDF-SHA256
     over the transcript, XChaCha20-Poly1305 with the transcript as
     associated data). The new device opens the space with it and joins.
  The folder's host can read and replace these files, so the code is what
  makes pairing safe. The new device commits to its nonce, name and
  platform before it sees an answer, and a member holds that commitment
  before it picks its own nonce, so each side's random part is fixed before
  a party in the middle must commit to its own: the two codes it produces
  match only by chance (one in a million, each try needing the person to
  approve), and the person sees codes that differ. A low-order X25519 key
  is refused. Each member declines in its own file, so only the chosen
  member's answer settles a request. Requests are answered for 15
  minutes; request folders older than a day are removed by members. The
  pairing files are the only plain files besides `space.json`, and hold the
  asking device's name but no data. Protocol: `domain/sync/pairing.dart`;
  files: `SpacePairing`; use cases: `RequestToJoin`, `ListJoinRequests`,
  `AnswerJoinRequest`.
- Scanning a QR code or pasting the key as text stays as the fallback, for
  a device joining when no other is at hand (`JoinSyncSpace`). The key
  reaches `JoinSyncSpace` the same way however it came (see **The key as a
  QR code** below).
  `space.json` holds a sealed known value, so a wrong key fails at once and
  joining with it changes nothing.
- The key is stored in the platform keystore (Keychain / Android Keystore /
  desktop secure storage) behind the `SecretStore` port, one entry per space,
  and never in the database, backups or logs (`KeystoreSecretStore`, over
  `flutter_secure_storage`). On iOS it is `…ThisDeviceOnly`, so it stays
  out of backups; macOS uses the login keychain (the data protection
  keychain needs development signing); an Android key that no longer opens (an app
  backup restored onto another phone) reads as absent. Either way a restored
  device reports a missing key and joins again. `sync_state` keeps the space id
  and the device's name (schema v27 recreated the never-used v26
  `sync_state` with these columns and the location). Settings can show it
  again as a QR code or text, with a prompt to save it: losing every device and
  the key means the space cannot be read.

### 8. Transports

A transport lists, reads, writes (temporary name plus rename) and deletes
files in the space.

- **Folder.** iOS uses a bookmark from the folder-backup picker, with
  coordinated reads and writes that download files a provider has evicted
  (iCloud Drive placeholders are listed under their real names). Android uses
  the folder-backup picker's persisted Storage Access Framework tree URI.
  Both run natively behind the `app.cleartray/sync_folder` channel
  (`ChannelSyncStorage`). Desktops read and write with `dart:io`
  (`IoSyncStorage`); macOS keeps the sandboxed folder as a security-scoped
  bookmark (`app.cleartray/folder_grant`), Windows and Linux as a path.
  Intended for Syncthing, Nextcloud desktop clients, and iCloud Drive between
  Apple devices.

  A `SyncLocation` (`lib/core/sync_location.dart`) records how this device
  reaches its space and is kept in `sync_state`; `SyncLocations` opens it as
  `SyncStorage`. Paths are plain `/`-separated names (no `..`, no hidden
  names), checked in Dart and natively. Hidden files are never listed, so
  temporary files of this app and of folder tools stay invisible. A grant
  that stops working (folder moved or deleted, permission revoked) raises
  `SyncLocationUnavailable`: the person chooses the folder again. Folder
  backup may share the same grant, so leaving sync releases it only when
  backup does not use it.
- **Local Wi-Fi.** Trayzero on macOS, Linux, iOS, or Android hosts a dedicated
  space in its app data. Android and iOS can join on the same local network. The host
  advertises a stable ID through Bonjour or Android Network Service Discovery,
  and clients resolve that ID again when no address they know answers quickly
  (about 300 ms). A paired client tries all its addresses at once with a bare
  TLS handshake that checks the host's certificate, then sends each request
  only to the first address that passes. Pairing sends its one-use invitation
  to one address at a time: when the code lists several, the client first
  races the same handshake across them and dials the first that passes, and
  keeps the code's order when none does (iOS fails every connection while it
  asks for local network access, and the request itself retries). The pairing
  QR supplies direct private IPv4 addresses when discovery is blocked.
  On phones, **Show a QR code** starts hosting and **Scan a QR code** joins an
  existing host.

  A Linux computer only hosts, on every interface as a Mac does, and is
  announced through Avahi. Without Avahi, pairing still works from the QR, but
  a phone can't find the computer after its address changes. A firewall has to
  let TCP port 43871 through. Its host ID starts with `linux-`, so clients
  don't try Bluetooth, which only Macs offer. Versions up to 1.0.14 don't know
  the prefix: they pair and sync, but call the computer a Mac in places and may
  offer Bluetooth when it can't be reached.

  Pairing uses a versioned QR carrying the host ID, local endpoint, server
  certificate fingerprint and a short-lived invitation
  (`trayzero-lan://pair/v1?endpoint=…&pin=…&host=…&token=…`; `/v2` has no
  endpoint, for a Bluetooth-only Mac). A host that listens on more than one
  network adds `alt`: its other addresses, comma-separated, on the
  endpoint's port, at most three. `endpoint` stays the preferred address.
  Link-local addresses (`169.254.x.x`) are left out (`pairingEndpoints`):
  an iPhone charging from a Mac lists its USB link as `en*`, other devices
  practically never reach a host there, and one in `alt` would make a code
  versions before 1.0.13 can't read. The host still listens on them, and
  one is the endpoint only when the host has no other address.
  Readers ignore parameters they don't know and skip an `alt` address that
  isn't a private IPv4 address; the pin decides which host answers either
  way. Versions before 1.0.13 reject any parameter they don't know, so `alt`
  appears only when there is a second address; they call such a code not a
  pairing code, and pair once updated. The client pins the
  certificate before sending the invitation. An authorized exchange returns
  the space key and a separate revocable credential for that peer. The
  credential and space key live in the platform keystore. The same encrypted
  space format, atomic file operations and merge rules apply. Each client joins
  by merging existing data. The QR can also update the endpoint for an
  existing peer, after authenticating the same host and space.
  A client that leaves while its host is unreachable keeps the old credential
  in the keystore until it pairs with that host again. The pairing request then
  carries it, and the host removes the old peer in the same write that adds the
  new one. A credential the host doesn't recognize is ignored, so a device can
  only replace its own entry.
  The client remembers the last four addresses used for a successful Wi-Fi
  sync, so moving between networks works where Bonjour is blocked.

  *One connection per sync.* A sync is a series of requests, one at a time,
  and on real Wi-Fi a new TCP and TLS connection costs 49–290 ms against
  15–24 ms for a request on an open one (an emulator sync took 9.7 s with a
  connection per request, 1.3 s with one in all). So the storage a sync
  opens (`LanSyncStorage`) keeps its Wi-Fi connection alive between
  requests (`LanWifiSession`), and the host keeps a connection when the
  client asks; versions before 1.0.13 ask it to close, as before. The
  client lets an idle connection go after 3 seconds, well before the host's 15,
  and closes it on any failure or when a request goes to another address.
  Every new connection passes the pin check before a request, and so a
  credential, is sent on it, and the host checks the credential on every
  request, so a device removed mid-sync is refused on its next request on
  the same connection. A request that fails on a kept-alive connection
  (the host closed it just then, or restarted) is sent once more on a new
  one when sending it twice is harmless: listings, reads, deletes, the
  completion report, and writes, which replace a file with the same bytes
  through a temporary name. Other failures fall back to other addresses and
  discovery as before. The Bluetooth relay has its own session, unchanged.
  The storage reads its credential from the keystore once; each sync opens
  a new one. The engine also avoids asking twice: the devices listing serves
  both the records and the segments, and a device with no file to upload
  doesn't list the blobs. A sync that brings no changes makes 8 requests
  (7 reads and listings and the completion report; housekeeping, at the
  first sync and then hourly, adds 3), on one connection besides the
  probe's handshake.
  QR recovery saves the address that answered the paired credential, including
  an address found through Bonjour if the QR address has gone stale.

  The Mac listens while Trayzero is running. A phone listens on its local
  addresses while Trayzero is open in the foreground. Leaving the foreground
  stops its listener and advertisement. Reopening the app keeps the same
  host identity and paired devices. Other phones join this host one at a
  time and can sync with it independently. Remote log and attachment writes
  schedule a coalesced sync on the host. Clients can keep editing while the
  host is unavailable. The transport uses one active space per device, as
  folder sync does.

  *A phone's own hotspot.* Where there is no shared Wi-Fi, a phone can host
  on the hotspot it shares, and the other devices join that hotspot; and a
  phone on Wi-Fi that shares its hotspot (hotel Wi-Fi that keeps guests
  apart, with a laptop on the phone's hotspot) is reached on both. Android
  and iOS list the phone's addresses with what the system knows about each,
  and one Dart rule (`pickLocalAddresses`) keeps the usable ones in order:
  Wi-Fi first, the active network before others, then the hotspot. The
  hotspot is an interface that is up, has a broadcast address and no
  point-to-point link, and doesn't carry mobile data or a VPN. Android doesn't
  list a hotspot among its networks, so it reads the interfaces themselves
  (`ap0`, `wlan1`, `swlan0`, …) and takes the mobile data and VPN interface
  names from ConnectivityManager. iOS lists `en*` as Wi-Fi and `bridge*`
  (Personal Hotspot, usually `172.20.10.1`) as the hotspot. Only private IPv4
  addresses count, and link-local ones come last of their kind; the rules for
  a scanned endpoint are unchanged.

  The phone host binds one listener per address (`LanSyncHost.listenOn`),
  never the wildcard address, which would include mobile data. All share one
  TLS identity, server state and port, so one QR port and one Bonjour record
  serve every network. A fresh start tries the preferred port, then the one
  used so far, then ports the system picks for the first address, and binds
  the others on the same port; if one still can't have it, the host listens
  on the rest and tries that address again at the next check. When the set
  changes, listeners on addresses that stay keep running with their
  connections and keep the port; only a host left with no listener moves
  port. The QR lists every address but link-local ones (`alt`, above). A change ends a pairing
  code no one has used, since it lists the old addresses, and the open QR
  dialog shows a new one without a tap; it announces the service again so
  that Bonjour reaches a hotspot that just started.

  Bonjour and Android NSD publish on every interface that supports
  multicast. Android NSD does include the hotspot (seen on Android 17); iOS
  isn't confirmed. This isn't relied on: the QR addresses and remembered
  addresses reach the host while its networks stay. A paired client
  remembers only addresses that answered, so the hotspot address in a QR
  scanned on Wi-Fi isn't saved until it's used. Android can pick a new
  hotspot subnet each time the hotspot starts; where Bonjour doesn't find the
  host then, scanning its QR again updates the address. A Mac that joined a
  phone's hotspot sees it as ordinary Wi-Fi and needs nothing more; a Mac
  host listens on every interface and its QR keeps one address. The status
  card and the setup screen of a phone host without Wi-Fi suggest the
  hotspot; a joining device is still told to use the same Wi-Fi, which a
  hotspot is from its side.

  *Local network access on Android 17.* Android 17 (API 37) puts the local
  network behind `ACCESS_LOCAL_NETWORK`. Apps that target an older SDK get it
  implicitly through `INTERNET`, but Android withdraws that grant from an app
  whose manifest declares the permission, as Trayzero's does. So on API 37 and
  later the permission decides, never the target SDK: trusting the target let
  sync run into blocked connections and blame the other device. Turning it off
  in Settings ("designed for an older version of Android") leaves an
  older-target app's permission granted and denies its app op instead, which
  blocks connections just the same; so a granted permission whose app op
  (`AppOpsManager.permissionToOp`) is ignored counts as refused for good. The
  permission is checked without a prompt before every Wi-Fi connection and
  before a phone hosts. The prompt appears only after a tap (**Allow access**,
  **Pair and sync**, **Show a QR code**, a reconnect scan), never for a sync
  that starts by itself. Android reports "never asked", "dismissed" and
  "refused for good" alike, so **Open settings** replaces the prompt after a
  request that showed no prompt (the activity never paused for Android's
  prompt activity), or after one that takes away a rationale that was there
  before it; that is stored until access is granted, so it survives a
  restart. Coming back to the app with access granted carries on what the
  missing access stopped: joining, hosting, or the paired device's sync.

  A client also checks that it is on a local network before dialing. Missing
  access or Wi-Fi skips the connection attempts but not the Bluetooth
  fallback, and is what the person is told if Bluetooth doesn't connect. While
  the app is open without Wi-Fi it looks for a network every three seconds and
  then syncs. iOS and macOS don't report local network access, so Trayzero
  never claims it is missing there.

  *Looking again.* A client that can't find its Mac tries again after 15, 30
  and 60 seconds, then at the usual five-minute poll. A success, coming back to
  the app, a sync the person asks for, or a new network starts this over. Phone
  hosts are looked for every 15 seconds. These quick attempts use Wi-Fi only,
  so they cost no Bluetooth scan and don't replace what an earlier attempt
  learned about Bluetooth. The status card keeps its help and buttons until the
  host answers. On phones the same three-second check reads the local
  addresses, and a set that changed or came back starts a sync, which also
  moves a phone host's listeners to it. Turning the hotspot on or off is such
  a change, with Wi-Fi or without. Two reads in a row without any address
  make the host say it has no Wi-Fi.
- **Bluetooth fallback.** The Mac can advertise a BLE service for Android and
  iOS clients. The phone's in-app scanner accepts the Mac's pairing QR, including
  the Bluetooth-only format. A BLE characteristic supplies the L2CAP channel
  number. The phone relays the same pinned TLS connection through Bluetooth
  when Wi-Fi is unavailable. On iOS, Local Network access is used for Wi-Fi and
  Bluetooth permission is requested from the pairing or sync repair screen.
  When Wi-Fi discovery fails, a paired client first asks the Mac for its
  current address over the authenticated Bluetooth relay. It verifies the
  same certificate pin when it tries that address over Wi-Fi. Hosts without
  address lookup and networks without a direct route still support Bluetooth
  sync.
- **WebDAV (planned).** URL, user name and app password (in the keystore). `PROPFIND` to
  list, `GET`, `PUT` to a temporary name, then `MOVE`. Works with Nextcloud,
  ownCloud, Synology, and other WebDAV servers, and connects iPhone and
  Android without a folder tool.

Out of scope for now: Dropbox, Google Drive and OneDrive APIs (OAuth client
registration and provider review) and a Trayzero-hosted relay.
Each would be another transport over the same space format.

**When sync runs:** on launch and resume, after local changes (debounced, five
seconds, one-minute maximum as in ADR 0006), every five minutes for other
devices' changes, on pull to refresh, and from **Sync now**, only while the
app is in front (`SyncController`, started from `main` on every platform).
One sync runs at a time; a request during one gets one more right after it.
A change notice that only a sync's own writes caused starts nothing: the
debounce checks for changes not yet in the space (`hasLocalChanges`).

Leaving the app does not wait for the debounce: edits still settling go out at
once, over Wi-Fi or to the folder but not over Bluetooth, and iOS is asked for
time to finish (`finishInBackground`). That also holds for a sync that follows
one already running when the app leaves. This is best effort. A sync that fails
or is cut short then is not reported, and the next resume sends the edits. A
phone host skips it, because it stops listening when it leaves the front. No
background service; a best-effort background refresh can be added later per
platform.

**The key as a QR code.** "Show sync key" shows the key's text form as a QR
code beside the text (above it on a phone), and a joining device can scan it
instead of typing: "Use a sync key instead" offers **Scan QR code** next to
the field. The code holds the key text and nothing else (`SyncKeyQr`), so
what is scanned goes through `SyncKey.parse` like typed text, with the same
checksum, and then through `JoinSyncSpace`; a code that is not a key is
reported and scanning goes on. The code is a secret like the text: the sheet
keeps the warning, the QR is dark on a light plate whatever the theme (so it
scans in dark mode), and the screen reader announces "QR code of your sync
key" without the key.

*Choice of scanner.* The F-Droid build cannot carry Google ML Kit or Play
Services, which rules out `mobile_scanner` (ML Kit on Android, and on iOS in
the versions that support it) and `google_mlkit_*`. The code is drawn with
`qr` (pure Dart, BSD, maintained by the Dart team's `kevmoo`) and read with
`qr_code_dart_scan` (MIT, 0.14.0, 2026-08): the Flutter team's `camera`
plugin for the preview and frames (AndroidX CameraX on Android, AVFoundation
on iOS: Apache/BSD, no Google Play dependency), and `qr_code_dart_decoder`
over `zxing_lib`, a pure-Dart port of ZXing (Apache 2.0), decoding in an
isolate. Nothing native beyond `camera` is added, no network, and no frame
leaves the device or is kept. Audio is not requested (`enableAudio: false`).
`flutter_zxing` (FFI to zxing-cpp, native build) was the alternative: it
needs the same `camera` plugin and adds a C++ toolchain to every build for
nothing this screen needs. The decoder is slower than ML Kit, which suits a
code scanned once. Scanning is offered on Android and iOS, where `camera`
works (`cameraScanningAvailable`); macOS, Windows and Linux show the typed
field only, and a device without a camera, or one where access was refused,
is told so and goes back to typing.

*Permissions.* Android already declares `CAMERA` (photo attachments), and the
`camera` plugin's manifest adds nothing the app does not already hold except
the legacy `WRITE_EXTERNAL_STORAGE` for API 28 and below, which is
removed in the app's manifest. iOS already had `NSCameraUsageDescription`;
its text now also names scanning the sync key. The permission is asked for
when the scanner opens, never earlier. `camera` also declares
`android.hardware.camera.any` as required; that is not a regression, since
the `CAMERA` permission the app already held implies the same requirement
for Play's device filtering.

*Toolchain.* `camera` 0.12.2 needs Dart 3.12 and Flutter 3.44, so the
environment floors are `^3.12.0` / `>=3.44.0`. CI and the F-Droid recipe's
`submodules/flutter` already pin Flutter 3.44.0, so nothing else moves.

### 9. Joining with existing data

When a device that holds data of its own joins a space, by approval or by
key, it asks first, before any request is made: **Merge** (the default) or
**Replace this device's data**. A device without data of its own is not asked
(`SyncStore.holdsData`: anything in a synced table but the contexts every
install is seeded with).

- **Merge** (`JoinMode.merge`): this device's rows are added as changes.
  Rows with the same ids (e.g. both devices restored one backup) merge, and
  **the space's copy wins** (below); separately created Items stay
  separate, and contexts and tags merge by name. A backup is saved first,
  and the first sync says what it did here (both below).
- **Replace** (`JoinMode.replace`): this device's synced data is discarded
  and the space's state loaded in its place. Nothing of what is discarded
  reaches the space.

**What a device held before sync (2026-12-20).** Turning sync on records
every row the device holds as an insert. These were stamped like any
change, with the time of the first sync, so they beat every field clock and
every delete in the space: a tablet that restored a two-week-old backup and
joined with Merge reverted, on every device, what was completed or edited in
those two weeks, and brought back Items emptied from the Trash. Two devices
that restored one backup before sync existed did the same when the second
joined. Now these inserts are stamped *as held from before sync*:
`changed_at` is `Hlc.heldBeforeSyncMillis(now)`, a time before 2026-01-01
(before any build that could sync) that moves earlier the later sync is
turned on, mirrored around that date (`2 × 2026-01-01 − now`, never below
zero). The drain stamps them with `Hlc.send` like everything else; the
device's clock is still at zero then, since its first sync logs before it
applies, so they keep that time, with rising counters, and stay before all
of its later stamps.

- A row the space holds, alive or deleted (and the delete not yet
  forgotten, §11), keeps the space's state on every device, the joining one
  included: every change made under sync, and every row a device that
  turned sync on earlier held, is stamped later. Rows only the joining
  device holds are added. An edit made on it after turning sync on is
  stamped when made and wins as usual, also before its first sync: a row
  held before and edited after goes as the insert of what was held plus an
  update of the edited columns (§2).
- Creating a space stamps the creator's rows the same way. Nothing in the
  space is older, so nothing changes for it, and a device that restored the
  same backup and joins later loses to the creator's copy.
- *Why not read the space first and send only rows it lacks?* A device can
  see the space only in part (a folder tool still copying, a peer whose
  record cannot be read), and anything it then sent with a current stamp
  would win over what it did not see. Stamps decide on every device without
  knowing what the joining device saw. *Why not the rows' `updatedAt`?* Only
  Items and Projects have one, imports and restores set it from elsewhere,
  and an edit made after a restore would still win over the space.
- *Versions.* The ops are ordinary inserts in the same format; only their
  stamps are early. A device on 1.0.12 merges them by the same stamps, so
  the space's copy wins there too. A device still on 1.0.12 that joins
  stamps its rows with the time of its first sync, as before.
- *Limits.* A delete that every device has already forgotten (§11) leaves
  nothing to compare with: a joining device that holds the row brings it
  back. Deletes are forgotten soon after every live device has read them, so
  for most deletes older than a day or so this still happens; keeping
  deletes longer is a separate decision.

**Leaving and joining again (schema v38, 2026-12-21).** A phone whose sync
stopped reaching the Mac went on offline for twelve days, completing
repeating Items, then paired again with Merge. Leaving forgot its outbox and
unpublished segments, and joining again stamped every row as held before
sync, so for each row the space held the Mac's twelve-day-old copy won:
completed occurrences came back open on both devices, next to the ones
completing had made. Now leaving keeps those changes, an *away journal*:

- `SyncStore.leave` keeps `sync_outbox` and turns the ops of logged but
  unpublished segments back into outbox rows before it (an update lists its
  columns; each keeps its op's clock time as `changed_at`); published
  segments are already in the space. Rows held from before sync
  (`changed_at` before 2026-01-01) are not changes and go. It writes
  `sync_away(space_id, left_at)`.
- While `sync_away` exists and sync is off, the capture triggers keep
  recording, so edits made after leaving are kept too.
- Joining the **same space** with Merge turns sync on as a new device id, as
  before, records every held row as held before sync, then puts the journal
  after those rows in the outbox. A row's held insert folds with its later
  journal changes as an insert plus updates (§2): the journal's edits go
  out at their real times and win where they are newer than the space's
  copy, and lose where it is newer; rows the journal does not touch take
  the space's copy as before. (Journal first, held inserts after, would
  fold an edit into the held insert's early stamp.) A row deleted away was
  never sent under the new id, so the drain would not send its delete; it
  is marked as sent (`sync_rows`, zero stamp) and the delete goes out at
  its time. `sync_away` goes as sync turns on.
- The journal is given up (`discardAwayJournal`: `sync_away` and the outbox)
  when joining with **Replace**, joining or creating **another space**,
  **restoring a backup** (restored values are old and would go out as new),
  and **180 days** after leaving (checked when the database opens). The
  device's data then merges only as held before sync.
- The Merge fingerprint and `holdsData` read only synced tables, so the
  journal changes neither. While a journal exists, the Merge help adds
  "Changes made here since this device stopped syncing are kept where
  they're newer."
- *Limits.* A clock that was wrong while away stamps the journal wrongly,
  as for any offline edit. A device that rejoins under another space id
  (the space was recreated) loses the journal; its data still merges as
  held.

**Merge: a backup first (2026-12-20).** The space's copy wins, so a Merge can
overwrite what this device held. Every Merge join (by key, by approval, and
nearby, also when a device pairs again) therefore takes the same
`SafetyBackup` as Replace (step 4 below) before sync is turned on:

- `JoinMode.merge` cannot be made without its `backUp` callback, and
  `JoinMode.mergeBackedUp` without a `MergeBackup`, which only
  `JoinSyncSpace.backUpForMerge` makes, so no join path can leave it out. A
  device without data of its own is not asked for one.
- A backup that fails or is not saved stops the join with nothing changed. The
  fingerprint Replace uses (step 5) is taken before the backup, compared again
  once it is saved and in the transaction that turns sync on, so an edit made
  while a share sheet was open is a refusal (`LocalDataChanged`), not a row
  missing from the backup.
- Nearby, the backup runs before pairing (2026-12-20; at first it ran after
  the host had accepted the device): the join dialog says "Saving a backup
  first…" while it runs, and only then connects. A backup not saved sends
  nothing, so the host's one-use code stays unused and **Try again** backs up
  and pairs with it. A retry in the same dialog with nothing edited since
  reuses the backup (`earlier`), so a Wi-Fi or permission problem doesn't ask
  again. So does a new code scanned from that dialog: the first one lasts two
  minutes and can expire while the backup is saved. Anything that fails after pairing and before sync is on here (an
  edit since the backup) asks the host to drop the new device
  (`discardUncommittedPeer`, the self-revoke a leaving client sends), so the
  host is not left listing a device that will never sync; that code is spent.
- By key the backup comes before anything changes; by approval, once the key
  arrives, and a backup not saved is asked for again on the next poll.
  Neither leaves anything behind: a device is in a folder space only once it
  writes there.

**Merge: what it did (2026-12-20).** The first sync after a Merge counts, in
the transaction that applies the space (`JoinTally`), the Items and Projects
held here that were *added* (not in what it read of the space) and *replaced*
(in the space, and visibly different from what was here, or deleted there).
The joined screen shows the two counts and where the backup is.

- Rows that were alike count as neither, and a count of zero is not shown.
  `updated_at`, device-local columns, and a context or area that merged with
  its namesake are not a difference. An Item in the Trash on both sides, and
  one that only stands for its Project, do not count.
- With part of the space visible (a folder tool still copying) the counts are
  of what that sync saw; an Item whose copy arrives later counted as added.
- The counts are held in memory (`MergeJoinReports`) and shown once. An app
  closed before the first sync finishes shows none; the backup is there
  either way.

**Restoring a backup on a synced device** writes its rows as new changes, so
they reach every device. The confirmation says so, on every way to restore,
and a `SafetyBackup` of this device is saved first; without it nothing is
restored. Unlike a join, a restore does not check the fingerprint: an edit
made between that backup and the restore is not in the backup.

**Replace, step by step** (`JoinSyncSpace`). The destructive part is one
database transaction, and everything that can fail comes before it:

1. The person picks Replace and confirms a dialog that says what goes (items,
   projects, contexts, tags, attachments), what stays (settings, reminder
   preferences, calendar choices) and where the backup will go. The
   confirmation button is the destructive one. Nothing is changed.
2. The key arrives (approval) or is entered, and the space is opened with it.
3. The space is **read**: the best snapshot if the device must or should
   start from one (`SnapshotStarter`, as for any new device), then the
   segments after it. `SpaceNotReadyYet` when other devices removed segments
   and no snapshot stands for them yet (try again later), and
   `NothingToReplaceWith` when the space holds no changes at all, so a
   freshly created, never synced space cannot empty a device. Nothing is
   changed.
4. The **backup** (`SafetyBackup`, through the `backUp` callback), as late as
   possible so it holds what is there when the removal starts. With automatic
   folder backups on, a complete backup is written to that folder, silently
   (Restore from the folder lists it with the others); otherwise the existing
   export flow runs: the share sheet on phones, the save dialog on desktop.
   A share sheet or dialog closed without saving (`BackupNotSaved`), or any
   failure, stops here and nothing is changed; the approval flow asks again
   at the next poll, because the key stays granted until the request is
   finished. The sheet's result is only as reliable as the platform's: where
   it cannot tell whether the person saved (some platforms report no status),
   the dialog has said that Trayzero opens the sheet for exactly that.
   Folder backups keep ten snapshots, so the safety backup rotates out after
   many later changes; the join screen tells the person where it went and
   to keep it.
5. The key is stored, then `SyncStore.enableReplacing` runs **one
   transaction**. First it checks that nothing changed since the backup: a
   hash of every synced table (`SyncStore.contentFingerprint`, over row
   contents in a fixed order, not timestamps), taken just before the backup,
   must equal the hash inside the transaction, else `LocalDataChanged` and
   nothing is changed (try again for a new backup). Then it inserts the sync
   state, removes every row of every
   synced table and all sync bookkeeping (`LocalDataEraser`, with capture
   paused, so no delete is logged), and applies the snapshot and segments
   exactly as a first sync does (`exchange`). Nothing is enqueued from what
   was here: its ids may or may not exist in the space, and neither matters.
6. Device effects run on what changed: reminders of removed items are
   cancelled and those of the space's items armed (`ApplySyncEffects`, as
   after any sync). The calendar mirror, widgets and folder backup follow
   the database change streams, as after any sync.

**Interruption.** The transaction is the only moment data changes, so there is
no half-replaced state to recover from: a crash, a kill or an error before
the commit rolls back to the device exactly as it was, with sync off, and the
person can try again (the key stored just before is removed again; one left
behind by a crash opens nothing without the state that names it). After the commit the device is a member
holding the space's data, and the next sync carries on as for any device.
What remains is recovered like anything else: reminders by the launch re-arm
(`SyncResult.effectsFailed` says the same), and the files of attachments
whose rows were removed are deleted by the next sync from a list the
database keeps (`attachment_file_removals`), while the space's files are
fetched. The backup, taken before, holds the discarded attachments' bytes.
There is no state in which the old data is gone and the new is not there:
the commit is both.

**What stays.** Only the synced tables are emptied. `calendar_mirrors`,
import history, SharedPreferences (appearance, backup
folder, reminder and Today settings), scheduled notifications (until the
re-arm replaces them) and the device's own notification and calendar
permissions are not touched. Events in the device calendar that belonged to
removed items are cleaned up by the calendar mirror like those of items a
remote delete removed. Widget receipts refer to items with a cascading foreign
key, the only device-local table with a foreign key into a synced one
(`calendar_mirrors` and `import_batches` have none), so deleting the items
would silently drop them: `LocalDataEraser` sets them aside and puts back
those whose item exists once the space's data is loaded, in the same
transaction. Receipts of items the space does not have go with their items.

**Limits.** The backup is taken before the removal, not inside the
transaction, and the share sheet can stay open for minutes while
notification actions and widgets write in the background. The fingerprint
check above turns such an edit into a refusal rather than a loss: the
person starts again and gets a new backup. The check covers the synced
tables; attachment files on disk are not hashed. A very large
space is read and applied in memory and one transaction, as a first sync is.

### 10. Settings

A **Sync** page under More → Data: set up or join a space, the transport and
location, this device's name, other devices with last-seen times, last sync
and errors with repair actions (choose the folder again, check the WebDAV
password), **Sync now**, show sync key, and leave the space (keeps local data,
stops syncing). Localized in every shipped language with large-text layouts,
like ADR 0006.

**Renaming.** The name is edited from the Sync page at any time
(`SyncController.rename`). It is trimmed, must not be blank and is cut at
`syncDeviceNameMaxLength` (40) characters, the limit of the name field when
joining too (`cleanDeviceName`). It is stored in `sync_state` at once and
reaches the space with the device's record: `RunSync` rewrites the record
when the name differs from the one it holds, so the rename starts a sync, and
a space that cannot be reached now gets the name at the next successful
sync. Other devices list the new name once they read the record.

Leaving goes through `SyncController`, so it never overlaps a sync: one last
sync sends edits not yet out (leaving goes ahead if it fails), then
`LeaveSyncSpace` removes the sync state, log, peers and clocks in one
transaction, so capture stops at once, forgets the key and gives up the
folder grant. A grant is shared with folder backups when both use the
same folder: leaving keeps it while backups use it, and backups (changing
folder, restoring) keep it while sync uses it (`syncHoldsFolderProvider`).

**Devices that have gone quiet (added 2026-12-19).** A phone can stop syncing
without the Mac noticing: the Mac's own sync still succeeds, and the items the
phone completed look late. On the desktop layout the sidebar's sync line then
says "Android phone last synced Dec 9", and Next actions carries one note that
changes may be missing. The note can be closed for that silence; both go once
the device syncs. The rule (`staleDevices`):

- *Which devices.* A host uses its registry of paired devices and the time each
  last reported a finished sync. Removed devices are not in it, and the times
  are by the host's own clock. A peer's id is not its device id in the space,
  so the two lists cannot be matched; the records also keep devices that left.
  A shared folder has only the records, so it uses their `lastSeen`. A device
  that joined a host says nothing.
- *When.* From the third calendar day without a sync to the thirtieth. After
  that the device is taken to be gone. This also ends the notice for a device
  that left a shared folder, which looks the same as a silent one.
- *Paired again.* Of devices with the same name only the one that synced last
  counts, because pairing again gives a phone a new id under its old name. The
  cost: of two phones that share a name, one that goes quiet is not noticed
  while the other syncs.
- *Clocks.* A time in the future is not stale.

The list is read at launch, after each sync on this device and when a paired
device reports one (`LanSyncHosting.peersChanged`); a new day only applies the
rule again.

### 11. Housekeeping

Without it the bookkeeping grows with the history, not the data. A sync
runs housekeeping at its first run after launch and hourly after that
(`SyncHousekeeping`, run by `RunSync` after publishing), reading every other
device's record. Each step is safe to repeat or to skip, so a failure
or a closed app only leaves work for next time, and no failure fails the sync.

**What a device record says.** Besides its name and last-seen time, each
`device.tzdev` carries how far the device has read (`applied`, the last
segment of each other device, and `appliedClocks`, the stamp of the last
change in that segment) and the last of its own segments it has
`published`, and `forgotten`: for each device, the newest stamp among the
deleted rows this device has forgotten (see below). The record is written after the segments, so a reader who sees
`published: n` finds segments up to n (or on their way through a folder
tool).

**Who counts.** `PeerProgress` is the one place that reads these records. A
device seen within 90 days is *live* and holds back whatever it has not yet
read. A device silent longer stops holding anything back; when it returns it
reads what is still there, or starts from a snapshot (§12). A device that is
in the space (it has a directory) but whose record is missing or damaged
holds everything back, because nothing is known about it; it stops when its
record is readable again. The one case that never recovers is a device that
died before writing any record, and it keeps this device's housekeeping off
until the space's devices are tidied (forgetting a device is a later
feature).

**Deleted rows.** `sync_rows` keeps one row per synced row. Live rows keep
theirs forever: their field clocks decide later edits, and they are bounded
by the data. A deleted row's state (the tombstone) exists to refuse later
edits and older inserts, and is forgotten once nothing of that kind can still
arrive (`PeerProgress.settles`): every live device has read the delete, which
needs its `appliedClocks` entry for the deleting device to reach the delete's
stamp, and this device has applied every segment each live device had
published, so any change made there before it read the delete is already
here and lost. A tombstone that holds an edit stamped after the delete (§3) is
kept until the same is true of that edit: a device that has read the delete but
not the edit can still make the row again with a stamp between them. A device records this stamp per peer in `sync_peers.applied_hlc`
(schema v29), which works because a device's stamps rise from segment to
segment. A device silent for 90 days that comes back is told by the others'
records to start from a snapshot (§12), so it does not send changes to rows
whose delete is gone; a change it published anyway waits in `sync_parked`
(harmless, never applied). The forgotten stamps are kept in
`sync_state.forgotten`.

### 12. Snapshots and pruning

**Why.** Without them the space grows with the history, and a device that
joins must read every segment ever written. A *snapshot* is one device's
merged state at a moment, so everything before it can go.

**Contents.** `snapshot-<n>.tzsnap` (`SyncSnapshot`, sealed like every file)
holds, for every row, an insert op plus one update op per later field stamp
(so the field clocks survive), deleted rows as delete ops (their tombstones),
the ops parked on this device, `covers` (the last segment of every device,
its own included, that it has read) and `clocks` (the stamp of the last
change in each). It is written from a transaction in which nothing local
waits to be logged, so `covers[self]` is the last segment of this device. It
carries the merged state, not what the tables show (§3): withheld values and
rows as merged, a link under the key it was sent with, and after a delete the
edits stamped later. The reader derives the rest.

**When one is written** (`SnapshotPolicy.shouldWrite`): when segments were
removed and no snapshot in the space covers them, or when every 50 segments
(`defaultEvery`) were logged beyond the newest snapshot that a device wrote
and this device has read to at least as far. The device's record names the
newest one (`snapshot`: its number and `covers`); an older one of its own is
removed once the record names a newer.

**Removing segments** (`SnapshotPolicy.removableThrough`). A device removes
its own segments up to the lowest of: the last it published; one before the
newest it logged (log numbering continues from it); what every live device's
record says it has read (`applied[self]`); and what every snapshot written by
a live device covers of this device. Zero when a record is missing or
damaged, or no snapshot exists. Order, so a reader never meets a file the
record does not explain: drop the rows from `sync_log`, write the record
(`pruned` says how far), delete the files.

**Starting from a snapshot.** A device adopts one (`SnapshotStarter`,
`SnapshotLoader`) when it is *stale* (a peer's `pruned` is past what it has
read, or a peer forgot deletes it has not read, below), or when one saves at
least `every` segments of reading. Adoption is always a *rebase*, never a
fast forward, because the tombstones that would reveal a delete may have been
forgotten. A snapshot is the truth only for what it has read, so a row this
device holds with state is removed only if the snapshot lacks it and the
snapshot has read the stamp that created it (`clocks` of the creating device
reaches the row's stamp). A row created beyond that, on this device or on
another one the snapshot is behind on, stays with all its changes and
unpublished ops. The rows the snapshot deletes, and the rows it lacks that it
has read, go (with the rows that go with them by cascade), and this device's
unpublished ops on them are dropped, except its own deletes: those harm nobody,
and the others must read their stamps before this device can forget them. The
state of a row the snapshot deletes is then what the snapshot and the ops this
device still sends make it, so it holds no edit the others never hear of.
Deletes
win over edits (§3), also over edits made later: an edit to a row someone
deleted cannot be told from one made by a device that never saw the delete,
and once the delete is forgotten nothing could place it. Parked ops and peer
positions are replaced by the snapshot's; segments after `covers` are then
read as usual. A device that joins reads the best snapshot, then
what follows it.

**The 90-day rule, and why no clock decides who starts over.** A device
whose record is older than 90 days stops holding anything back, and the
others may then forget deletes it has not read. It cannot be left to the
returning device to notice it was away: its own clock may be anything. Instead
every device that forgets deleted rows records, in `forgotten`, the newest
stamp forgotten per device (HLC stamps, which are comparable whatever the
clocks said). A device that has read data starts from a snapshot when some
record's `forgotten` names a stamp beyond what it has read of that device
(`PeerProgress.forgottenBeyond`, checked in `SnapshotStarter`), or when
segments it needs were removed (`pruned`). Both signals come from what the
others wrote, not from the device's own idea of the date. A device that has
read nothing yet has nothing that could come back, so it is not held to this.
No released build has sync, so every device in a space writes `forgotten`
from the first release; there is no mixed-version case to gate.
The snapshot it starts from must itself know every such delete: its `clocks`
must reach the forgotten stamps, else the next one is tried.

To make sure one exists, a device that is about to forget deletes while a
device that is not live is in the space first writes a snapshot of its whole
state, unless its newest snapshot already covers everything it has read and
logged; when it cannot (local changes wait to be logged) it forgets nothing
yet. The rare window between forgetting and writing the record is harmless:
a returning device may publish a change that parks on the others, and it
starts over at its next sync.

**A peer whose record cannot be read** says nothing of what it removed or
forgot. Reading never goes on across a gap in a device's segments
(`segmentsAfter` stops at the first missing number, and `exchange` applies a
device's segments strictly in order), so no delete is skipped; the device
only cannot catch up on that peer. `SnapshotStarter` reports `awaiting` when
such a peer has removed segments the device has not read, and the device
starts over as soon as the record, or a snapshot, can be read. A row whose
delete sits in the gap stays until then; changes the device publishes for it
park on the others (harmless).

A non-stale adoption (one done only to save reading) is refused when the
snapshot is behind what this device has read of some device.

**Limits.** A snapshot is built and read whole in memory (the app's data is
small; attachment files are not in it). A device that is in the space but
never wrote a record keeps housekeeping off until it is removed (a later
feature). A returning device can still publish a change for a row whose
delete was forgotten in the moment before the forgetting device's record
was written; it parks on the others (harmless, never applied) and the device
starts over at its next sync.

**Batched first drain.** `OutboxDrain` takes at most `drainBatch` (1000)
outbox entries per segment, and `RunSync` publishes one logged segment at a
time, so the first sync of a large database neither builds one huge segment
nor holds them all.

**Tests.** `test/domain/sync/snapshot_policy_test.dart`,
`sync_snapshot_test.dart`, `test/application/sync_snapshots_test.dart`
(pruning, silent and unknown devices, late joiner, joiner with data, away
device, restored copy), and two convergence families with random edits: one
with a snapshot every 3 segments and one where a device edits offline for
120 steps while the others' clocks run 100 days on.

### 13. Unused blobs

A blob is `blobs/<HMAC of the content hash>`. `BlobPruner`, run by
housekeeping, removes one only when all hold: no attachment row names its
hash and no change waits in `sync_parked`; this device has applied everything
every device in the space has published (`PeerProgress.hasReadEverything`),
so any row that exists anywhere is already here; and this device has seen it
unreferenced, with those two true each time, for 14 days
(`sync_blob_candidates`, device-local, cleared on leaving). A run that
cannot judge removes nothing and notes nothing new, but looks at what is
named: a blob found named drops out of the list, and its period starts over
when it is next seen unused. So the period can finish in a space where this
device is often behind, and a blob named at any run in between does not
count. The grace period covers a device that uploaded a blob before its row was published. A removal
that proves wrong is repaired by the existing paths: the device holding the
file uploads the blob again, one without it asks again at its next sync.

## Consequences

- Task data can now leave the device, but only, encrypted, to storage the user
  chose. The privacy policy, store listings, site and the App Store privacy
  answers must change wording ("no cloud sync" becomes "optional end-to-end
  encrypted sync through your own folder or WebDAV server; Trayzero runs no
  sync server"). App Store privacy "data collected" stays "none": Trayzero
  receives nothing.
- Schema v26 adds the sync tables and triggers. Phase 2 adds
  `attachments.content_hash` and `file_extension` and the device-local
  `attachment_file_removals` (schema v28); backups do not carry them. Schema
  v29 adds `sync_peers.applied_hlc` and the device-local
  `sync_blob_candidates` (§11, §13). Schema v36 adds the device-local
  `sync_outbox.changed_at` (§2); the triggers that fill it are reinstalled
  on the first open after the update, as whenever their SQL changes. Schema
  v38 adds the device-local `sync_away` (§9); the reinstalled triggers also
  record while it exists. Schema v40 adds the device-local
  `sync_rows.withheld` (§3); the upgrade fills it for links that merging tags
  had moved.
- A column added to a synced table syncs automatically; a new table must be
  declared synced or device-local in `SyncSchema`.
- Older-schema migration fixtures built from a fresh database must drop the
  sync engine first (`test/support/pre_sync_schema.dart`): its triggers name
  columns those fixtures remove.
- Recurrence successors get deterministic ids for every user, synced or not.
  Completing a reopened repeating Item again keeps the occurrence the first
  completion created instead of adding a second one.
- Duplicate contexts and tags that sync merges keep the lowest id; restore
  and upgrades keep the most-used context.
- Calendar publishing stays per device. Two devices that both publish to
  calendars that the user's account also syncs will show each event twice; the
  calendar settings recommend publishing from one device.
- `plan.md`'s Supabase / PowerSync sync plan is superseded.

## Rejected alternatives

- **Supabase or PowerSync with readable data on a server.** Breaks the privacy
  promise and needs a hosted service.
- **CloudKit on Apple, Google Drive app folder on Android.** Two islands; does
  not connect an iPhone to an Android phone; CloudKit has no F-Droid or
  desktop Linux/Windows path.
- **cr-sqlite or Automerge as the engine.** Native extensions or a parallel
  document model alongside Drift, with little benefit over per-field
  last-writer-wins for a task list.
- **Sending repairs and cascades as changes of their own.** Devices would
  agree, but on a result that depends on who synced first: a link added to an
  Item deleted elsewhere would be deleted everywhere, or not, by whether a
  device read the delete before the Item was made again. Every device would
  also send the same repair.
- **One shared database or JSON file in the folder.** Folder tools create
  conflict copies when two devices write one file; per-device logs avoid it.
- **Repeated backup + "merge restore".** No deletions, no per-field merge, and
  manual.
- **Unencrypted sync files.** Simpler pairing, but a self-hosted folder is often
  a third-party cloud, and a later hosted option would hold readable data.

## Validation

- **Convergence property tests:** three to five simulated devices with an
  in-memory transport make random edits, deletes, reorders, completions of
  repeating Items and duplicate contexts and tags, then exchange logs in
  random order and with random delays. Every device must end with identical
  synced tables, no parked ops left, and invariants holding. One family has
  the devices fight over a few rows that are deleted and made again under the
  same ids. CI runs a few dozen seeds per family; for a change to the merge,
  run a wide range, e.g. `SYNC_SEEDS=1-320 flutter test --total-shards 4
  --shard-index 0 test/data/sync/sync_convergence_test.dart` for each shard.
- Triggers skip device-local columns and are reinstalled when they differ
  from the schema; every foreign key between synced tables is declared as a
  reference with the same action.
- Version-skew test: ops with unknown columns, tables and enum values park and
  apply after a simulated upgrade.
- Crypto: wrong key fails cleanly; tampered or truncated files are rejected,
  never partly applied.
- Transport tests against a local folder and a WebDAV server in CI (e.g. a
  container), including interrupted writes and missing files.
- Real devices: an iPhone and an Android phone through Nextcloud WebDAV and
  Syncthing; iPhone and Mac through iCloud Drive; edits offline on both, then
  reconnect. Follow AGENTS.md: preserve existing app data on physical devices
  and use disposable emulators/simulators for destructive cases.

## Rollout

1. **Engine (done, 2026-12-06).** Schema v26, generated capture triggers,
   outbox drain, HLC, apply with parking, causal delivery, reference repair,
   duplicate merging with forwarding addresses, deterministic recurrence
   successors, the space layout over a `SyncStorage` port with an in-memory
   implementation, and the `EnableSync` / `RunSync` use cases. No UI or
   providers yet. Code: `lib/domain/sync`, `lib/data/sync`,
   `lib/application/sync`, `lib/core/sync_storage.dart`. Tests:
   `test/domain/sync`, `test/data/sync` (scenarios and a randomized
   three-device convergence test).
2. Folder transport, encryption codec, `space.json` and `device.json`,
   pairing, Sync settings and providers. Also:
   - device effects after apply (§4), driven by `SyncChanges`;
   - attachment files (`content_hash`, schema v28) and cleanup of files whose
     rows a sync removed (done);
   - housekeeping: forgetting deleted rows (§11), snapshots and pruning of
     published segments and of `sync_log` (§12), unused blobs (§13), all
     done;
   - one device id per copy of the database (§5, done);
   - providers, keystore, leaving, and sync triggers (§7, §8, §10, done);
   - Sync settings page (§10, done; `lib/features/sync`), shown by default.
     Release builds can hide it with `--dart-define=TRAYZERO_SYNC_PREVIEW=false`.
     Choosing a folder decides: an empty one starts a space, one in use
     asks to join by code. The key as a QR code, shown and scanned (done,
     §7); **Replace this device's data** when joining (done, §9); a device's
     name can be changed after joining (done, §10);
   - batch the first drain after turning sync on (done, §2, §12).
3. Local Wi-Fi with macOS, Linux, iOS, and Android hosting and mobile QR joining.
   macOS hosts can also provide the Bluetooth fallback.
4. WebDAV transport.
5. Copy changes (privacy policy, listings, site), then release.
