import 'package:cleartray/domain/sync/hlc.dart';
import 'package:cleartray/domain/sync/sync_op.dart';
import 'package:cleartray/domain/sync/sync_problem.dart';
import 'package:cleartray/domain/sync/sync_segment.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  SyncOp op(String node, {SyncOpKind kind = SyncOpKind.update}) => SyncOp(
    table: 'items',
    rowId: 'i1',
    hlc: Hlc(1, 0, node),
    kind: kind,
    fields: kind == SyncOpKind.delete ? const {} : {'title': 'x', 'n': 2},
  );

  test('round-trips through its encoding', () {
    final segment = SyncSegment(
      device: 'a',
      seq: 3,
      dependencies: {'b': 7},
      ops: [
        op('a'),
        op('a', kind: SyncOpKind.delete),
      ],
    );
    final decoded = SyncSegment.decode(segment.encode());
    expect(decoded.encode(), segment.encode());
    expect(decoded.ops.first.fields, {'title': 'x', 'n': 2});
  });

  test('is ready once the reader holds what it depends on', () {
    final segment = SyncSegment(
      device: 'a',
      seq: 1,
      dependencies: {'b': 2, 'c': 1},
      ops: const [],
    );
    expect(segment.isReadyFor('c', {'b': 1}), isFalse);
    expect(
      segment.isReadyFor('c', {'b': 2}),
      isTrue,
      reason: 'the reader holds all its own segments',
    );
    expect(segment.isReadyFor('d', {'b': 2}), isFalse);
  });

  test('refuses a newer format and anything malformed', () {
    expect(
      () => SyncSegment.decode(
        '{"format":2,"device":"a","seq":1,"deps":{},"ops":[]}',
      ),
      throwsA(isA<NewerSyncFormat>()),
    );
    for (final bad in [
      '[]',
      '{"format":1,"device":"a","seq":0,"deps":{},"ops":[]}',
      '{"format":1,"device":"a","seq":1,"deps":{"b":"x"},"ops":[]}',
      '{"format":1,"device":"a","seq":1,"deps":{},"ops":[{"t":"items"}]}',
      '{"format":1,"device":"a","seq":1,"deps":{},"ops":[{"t":"items","r":"i",'
          '"h":"000000000000001-000000-b","k":"update","f":{"x":1}}]}',
      '{"format":1,"device":"a","seq":1,"deps":{},"ops":[{"t":"items","r":"i",'
          '"h":"000000000000001-000000-a","k":"update","f":{"x":[1]}}]}',
    ]) {
      expect(() => SyncSegment.decode(bad), throwsFormatException, reason: bad);
    }
  });

  test('carries only its own device\'s changes', () {
    expect(
      () => SyncSegment(device: 'a', seq: 1, dependencies: {}, ops: [op('b')]),
      throwsArgumentError,
    );
  });
}
