import 'package:cleartray/application/providers.dart'
    show attachmentRepositoryProvider;
import 'package:cleartray/core/home_widget_bridge.dart';
import 'package:cleartray/core/notification_scheduler.dart';
import 'package:cleartray/data/repositories/attachment_repository.dart';
import 'package:cleartray/data/repositories/item_repository.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/capture/share_intent_listener.dart';
import 'package:cleartray/features/item_edit/attachments_section.dart';
import 'package:cleartray/features/item_edit/item_edit_screen.dart';
import 'package:cleartray/features/settings/settings_screen.dart';
import 'package:cleartray/infrastructure/providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

class _VoiceMemoRepository extends AttachmentRepository {
  _VoiceMemoRepository(TestEnv env) : super(env.db, env.clock, env.ids);

  @override
  Stream<List<Attachment>> watchForItem(String itemId) => Stream.value([
    Attachment(
      id: 'memo',
      itemId: itemId,
      kind: AttachmentKind.audio,
      path: 'memo.m4a',
      name: 'Voice memo',
      sizeBytes: 250,
      createdAt: DateTime(2026, 5, 14),
    ),
  ]);

  @override
  Future<String> absolutePathOf(Attachment attachment) async => '/memo.m4a';
}

void main() {
  // The Mac app reads it before showing anything (`_startMacWidgets`).
  testWidgets(
    'platforms with widgets have a bridge to them',
    (tester) async {
      final services = ProviderContainer(
        overrides: defaultInfrastructureOverrides(),
      );
      addTearDown(services.dispose);
      expect(services.read(homeWidgetBridgeProvider), isNotNull);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.iOS,
      TargetPlatform.android,
      TargetPlatform.macOS,
    }),
  );

  testWidgets(
    'desktop Settings hides unsupported integrations',
    (tester) async {
      final env = await TestEnv.create();
      addTearDown(env.dispose);

      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1120, 1480);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      // No inbound share channel is registered on a desktop runner.
      await pumpApp(
        tester,
        const ShareIntentListener(child: SettingsScreen()),
        env: env,
      );
      await tester.pumpAndSettle();

      expect(find.text('Backup & restore'), findsOneWidget);
      expect(find.text('Never saved'), findsOneWidget);
      expect(find.text('Send feedback'), findsOneWidget);
      expect(find.text('Reminders'), findsNothing);
      expect(find.text('Calendar connection'), findsNothing);
      expect(find.text('Support Trayzero'), findsNothing);
      expect(find.text('Rate Trayzero'), findsNothing);
      expect(tester.takeException(), isNull);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.macOS,
      TargetPlatform.windows,
      TargetPlatform.linux,
    }),
  );

  testWidgets(
    'wide mobile Settings keeps mobile integrations',
    (tester) async {
      final env = await TestEnv.create();
      addTearDown(env.dispose);

      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1120, 1480);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await pumpApp(tester, const SettingsScreen(), env: env);
      await tester.pumpAndSettle();

      expect(find.text('Reminders'), findsOneWidget);
      expect(find.text('Calendar connection'), findsOneWidget);
      expect(find.text('Support Trayzero'), findsOneWidget);
      expect(find.text('Rate Trayzero'), findsOneWidget);
      expect(find.text('Never saved'), findsNothing);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.iOS,
      TargetPlatform.android,
    }),
  );

  testWidgets(
    'desktop saves a dated item without a reminder warning',
    (tester) async {
      final env = await TestEnv.create();
      addTearDown(env.dispose);
      final services = ProviderContainer(
        overrides: defaultInfrastructureOverrides(),
      );
      addTearDown(services.dispose);
      final scheduler = services.read(notificationSchedulerProvider);
      final dueAt = DateTime(2026, 5, 15, 19);
      final items = ItemRepository(env.db, env.clock);
      await items.upsert(
        anItem(
          id: 'deadline',
          title: 'Book a table',
          dueAt: dueAt,
          status: ItemStatus.calendar,
        ),
      );
      await pumpApp(
        tester,
        const ItemEditScreen(itemId: 'deadline'),
        env: env,
        extraOverrides: [
          notificationSchedulerProvider.overrideWithValue(scheduler),
        ],
      );
      await tester.pump(const Duration(milliseconds: 100));
      await tester.enterText(
        find.widgetWithText(TextField, 'Notes'),
        'Ask for a quiet table',
      );
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pumpAndSettle();

      final item = await items.getById('deadline');
      expect(item?.notes, 'Ask for a quiet table');
      expect(item?.dueAt, dueAt);
      expect(await scheduler.getPendingNotifications(), isEmpty);
      expect(find.textContaining("this won't alert you."), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.pump(const Duration(seconds: 2));
    },
    variant: TargetPlatformVariant.only(TargetPlatform.windows),
  );

  testWidgets(
    'desktop reports a playback error after a voice memo starts',
    (tester) async {
      final env = await TestEnv.create();
      addTearDown(env.dispose);
      final messenger = tester.binding.defaultBinaryMessenger;
      const player = MethodChannel('xyz.luan/audioplayers');
      const global = MethodChannel('xyz.luan/audioplayers.global');
      const globalEvents = MethodChannel('xyz.luan/audioplayers.global/events');
      const codec = StandardMethodCodec();
      late MethodChannel playerEvents;

      messenger.setMockMethodCallHandler(global, (_) async => null);
      messenger.setMockMethodCallHandler(globalEvents, (_) async => null);
      messenger.setMockMethodCallHandler(player, (call) async {
        if (call.method == 'create') {
          final id = call.arguments['playerId'];
          playerEvents = MethodChannel('xyz.luan/audioplayers/events/$id');
          messenger.setMockMethodCallHandler(playerEvents, (_) async => null);
        }
        if (call.method == 'setSourceUrl') {
          await messenger.handlePlatformMessage(
            playerEvents.name,
            codec.encodeSuccessEnvelope({
              'event': 'audio.onPrepared',
              'value': true,
            }),
            (_) {},
          );
        }
        return null;
      });

      await pumpApp(
        tester,
        const Scaffold(body: AttachmentsSection(itemId: 'item')),
        env: env,
        extraOverrides: [
          attachmentRepositoryProvider.overrideWithValue(
            _VoiceMemoRepository(env),
          ),
        ],
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Voice memo'));
      await tester.pump();
      expect(find.byIcon(Icons.pause), findsOneWidget);

      await messenger.handlePlatformMessage(
        playerEvents.name,
        codec.encodeErrorEnvelope(
          code: 'LinuxAudioError',
          message: 'Decode failed',
        ),
        (_) {},
      );
      await tester.pumpAndSettle();

      expect(find.text("Couldn't load this"), findsOneWidget);
      expect(find.byIcon(Icons.play_arrow), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pump(const Duration(seconds: 5));
    },
    variant: TargetPlatformVariant.only(TargetPlatform.linux),
  );
}
