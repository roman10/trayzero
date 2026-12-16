# Schema v14 fixture

`v14.sqlite` was created by opening `AppDatabase` from Trayzero commit
`5039d3a223b39d113787de51565a797314a320b4`, the parent of the v15 schema change.
The v14 Drift code created the tables, indexes, and schema version. The
synthetic records are listed in `v14_seed.sql`. They cover all ten tables and
include both null and populated values for every nullable column.

To regenerate the fixture, check out that revision in a separate directory,
run `flutter pub get --enforce-lockfile` from its `mobile` directory, and save
the following as `test/create_v14_fixture_test.dart` in that checkout.

```dart
import 'dart:io';

import 'package:cleartray/data/db/database.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('create v14 fixture', () async {
    final file = File('v14.sqlite');
    expect(file.existsSync(), isFalse);
    final db = AppDatabase.forTesting(NativeDatabase(file));
    expect(db.schemaVersion, 14);
    await db.customSelect('SELECT 1').get();
    await db.close();
  });
}
```

Run `flutter test test/create_v14_fixture_test.dart` in the historical checkout,
then load `v14_seed.sql` into the new database with foreign keys enabled. Run
`PRAGMA foreign_key_check` and `PRAGMA integrity_check` before copying the
database into this directory.

The `mobile-ci` workflow runs `test/data/migration_test.dart` as part of the
standard Flutter suite. The test upgrades a temporary copy of the fixture.

## Production build 69 fixtures

`v25.sqlite`, `v25_files/attachments/`, and `../backup/v11_build69.json` were
generated together from Trayzero 1.0.11 (build 69), commit
`0acb848becb15601b6da6adae7becf54cf2b4d83`. The historical app creates the
SQLite schema and exports the format-11 backup. The SQL seed populates every
v25 table with synthetic records. The backup carries the travel project and
its sections, tasks, attachments, review history, and tags. Native calendar
ownership, Trash, widget Undo, and import bookkeeping stay in the SQLite
fixture.

To regenerate, check out that commit in a separate directory. From its
`mobile` directory, run `flutter pub get --enforce-lockfile`. Copy the
current `create_v25_fixture.dart.txt` here as
`test/create_v25_fixture_test.dart` and copy the current `v25_seed.sql`
alongside `pubspec.yaml`. Run:

```sh
TZ=UTC flutter test test/create_v25_fixture_test.dart
```

Copy the generated `v25_fixture/cleartray.sqlite` here as `v25.sqlite`,
`v25_fixture/attachments` as `v25_files/attachments`, and
`v11_build69.json` into `../backup/`. The standard Flutter suite exercises
the in-place upgrade in `test/data/production_upgrade_test.dart` and the
portable restore in `test/application/production_backup_restore_test.dart`.
