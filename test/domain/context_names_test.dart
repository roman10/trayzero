import 'package:cleartray/domain/context_names.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:flutter_test/flutter_test.dart';

GtdContext _ctx(String id, String name, {int sortOrder = 0}) => GtdContext(
  id: id,
  name: name,
  icon: 'label',
  color: 0,
  sortOrder: sortOrder,
);

void main() {
  group('planDuplicateContextMerge', () {
    test('lowestId ignores use and sort order', () {
      expect(
        planDuplicateContextMerge(
          [_ctx('b', '@home'), _ctx('a', '@home', sortOrder: 9)],
          const {'b': 5},
          survivor: DuplicateSurvivor.lowestId,
        ),
        {'b': 'a'},
      );
    });

    test('merges only names that are exactly equal once trimmed', () {
      final merges = planDuplicateContextMerge([
        _ctx('a', '@home'),
        _ctx('b', '@home '),
        _ctx('c', '@Home'),
        _ctx('d', 'home'),
        _ctx('e', '@phone'),
      ], const {});
      expect(merges, {'b': 'a'});
    });

    test('the context on the most Items survives', () {
      final merges = planDuplicateContextMerge(
        [
          _ctx('seed', '@home'),
          _ctx('backup', '@home', sortOrder: 3),
          _ctx('third', '@home'),
        ],
        const {'backup': 2, 'seed': 1},
      );
      expect(merges, {'seed': 'backup', 'third': 'backup'});
    });

    test('ties go to the lowest sort order, then the lowest id', () {
      expect(
        planDuplicateContextMerge([
          _ctx('a', '@home', sortOrder: 4),
          _ctx('b', '@home', sortOrder: 1),
        ], const {}),
        {'a': 'b'},
      );
      expect(
        planDuplicateContextMerge(
          [_ctx('y', '@home'), _ctx('x', '@home')],
          const {'x': 1, 'y': 1},
        ),
        {'y': 'x'},
      );
    });

    test('nothing to merge without duplicates', () {
      expect(
        planDuplicateContextMerge(
          [_ctx('a', '@home'), _ctx('b', '@phone')],
          const {'a': 3},
        ),
        isEmpty,
      );
    });
  });

  group('isContextNameTaken', () {
    final contexts = [_ctx('home', '@home'), _ctx('phone', '@phone')];

    test('ignores case, spaces and a leading @', () {
      expect(isContextNameTaken('@home', contexts), isTrue);
      expect(isContextNameTaken('  @HOME ', contexts), isTrue);
      expect(isContextNameTaken('home', contexts), isTrue);
      expect(isContextNameTaken('@garage', contexts), isFalse);
      expect(isContextNameTaken('@', contexts), isFalse);
    });

    test('a context may keep or recase its own name', () {
      final home = contexts.first;
      expect(isContextNameTaken('@home', contexts, editing: home), isFalse);
      expect(isContextNameTaken('@Home', contexts, editing: home), isFalse);
      expect(isContextNameTaken('@phone', contexts, editing: home), isTrue);
    });

    test('an older clashing pair may keep its names but not become equal', () {
      final pair = [_ctx('upper', '@Home'), _ctx('lower', '@home')];
      final upper = pair.first;
      expect(isContextNameTaken('@Home', pair, editing: upper), isFalse);
      expect(isContextNameTaken('@HOME', pair, editing: upper), isFalse);
      expect(isContextNameTaken('@home', pair, editing: upper), isTrue);
      expect(isContextNameTaken('@Home', pair), isTrue);
    });
  });

  group('findContextByName', () {
    final home = _ctx('h', '@Home');
    final lower = _ctx('l', '@home');
    final waiting = _ctx('w', 'Waiting');

    test('returns the context with exactly the typed name first', () {
      expect(findContextByName(' @home ', [home, lower]), lower);
      expect(findContextByName('@Home', [home, lower]), home);
    });

    test('matches ignoring case, spaces and a leading @', () {
      expect(findContextByName('home', [home, waiting]), home);
      expect(findContextByName('@waiting', [home, waiting]), waiting);
    });

    test('is null for a new name or nothing but an @', () {
      expect(findContextByName('@Garage', [home, waiting]), isNull);
      expect(findContextByName('@', [home, waiting]), isNull);
    });
  });
}
