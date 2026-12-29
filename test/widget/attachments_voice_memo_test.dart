import 'dart:async';
import 'dart:io';

import 'package:cleartray/application/providers.dart'
    show attachmentRepositoryProvider;
import 'package:cleartray/data/repositories/attachment_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/item_edit/attachments_section.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
// The recorder's platform seam; not direct dependencies of the app.
// ignore: depend_on_referenced_packages
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
// ignore: depend_on_referenced_packages
import 'package:record_platform_interface/record_platform_interface.dart';

import '../support/harness.dart';

/// Records what [AttachmentsSection] attaches instead of copying files.
class _RecordingRepository extends AttachmentRepository {
  _RecordingRepository(TestEnv env) : super(env.db, env.clock, env.ids);

  final attached = <({String itemId, AttachmentKind kind, String? name})>[];

  @override
  Future<Attachment> attach({
    required String itemId,
    required AttachmentKind kind,
    required File source,
    String? originalName,
  }) async {
    attached.add((itemId: itemId, kind: kind, name: originalName));
    return Attachment(
      id: 'a${attached.length}',
      itemId: itemId,
      kind: kind,
      path: 'x',
      name: originalName,
      sizeBytes: 1,
      createdAt: DateTime(2026, 5, 14),
    );
  }

  @override
  Stream<List<Attachment>> watchForItem(String itemId) => Stream.value([
    Attachment(
      id: 'memo',
      itemId: itemId,
      kind: AttachmentKind.audio,
      path: 'memo.m4a',
      name: 'voice memo',
      sizeBytes: 250,
      createdAt: DateTime(2026, 5, 14),
    ),
  ]);
}

/// A recorder platform that only counts starts and stops.
class _FakeRecordPlatform extends Fake
    with MockPlatformInterfaceMixin
    implements RecordPlatform {
  int starts = 0;
  int stops = 0;
  bool recording = false;
  Completer<void>? startGate;

  @override
  Future<void> create(String recorderId) async {}

  @override
  Stream<RecordState> onStateChanged(String recorderId) => const Stream.empty();

  @override
  Future<bool> hasPermission(String recorderId, {bool request = true}) async =>
      true;

  @override
  Future<void> start(
    String recorderId,
    RecordConfig config, {
    required String path,
  }) async {
    starts++;
    await startGate?.future;
    recording = true;
  }

  @override
  Future<bool> isRecording(String recorderId) async => recording;

  @override
  Future<String?> stop(String recorderId) async {
    stops++;
    recording = false;
    return '/tmp/trayzero-test-memo.m4a';
  }

  @override
  Future<void> dispose(String recorderId) async {}
}

void main() {
  late TestEnv env;
  late _RecordingRepository repo;
  late _FakeRecordPlatform platform;
  late RecordPlatform previous;

  setUp(() async {
    env = await TestEnv.create();
    repo = _RecordingRepository(env);
    platform = _FakeRecordPlatform();
    previous = RecordPlatform.instance;
    RecordPlatform.instance = platform;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => Directory.systemTemp.path,
        );
    // The audio player's own channels are not needed here.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('xyz.luan/audioplayers.global'),
          (_) async => null,
        );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('xyz.luan/audioplayers'),
          (_) async => null,
        );
  });
  tearDown(() async {
    RecordPlatform.instance = previous;
    await env.dispose();
  });

  Future<void> pumpSection(WidgetTester tester, {Widget? replaceWith}) =>
      pumpApp(
        tester,
        replaceWith ??
            const Scaffold(body: AttachmentsSection(itemId: 'item')),
        env: env,
        extraOverrides: [attachmentRepositoryProvider.overrideWithValue(repo)],
      );

  testWidgets('leaving while recording attaches the memo', (tester) async {
    await pumpSection(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.mic_none));
    await tester.pumpAndSettle();
    expect(platform.starts, 1);
    expect(find.byIcon(Icons.stop), findsOneWidget);

    // The editor closes with the recorder still running.
    await pumpSection(tester, replaceWith: const SizedBox());
    await tester.pumpAndSettle();

    expect(platform.stops, 1);
    expect(repo.attached, hasLength(1));
    expect(repo.attached.single.kind, AttachmentKind.audio);
    expect(repo.attached.single.itemId, 'item');
  });

  testWidgets('a double tap starts the recorder once', (tester) async {
    platform.startGate = Completer<void>();
    await pumpSection(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.mic_none));
    await tester.tap(find.byIcon(Icons.mic_none));
    await tester.pump();
    platform.startGate!.complete();
    await tester.pumpAndSettle();
    expect(platform.starts, 1);
    expect(platform.stops, 0);
  });

  testWidgets('a default-named memo shows a localized label', (tester) async {
    await pumpSection(tester);
    await tester.pumpAndSettle();
    expect(find.text('voice memo'), findsNothing);
    expect(find.text('Voice memo'), findsOneWidget);
  });
}
