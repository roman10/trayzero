import 'dart:async';
import 'dart:convert';

import 'package:cleartray/application/providers.dart';
import 'package:cleartray/features/capture/share_intent_listener.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

import '../support/harness.dart';

class _Sharing extends ReceiveSharingIntent {
  final initial = Completer<List<SharedMediaFile>>();
  final events = StreamController<List<SharedMediaFile>>.broadcast();
  @override
  Future<List<SharedMediaFile>> getInitialMedia() => initial.future;
  @override
  Stream<List<SharedMediaFile>> getMediaStream() => events.stream;
  @override
  Future<void> reset() async {}
}

void main() {
  testWidgets(
    'iOS imports on launch and resume and can retry acknowledgment',
    (tester) async {
      final env = await TestEnv.create();
      addTearDown(env.dispose);
      final previous = ReceiveSharingIntent.instance;
      final sharing = _Sharing()..initial.complete([]);
      ReceiveSharingIntent.instance = sharing;
      addTearDown(() async {
        ReceiveSharingIntent.instance = previous;
        await sharing.events.close();
      });
      final pending = [
        {'receipt': 'first', 'text': 'https://example.com/cold'},
      ];
      var ackAttempts = 0;
      const channel = MethodChannel('app.cleartray/launch_link');
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'readExternalQueue') {
          expectSync(call.arguments, 'shared_text_captures');
          return jsonEncode(pending);
        }
        expectSync(call.method, 'acknowledgeExternalQueue');
        if (ackAttempts++ == 0) throw PlatformException(code: 'write_failed');
        final args = call.arguments as Map<Object?, Object?>;
        final receipts = args['receipts'] as List<Object?>;
        pending.removeWhere((entry) => receipts.contains(entry['receipt']));
        return null;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await pumpApp(
        tester,
        const Scaffold(body: ShareIntentListener(child: SizedBox())),
        env: env,
      );
      await tester.pump(const Duration(milliseconds: 100));
      final repo = env.container().read(itemRepositoryProvider);
      expect((await repo.allActive()).single.title, 'https://example.com/cold');
      expect(pending, hasLength(1));

      pending.add({'receipt': 'second', 'text': 'https://example.com/warm'});
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump(const Duration(milliseconds: 100));
      expect(pending, isEmpty);
      expect(
        (await repo.allActive()).map((item) => item.title),
        unorderedEquals([
          'https://example.com/cold',
          'https://example.com/warm',
        ]),
      );
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    },
    variant: const TargetPlatformVariant({TargetPlatform.iOS}),
  );

  testWidgets('long shared text does not split an emoji in the saved title', (
    tester,
  ) async {
    final env = await TestEnv.create();
    addTearDown(env.dispose);
    final previous = ReceiveSharingIntent.instance;
    final sharing = _Sharing();
    ReceiveSharingIntent.instance = sharing;
    addTearDown(() async {
      ReceiveSharingIntent.instance = previous;
      await sharing.events.close();
    });
    final prefix = List.filled(116, 'a').join();
    final text = '$prefix😀 continues after the title limit';
    sharing.initial.complete([
      SharedMediaFile(path: text, type: SharedMediaType.text),
    ]);
    await pumpApp(
      tester,
      const Scaffold(body: ShareIntentListener(child: SizedBox())),
      env: env,
    );
    await tester.pump(const Duration(milliseconds: 100));
    final items = await env
        .container()
        .read(itemRepositoryProvider)
        .allActive();
    expect(items, hasLength(1));
    expect(items.single.title, '$prefix…');
    expect(items.single.notes, text);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'cold and warm shares reach Inbox even while initial read is pending',
    (tester) async {
      final env = await TestEnv.create();
      addTearDown(env.dispose);
      final previous = ReceiveSharingIntent.instance;
      final sharing = _Sharing();
      ReceiveSharingIntent.instance = sharing;
      addTearDown(() async {
        ReceiveSharingIntent.instance = previous;
        await sharing.events.close();
      });
      await pumpApp(
        tester,
        const Scaffold(body: ShareIntentListener(child: SizedBox())),
        env: env,
      );
      sharing.events.add([
        SharedMediaFile(
          path: 'https://example.com/warm',
          type: SharedMediaType.url,
        ),
      ]);
      await tester.pump(const Duration(milliseconds: 100));
      sharing.initial.complete([
        SharedMediaFile(path: 'Cold shared text', type: SharedMediaType.text),
      ]);
      await tester.pump(const Duration(milliseconds: 100));
      final items = await env
          .container()
          .read(itemRepositoryProvider)
          .allActive();
      expect(
        items.map((i) => i.title),
        unorderedEquals(['https://example.com/warm', 'Cold shared text']),
      );
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
      expect(tester.takeException(), isNull);
    },
  );
}
