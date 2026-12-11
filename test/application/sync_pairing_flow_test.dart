import 'package:cleartray/application/sync/answer_join_request.dart';
import 'package:cleartray/application/sync/list_join_requests.dart';
import 'package:cleartray/application/sync/request_to_join.dart';
import 'package:cleartray/domain/sync/sync_problem.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/sync_sim.dart';

void main() {
  late SimSpace space;
  setUp(() => space = SimSpace());
  tearDown(() => space.close());

  test('a new device joins by approval and then syncs', () async {
    final a = await space.device('a');
    await a.db.customStatement(
      "INSERT INTO areas (id, name) VALUES ('home', 'Home')",
    );
    await a.sync();
    final b = await space.device('b', enable: false);

    final request = await b.requestToJoin();
    expect(await request.poll(), isA<WaitingForMember>());

    final pending = await ListJoinRequests(spaces: a.spaces, clock: a.clock)();
    expect(pending.single.deviceName, 'b');
    final approval = await AnswerJoinRequest(spaces: a.spaces)(pending.single);

    final shown = (await request.poll()) as ConfirmCodeOnMember;
    final confirm = (await approval.poll()) as ConfirmCode;
    expect(shown.code, confirm.code);

    expect(await approval.approve(confirm.code), isTrue);
    expect(await request.poll(), isA<JoinedSpaceNow>());
    expect(await b.keyring.read((await b.store.state())!.spaceId), space.key);

    await space.settle();
    expect(await b.syncedContent(), await a.syncedContent());
    expect(await ListJoinRequests(spaces: a.spaces, clock: a.clock)(), isEmpty);
  });

  test('a declined device stays out', () async {
    final a = await space.device('a');
    final b = await space.device('b', enable: false);
    final request = await b.requestToJoin();
    final pending = await ListJoinRequests(spaces: a.spaces, clock: a.clock)();
    final approval = await AnswerJoinRequest(spaces: a.spaces)(pending.single);
    await request.poll();
    await approval.decline();
    expect(await request.poll(), isA<JoinDeclined>());
    expect(await b.store.state(), isNull);
  });

  test('asking at a folder without a space says so', () async {
    final b = await space.device('b', enable: false);
    await expectLater(b.requestToJoin(), throwsA(isA<NotASyncSpace>()));
  });

  test('a device already in sync cannot ask again', () async {
    final a = await space.device('a');
    await expectLater(a.requestToJoin(), throwsStateError);
  });

  test('a cancelled request disappears for members', () async {
    final a = await space.device('a');
    final b = await space.device('b', enable: false);
    final request = await b.requestToJoin();
    await request.cancel();
    expect(await ListJoinRequests(spaces: a.spaces, clock: a.clock)(), isEmpty);
  });

  test('leaving the join screen as the key arrives does not join', () async {
    final a = await space.device('a');
    final b = await space.device('b', enable: false);
    final request = await b.requestToJoin();
    await request.poll();
    final pending = await ListJoinRequests(spaces: a.spaces, clock: a.clock)();
    final approval = await AnswerJoinRequest(spaces: a.spaces)(pending.single);
    await request.poll();
    final confirm = (await approval.poll()) as ConfirmCode;
    expect(await approval.approve(confirm.code), isTrue);

    final arriving = request.poll(); // On its way when the person leaves.
    expect(await request.cancel(), isFalse);
    expect(await arriving, isA<WaitingForMember>());
    expect(await b.store.state(), isNull);
  });

  test('an answer elsewhere stays the answer', () async {
    final a = await space.device('a');
    final c = await space.device('c');
    final b = await space.device('b', enable: false);
    final request = await b.requestToJoin();
    await request.poll();
    final pending = await ListJoinRequests(spaces: a.spaces, clock: a.clock)();
    final fromA = await AnswerJoinRequest(spaces: a.spaces)(pending.single);
    final fromC = await AnswerJoinRequest(spaces: c.spaces)(pending.single);
    await request.poll();
    final progress = [await fromA.poll(), await fromC.poll()];
    final chosen = progress[0] is ConfirmCode ? fromA : fromC;
    final other = identical(chosen, fromA) ? fromC : fromA;
    final code = ((await chosen.poll()) as ConfirmCode).code;
    expect(await other.poll(), isA<HandledElsewhere>());
    expect(await other.approve(code), isFalse);
    expect(await other.poll(), isA<HandledElsewhere>());
    expect(await chosen.approve(code), isTrue);
    expect(await request.poll(), isA<JoinedSpaceNow>());
  });
}
