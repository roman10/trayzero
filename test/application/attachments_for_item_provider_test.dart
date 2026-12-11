import 'package:cleartray/application/providers.dart';
import 'package:cleartray/core/id_generator.dart';
import 'package:cleartray/data/db/database.dart';
import 'package:cleartray/infrastructure/uuid_id_generator.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'an item\'s attachments stop being watched once nothing listens',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      final container = ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(db),
          idGeneratorProvider.overrideWithValue(const UuidIdGenerator()),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await db.close();
      });

      final subscription = container.listen(
        attachmentsForItemProvider('i1'),
        (_, _) {},
      );
      expect(
        await container.read(attachmentsForItemProvider('i1').future),
        isEmpty,
      );
      expect(container.exists(attachmentsForItemProvider('i1')), isTrue);

      subscription.close();
      await container.pump();
      expect(container.exists(attachmentsForItemProvider('i1')), isFalse);
    },
  );
}
