import 'package:cleartray/app/app.dart';
import 'package:cleartray/app/router.dart';
import 'package:cleartray/application/providers.dart';
import 'package:cleartray/application/sync/stale_devices.dart';
import 'package:cleartray/application/sync/sync_controller.dart';
import 'package:cleartray/core/clock.dart';
import 'package:cleartray/core/sync_location.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/common/compact_close_button.dart';
import 'package:cleartray/features/common/empty_state.dart';
import 'package:cleartray/features/common/item_list_keys.dart';
import 'package:cleartray/features/engage/do_desktop_layout.dart';
import 'package:cleartray/features/shell/desktop_sidebar.dart';
import 'package:cleartray/features/shell/desktop_sidebar_controller.dart';
import 'package:cleartray/features/sync/missing_changes_note.dart';
import 'package:cleartray/features/sync/sync_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

import '../support/harness.dart';

const _mac = TargetPlatformVariant({TargetPlatform.macOS});
final _now = DateTime(2026, 12, 19, 9);

DeviceContact _device(String name, DateTime lastSynced, {String? id}) =>
    (id: id ?? name, name: name, lastSynced: lastSynced);
final _phone = _device('Android phone', DateTime(2026, 12, 9, 15, 58));
final _tablet = _device('Tablet', DateTime(2026, 12, 12));

const _hosting = SyncStatus(
  loaded: true,
  membership: SyncMembership(
    spaceId: 'space',
    deviceId: 'mac',
    deviceName: 'Mac',
    location: LanHostLocation(hostId: 'mac'),
  ),
);

final _contacts = StateProvider<List<DeviceContact>>((_) => []);
final _status = StateProvider<SyncStatus?>((_) => _hosting);

Future<ProviderContainer> _boot(
  WidgetTester tester,
  List<DeviceContact> contacts, {
  Size size = const Size(1280, 800),
  double textScale = 1,
  bool items = true,
  Map<String, Object> prefs = const {},
}) async {
  ReceiveSharingIntent.setMockValues(
    initialMedia: [],
    mediaStream: const Stream.empty(),
  );
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final env = await TestEnv.create(
    now: _now,
    prefsValues: {'onboarding_complete_v1': true, ...prefs},
  );
  addTearDown(env.dispose);
  final c = env.container([
    sidebarSyncStatusProvider.overrideWith((ref) => ref.watch(_status)),
    syncDeviceContactsProvider.overrideWith(
      (ref) async => ref.watch(_contacts),
    ),
  ]);
  c.read(_contacts.notifier).state = contacts;
  if (items) {
    for (final id in ['a', 'b']) {
      await c
          .read(itemRepositoryProvider)
          .upsert(
            anItem(
              id: id,
              title: 'Action $id',
              status: ItemStatus.nextAction,
              createdAt: _now,
            ),
          );
    }
  }
  await tester.pumpWidget(
    UncontrolledProviderScope(container: c, child: const TrayzeroApp()),
  );
  await tester.pumpAndSettle();
  c.read(routerProvider).go('/do');
  await tester.pumpAndSettle();
  return c;
}

Finder _inSidebar(String text) =>
    find.descendant(of: find.byType(DesktopSidebar), matching: find.text(text));

const _noteText = 'Changes from Android phone since Dec 9 may be missing.';
final _close = find.descendant(
  of: find.byType(MissingChangesNote),
  matching: find.byType(CompactCloseButton),
);

void main() {
  testWidgets('the sidebar names the device; a sync and a problem come first', (
    tester,
  ) async {
    final c = await _boot(tester, [_phone]);
    final line = _inSidebar('Android phone last synced Dec 9');
    expect(line, findsOneWidget);
    expect(_inSidebar('Ready to sync'), findsNothing);
    final scheme = Theme.of(tester.element(line)).colorScheme;
    expect(tester.widget<Text>(line).style!.color, isNot(scheme.error));

    c.read(_status.notifier).state = _hosting.copyWith(running: true);
    await tester.pumpAndSettle();
    expect(_inSidebar('Syncing…'), findsOneWidget);
    c.read(_status.notifier).state = _hosting.copyWith(
      issue: () => SyncIssue.failed,
    );
    await tester.pumpAndSettle();
    expect(_inSidebar('Sync needs attention'), findsOneWidget);
    expect(line, findsNothing);
    c.read(_status.notifier).state = _hosting;
    await tester.pumpAndSettle();

    await tester.tap(line);
    await tester.pumpAndSettle();
    expect(find.byType(SyncScreen), findsOneWidget);
  }, variant: _mac);

  testWidgets('the sidebar counts several devices', (tester) async {
    await _boot(tester, [_phone, _tablet]);
    expect(_inSidebar("2 devices haven't synced lately"), findsOneWidget);
    expect(
      find.text('Recent changes from 2 devices may be missing.'),
      findsOneWidget,
    );
  }, variant: _mac);

  testWidgets('the note sits between the filters and the list, opens Sync '
      'devices, and both go once the device syncs', (tester) async {
    final c = await _boot(tester, [_phone]);
    final note = find.text(_noteText);
    expect(note, findsOneWidget);
    expect(
      tester.getTopLeft(note).dy,
      greaterThanOrEqualTo(
        tester.getBottomLeft(find.byType(EngageFilterBar)).dy,
      ),
    );
    expect(
      tester.getBottomLeft(note).dy,
      lessThan(tester.getTopLeft(find.text('Action a')).dy),
    );

    await tester.tap(
      find.descendant(
        of: find.byType(MissingChangesNote),
        matching: find.text('Sync devices'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(SyncScreen), findsOneWidget);
    c.read(routerProvider).go('/do');
    await tester.pumpAndSettle();
    expect(note, findsOneWidget);

    c.read(_contacts.notifier).state = [_device('Android phone', _now)];
    await tester.pumpAndSettle();
    expect(note, findsNothing);
    expect(tester.getSize(find.byType(MissingChangesNote)).height, 0);
    expect(_inSidebar('Ready to sync'), findsOneWidget);
  }, variant: _mac);

  testWidgets('closing the note lasts for this silence only', (tester) async {
    final c = await _boot(tester, [_phone]);
    await tester.tap(_close);
    await tester.pumpAndSettle();
    expect(find.text(_noteText), findsNothing);
    // The sidebar goes on saying it, and the list's keys work at once.
    expect(_inSidebar('Android phone last synced Dec 9'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyJ);
    await tester.pumpAndSettle();
    expect(ItemListKeys.activeSelection()!.selectedId, isNotNull);

    // Another device going silent is news; the closed one stays closed.
    c.read(_contacts.notifier).state = [_phone, _tablet];
    await tester.pumpAndSettle();
    expect(
      find.text('Changes from Tablet since Dec 12 may be missing.'),
      findsOneWidget,
    );
    await tester.tap(_close);
    await tester.pumpAndSettle();
    expect(_close, findsNothing);

    // The phone syncs, then falls silent again.
    c.read(_contacts.notifier).state = [_device('Android phone', _now)];
    await tester.pumpAndSettle();
    expect(_close, findsNothing);
    (c.read(clockProvider) as FakeClock).advance(const Duration(days: 4));
    await tester.pumpAndSettle();
    expect(
      find.text('Changes from Android phone since Dec 19 may be missing.'),
      findsOneWidget,
    );
  }, variant: _mac);

  testWidgets('a closed note stays closed on the next launch', (tester) async {
    await _boot(
      tester,
      [_phone],
      prefs: {
        'missing_changes_dismissed_v1': [
          'Android phone@${_phone.lastSynced.millisecondsSinceEpoch}',
        ],
      },
    );
    expect(_close, findsNothing);
    expect(_inSidebar('Android phone last synced Dec 9'), findsOneWidget);
  }, variant: _mac);

  testWidgets('J and K work with the note showing', (tester) async {
    await _boot(tester, [_phone]);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyJ);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.keyJ);
    await tester.pumpAndSettle();
    final second = ItemListKeys.activeSelection()!.selectedId;
    await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
    await tester.pumpAndSettle();
    final first = ItemListKeys.activeSelection()!.selectedId;
    expect({first, second}, {'a', 'b'});
    expect(find.text(_noteText), findsOneWidget);
  }, variant: _mac);

  testWidgets('an empty list keeps its message under the note', (tester) async {
    await _boot(tester, [_phone], items: false);
    expect(find.text(_noteText), findsOneWidget);
    expect(find.byType(EmptyState), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, variant: _mac);

  testWidgets('long names and large text fit, in German', (tester) async {
    await _boot(
      tester,
      [_device('Alexandras altes Android-Tablet Küche', _phone.lastSynced)],
      size: const Size(1280, 900),
      textScale: 1.5,
      prefs: {'app_locale': 'de'},
    );
    expect(
      _inSidebar(
        '„Alexandras altes Android-Tablet Küche“ zuletzt am 9. Dez. '
        'synchronisiert',
      ),
      findsOneWidget,
    );
    expect(_close, findsOneWidget);
    expect(tester.takeException(), isNull);
  }, variant: _mac);

  testWidgets(
    'phones do not show it',
    (tester) async {
      await _boot(tester, [_phone], size: const Size(390, 844));
      expect(find.text('Action a'), findsOneWidget);
      expect(find.byType(MissingChangesNote), findsNothing);
      expect(find.text(_noteText), findsNothing);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
    }),
  );
}
