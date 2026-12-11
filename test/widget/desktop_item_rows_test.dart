import 'package:cleartray/app/app.dart';
import 'package:cleartray/app/router.dart';
import 'package:cleartray/application/providers.dart';
import 'package:cleartray/core/appearance_preferences.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/domain/project_sequence.dart';
import 'package:cleartray/features/common/desktop_menu.dart';
import 'package:cleartray/features/common/item_card.dart';
import 'package:cleartray/features/common/item_list_tile.dart';
import 'package:cleartray/features/common/item_row.dart';
import 'package:cleartray/features/common/redecide_actions.dart';
import 'package:cleartray/features/engage/engage_controller.dart';
import 'package:cleartray/features/item_edit/item_edit_screen.dart';
import 'package:cleartray/features/settings/settings_controller.dart';
import 'package:cleartray/features/shell/desktop_toolbar.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

import '../support/harness.dart';

void main() {
  const mac = TargetPlatformVariant({TargetPlatform.macOS});
  const desktop = TargetPlatformVariant({
    TargetPlatform.macOS,
    TargetPlatform.windows,
    TargetPlatform.linux,
  });
  final now = DateTime(2026, 5, 14, 9);

  Finder row(String title) =>
      find.ancestor(of: find.text(title), matching: find.byType(ItemRow));

  Text textIn(WidgetTester tester, Finder scope, String text) => tester
      .widget<Text>(find.descendant(of: scope, matching: find.text(text)));

  group('one row', () {
    late TestEnv env;

    setUp(() async {
      env = await TestEnv.create(
        now: now,
        prefsValues: {'today_enabled': true},
      );
      final c = env.container();
      await c
          .read(projectRepositoryProvider)
          .upsert(
            Project(
              id: 'site',
              title: 'Launch site',
              status: ProjectStatus.active,
              createdAt: now,
              updatedAt: now,
            ),
          );
    });
    tearDown(() => env.dispose());

    Future<void> pumpRows(
      WidgetTester tester,
      List<Widget> rows, {
      List<Override> overrides = const [],
      double width = 900,
    }) async {
      await tester.binding.setSurfaceSize(Size(width, 600));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await pumpApp(
        tester,
        Scaffold(body: Column(children: rows)),
        env: env,
        extraOverrides: overrides,
      );
      await tester.pumpAndSettle();
    }

    testWidgets('columns: project, time estimate, energy and due date', (
      tester,
    ) async {
      await pumpRows(tester, [
        ItemRow(
          item: anItem(
            id: 'copy',
            title: 'Write copy',
            status: ItemStatus.nextAction,
            projectId: 'site',
            dueAt: DateTime(2026, 5, 15),
          ).copyWith(timeEstimateMinutes: 30, energy: Energy.high),
          onTap: () {},
          onComplete: () {},
        ),
        ItemRow(
          item: anItem(
            id: 'late',
            title: 'Renew passport',
            status: ItemStatus.nextAction,
            dueAt: DateTime(2026, 5, 10),
          ),
          onTap: () {},
        ),
        ItemRow(
          item: anItem(
            id: 'later',
            title: 'Plan trip',
            status: ItemStatus.nextAction,
            dueAt: DateTime(2026, 6, 2),
          ),
          onTap: () {},
        ),
      ]);
      final scheme = Theme.of(tester.element(row('Write copy'))).colorScheme;

      final copy = row('Write copy');
      expect(
        find.descendant(of: copy, matching: find.text('Launch site')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: copy, matching: find.text('30m')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: copy, matching: find.byTooltip('High energy')),
        findsOneWidget,
      );
      // Soon is emphasised, late is in the error colour, later is quiet.
      expect(textIn(tester, copy, 'Tomorrow').style!.color, scheme.primary);
      expect(
        textIn(tester, copy, 'Tomorrow').style!.fontWeight,
        FontWeight.w600,
      );
      expect(
        textIn(tester, row('Renew passport'), 'May 10').style!.color,
        scheme.error,
      );
      expect(
        textIn(tester, row('Plan trip'), 'Jun 2').style!.color,
        scheme.onSurfaceVariant,
      );
      // The full due label is a tooltip away.
      expect(find.byTooltip('Due by May 15'), findsOneWidget);
      // About 34 px a row at 1x text.
      expect(tester.getSize(copy).height, lessThanOrEqualTo(36));
    }, variant: desktop);

    testWidgets('a deadline listed on Calendar shows its date once', (
      tester,
    ) async {
      Item deadline(String id, String title) => anItem(
        id: id,
        title: title,
        status: ItemStatus.nextAction,
        dueAt: DateTime(2026, 5, 16, 12),
      );
      await pumpRows(tester, [
        // On Calendar, the row says when; the due column would repeat it.
        ItemRow(
          item: deadline('cal', 'Send the lease'),
          secondary: ItemRowSecondary.when,
          onTap: () {},
        ),
        // Elsewhere the due column carries the date.
        ItemRow(item: deadline('next', 'File taxes'), onTap: () {}),
        // A badge in place of the text keeps the column.
        ItemRow(
          item: deadline('outline', 'Book venue'),
          secondary: ItemRowSecondary.when,
          secondaryBadge: const Text('Next'),
          onTap: () {},
        ),
      ]);
      final when = RegExp(r'^Sat 12:00\sPM$');
      final calendar = row('Send the lease');
      expect(
        find.descendant(of: calendar, matching: find.textContaining(when)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: calendar, matching: find.text('Sat')),
        findsNothing,
      );
      expect(
        find.descendant(of: row('File taxes'), matching: find.text('Sat')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: row('Book venue'), matching: find.text('Sat')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    }, variant: mac);

    testWidgets('what has no column is a marker with a tooltip', (
      tester,
    ) async {
      await pumpRows(
        tester,
        [
          ItemRow(
            item: anItem(
              id: 'm',
              title: 'Water plants',
              status: ItemStatus.nextAction,
              notes: 'Use the green can',
              isTwoMin: true,
              recurrence: Recurrence.weekly,
              waitingOn: 'Ana',
              deferUntil: DateTime(2026, 5, 20),
            ).copyWith(priority: ActionPriority.high),
            showPriority: true,
            projectStep: ProjectStepState.current,
            onTap: () {},
          ),
        ],
        overrides: [
          tagsProvider.overrideWith(
            (ref) => Stream.value(const [
              Tag(id: 'g', name: 'Garden'),
              Tag(id: 'h', name: 'Home'),
            ]),
          ),
          itemTagIdsProvider.overrideWith(
            (ref) => Stream.value(const {
              'm': ['g', 'h'],
            }),
          ),
          attachmentSummariesProvider.overrideWith(
            (ref) => Stream.value(const {'m': AttachmentSummary(images: 2)}),
          ),
        ],
      );
      expect(find.byTooltip('Use the green can'), findsOneWidget);
      expect(find.byTooltip('2 min'), findsOneWidget);
      expect(find.byTooltip('Priority: High'), findsOneWidget);
      expect(find.byTooltip('Waiting on Ana'), findsOneWidget);
      expect(find.byTooltip('Garden, Home'), findsOneWidget);
      expect(find.byTooltip('2 photos'), findsOneWidget);
      expect(find.byTooltip('Next'), findsOneWidget);
      expect(find.byIcon(Icons.repeat), findsOneWidget);
      expect(find.byIcon(Icons.schedule_send_outlined), findsOneWidget);
    }, variant: mac);

    testWidgets('every action is in the menu and on the keyboard', (
      tester,
    ) async {
      final calls = <String>[];
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await pumpRows(tester, [
        ItemRow(
          item: anItem(
            id: 'copy',
            title: 'Write copy',
            status: ItemStatus.nextAction,
            projectId: 'site',
          ),
          focusNode: focus,
          onTap: () => calls.add('open'),
          onComplete: () => calls.add('complete'),
          onDelete: () => calls.add('delete'),
          onMoveToProject: () => calls.add('move'),
          onToggleFocus: () => calls.add('star'),
          onStartSelection: () => calls.add('select'),
          actions: [
            (label: 'Choose section', onSelected: () => calls.add('file')),
          ],
        ),
      ]);

      // A secondary click opens the menu with everything the card offers.
      await tester.tap(row('Write copy'), buttons: kSecondaryButton);
      await tester.pumpAndSettle();
      for (final entry in [
        'Edit',
        'Mark complete',
        'Add to Today',
        'Move to project',
        'Open project',
        'Choose section',
        'Select',
        'Trash',
      ]) {
        expect(find.text(entry), findsOneWidget, reason: entry);
      }
      await tester.tap(find.text('Move to project'));
      await tester.pumpAndSettle();
      expect(calls, ['move']);

      // The ⋯ button appears on hover.
      bool menuShown() => tester
          .widget<Visibility>(
            find.ancestor(
              of: find.byIcon(Icons.more_horiz),
              matching: find.byType(Visibility),
            ),
          )
          .visible;
      expect(menuShown(), isFalse);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(row('Write copy')));
      await tester.pumpAndSettle();
      expect(menuShown(), isTrue);
      // Hover also offers the Today star.
      expect(find.byTooltip('Add to Today'), findsOneWidget);
      await tester.tap(find.byTooltip('Add to Today'));
      expect(calls, ['move', 'star']);

      // ⌘↩ completes and ⌘⌫ trashes while the row has focus.
      focus.requestFocus();
      await tester.pump();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
      expect(calls, ['move', 'star', 'complete', 'delete']);

      // ⌘-click starts selecting; a plain click opens.
      await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
      await tester.tap(find.text('Write copy'));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
      await tester.tap(find.text('Write copy'));
      await tester.pumpAndSettle();
      expect(calls, ['move', 'star', 'complete', 'delete', 'select', 'open']);
    }, variant: mac);

    testWidgets('the row menu is compact and stays off its row', (
      tester,
    ) async {
      await pumpRows(tester, [
        ItemRow(
          item: anItem(
            id: 'copy',
            title: 'Write copy',
            status: ItemStatus.nextAction,
            projectId: 'site',
          ),
          onTap: () {},
          onComplete: () {},
          onDelete: () {},
          onMoveToProject: () {},
        ),
      ]);
      final rowRect = tester.getRect(row('Write copy'));

      // Items are about 30px with 13px text, in groups with separators.
      Future<void> expectCompact() async {
        final items = find.byType(AppMenuItem<VoidCallback>);
        expect(items, findsNWidgets(5));
        for (final element in items.evaluate()) {
          final box = element.renderObject! as RenderBox;
          expect(box.size.height, lessThanOrEqualTo(32));
        }
        expect(find.byType(AppMenuDivider), findsNWidgets(2));
        final text = tester.widget<DefaultTextStyle>(
          find
              .descendant(
                of: find.widgetWithText(AppMenuItem<VoidCallback>, 'Edit'),
                matching: find.byType(DefaultTextStyle),
              )
              .first,
        );
        expect(text.style.fontSize, 13);
      }

      // A secondary click opens at the pointer, not above it.
      final click = rowRect.center;
      await tester.tapAt(click, buttons: kSecondaryButton);
      await tester.pumpAndSettle();
      await expectCompact();
      expect(tester.getTopLeft(find.text('Edit')).dy, greaterThan(click.dy));
      await tester.tapAt(const Offset(2, 590));
      await tester.pumpAndSettle();

      // The ⋯ button's menu opens below it.
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(rowRect.center);
      await tester.pumpAndSettle();
      final button = find.byIcon(Icons.more_horiz);
      await tester.tap(button);
      await tester.pumpAndSettle();
      await expectCompact();
      expect(
        tester.getTopLeft(find.text('Edit')).dy,
        greaterThan(tester.getRect(button).bottom - 1),
      );
    }, variant: mac);

    testWidgets('selection mode shows a check and toggles on a click', (
      tester,
    ) async {
      var toggles = 0;
      await pumpRows(tester, [
        ItemRow(
          item: anItem(id: 'r', title: 'Lease', status: ItemStatus.reference),
          selectionMode: true,
          selected: true,
          onToggleSelected: () => toggles++,
        ),
      ]);
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
      await tester.tap(find.text('Lease'));
      expect(toggles, 1);
      expect(find.byIcon(Icons.more_horiz), findsNothing);
    }, variant: mac);

    for (final (width, shown) in [
      (360.0, ['Tomorrow']),
      (280.0, <String>[]),
    ]) {
      testWidgets('a ${width.round()} px list drops columns before the title', (
        tester,
      ) async {
        await pumpRows(tester, width: width, [
          ItemRow(
            item: anItem(
              id: 'copy',
              title:
                  'Write copy for the launch announcement and the newsletter',
              status: ItemStatus.nextAction,
              projectId: 'site',
              dueAt: DateTime(2026, 5, 15),
            ).copyWith(timeEstimateMinutes: 30, energy: Energy.low),
            onTap: () {},
            onComplete: () {},
          ),
        ]);
        for (final column in ['Tomorrow', 'Launch site', '30m']) {
          expect(
            find.text(column),
            shown.contains(column) ? findsOneWidget : findsNothing,
            reason: column,
          );
        }
        expect(find.byTooltip('Low energy'), findsNothing);
        expect(tester.takeException(), isNull);
      }, variant: mac);
    }
  });

  group('lists', () {
    Future<ProviderContainer> boot(
      WidgetTester tester, {
      Size size = const Size(1280, 800),
      Map<String, Object> prefs = const {},
      String start = '/do',
    }) async {
      ReceiveSharingIntent.setMockValues(
        initialMedia: [],
        mediaStream: const Stream.empty(),
      );
      final env = await TestEnv.create(
        now: now,
        prefsValues: {
          'onboarding_complete_v1': true,
          'reference_tab_enabled_v1': false,
          'today_enabled': false,
          ...prefs,
        },
      );
      addTearDown(env.dispose);
      final container = env.container();
      await seed(container, now);
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const TrayzeroApp(),
        ),
      );
      await tester.pumpAndSettle();
      container.read(routerProvider).go(start);
      await tester.pumpAndSettle();
      return container;
    }

    Finder header(String text) => find.text(text, findRichText: true);

    testWidgets('Next actions group by context under small headers', (
      tester,
    ) async {
      final c = await boot(tester);
      expect(header('@Calls  2'), findsOneWidget);
      expect(header('@Home  1'), findsOneWidget);
      expect(header('No context  1'), findsOneWidget);
      expect(
        tester.getTopLeft(header('@Calls  2')).dy,
        lessThan(tester.getTopLeft(row('Call Sam')).dy),
      );
      expect(
        tester.getTopLeft(row('Call the bank')).dy,
        lessThan(tester.getTopLeft(header('@Home  1')).dy),
      );
      expect(
        tester.getTopLeft(header('No context  1')).dy,
        lessThan(tester.getTopLeft(row('Write copy')).dy),
      );
      // Grouped rows leave the context out of their secondary text.
      expect(
        find.descendant(of: row('Call Sam'), matching: find.text('@Calls')),
        findsNothing,
      );

      // One context picked: its header alone heads its rows.
      c.read(engageFilterProvider.notifier).setContext('calls');
      await tester.pumpAndSettle();
      expect(header('@Calls  2'), findsOneWidget);
      expect(header('@Home  1'), findsNothing);
      expect(row('Call Sam'), findsOneWidget);

      // Sorted by priority: one list, each row naming its context.
      c.read(engageFilterProvider.notifier).clear();
      await c
          .read(actionPriorityModeProvider.notifier)
          .set(ActionPriorityMode.highestFirst);
      await tester.pumpAndSettle();
      expect(header('@Home  1'), findsNothing);
      expect(
        find.descendant(of: row('Sweep porch'), matching: find.text('@Home')),
        findsOneWidget,
      );
    }, variant: mac);

    testWidgets('Calendar rows say when, and past-due rows keep re-decide', (
      tester,
    ) async {
      await boot(tester, start: '/calendar');
      expect(
        find.descendant(
          of: row('Dentist'),
          matching: find.textContaining(RegExp(r'^Sat 10:00\sAM$')),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: row('Conference'),
          matching: find.text('Wed, all day'),
        ),
        findsOneWidget,
      );
      expect(header('Needs re-decision  1 item past due'), findsOneWidget);
      final late = tester.widget<Text>(
        find.descendant(
          of: row('Pay deposit'),
          matching: find.textContaining(RegExp(r'^May 12 3:00\sPM$')),
        ),
      );
      expect(
        late.style!.color,
        Theme.of(tester.element(row('Pay deposit'))).colorScheme.error,
      );
      expect(find.byType(ReDecideActions), findsOneWidget);
      expect(find.text('Reschedule'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }, variant: mac);

    testWidgets('Waiting for rows name who', (tester) async {
      await boot(tester, start: '/waiting');
      expect(
        find.descendant(of: row('Logo from Ana'), matching: find.text('Ana')),
        findsOneWidget,
      );
      expect(find.byType(ItemCard), findsNothing);
    }, variant: mac);

    testWidgets('Reference rows file and select from their menu', (
      tester,
    ) async {
      final c = await boot(tester, start: '/reference');
      await c.read(referenceSectionRepositoryProvider).create('Manuals');
      await tester.pumpAndSettle();
      // Sections show as folders; the items are in All.
      await tester.tap(find.text('All references'));
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: row('Lease'), matching: find.text('Unfiled')),
        findsOneWidget,
      );
      // The bar counts the list, and the search field is compact.
      expect(
        find.descendant(
          of: find.byType(DesktopToolbar),
          matching: find.text('1 item'),
        ),
        findsOneWidget,
      );
      expect(
        tester.getSize(find.byType(TextField).first).height,
        lessThanOrEqualTo(40),
      );

      await tester.tap(row('Lease'), buttons: kSecondaryButton);
      await tester.pumpAndSettle();
      expect(find.text('Choose section'), findsOneWidget);
      // The menu's Select (the app bar has one too).
      await tester.tap(
        find.descendant(
          of: find.byWidgetPredicate((w) => w is PopupMenuItem),
          matching: find.text('Select'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('1 selected'), findsOneWidget);
      expect(tester.widget<ItemRow>(row('Lease')).selectionMode, isTrue);
    }, variant: mac);

    for (final (locale, title) in [
      (
        'de',
        'Steuererklärungsunterlagen für die Grundstücksverkehrsgenehmigung '
            'zusammenstellen und beim Finanzamt einreichen',
      ),
      (
        'ru',
        'Подготовить достопримечательности для делопроизводства и '
            'согласовать с вышестоящими инстанциями',
      ),
    ]) {
      for (final (mode, palette) in [
        (AppearanceMode.dark, AppPalette.violet),
        (AppearanceMode.light, AppPalette.teal),
      ]) {
        testWidgets('long $locale titles fit at large text, ${mode.id} '
            '${palette.id}', (tester) async {
          tester.platformDispatcher.textScaleFactorTestValue = 1.6;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          final c = await boot(
            tester,
            size: const Size(1100, 800),
            prefs: {
              'app_locale': locale,
              'theme_mode': mode.id,
              'app_palette': palette.id,
            },
          );
          await c
              .read(itemRepositoryProvider)
              .upsert(
                anItem(
                  id: 'long',
                  title: title,
                  status: ItemStatus.nextAction,
                  projectId: 'site',
                  contextId: 'calls',
                  dueAt: DateTime(2026, 5, 13),
                  notes: title,
                ).copyWith(timeEstimateMinutes: 120, energy: Energy.medium),
              );
          await tester.pumpAndSettle();
          expect(row(title), findsOneWidget);
          await tester.tap(row(title));
          await tester.pumpAndSettle();
          expect(find.byType(ItemEditScreen), findsOneWidget);
          for (final path in ['/calendar', '/waiting', '/someday']) {
            c.read(routerProvider).go(path);
            await tester.pumpAndSettle();
          }
          expect(tester.takeException(), isNull);
        }, variant: mac);
      }
    }

    testWidgets(
      'phones keep cards',
      (tester) async {
        await boot(tester, size: const Size(400, 800));
        expect(find.byType(ItemCard), findsWidgets);
        expect(find.byType(ItemRow), findsNothing);
        expect(ItemListTile.gap, 8);
      },
      variant: const TargetPlatformVariant({TargetPlatform.android}),
    );
  });
}

Future<void> seed(ProviderContainer c, DateTime now) async {
  final contexts = c.read(contextRepositoryProvider);
  await contexts.upsert(
    const GtdContext(
      id: 'calls',
      name: '@Calls',
      icon: 'phone',
      color: 0,
      sortOrder: 0,
    ),
  );
  await contexts.upsert(
    const GtdContext(
      id: 'home',
      name: '@Home',
      icon: 'home',
      color: 0,
      sortOrder: 1,
    ),
  );
  await c
      .read(projectRepositoryProvider)
      .upsert(
        Project(
          id: 'site',
          title: 'Launch site',
          status: ProjectStatus.active,
          createdAt: now,
          updatedAt: now,
        ),
      );
  final items = c.read(itemRepositoryProvider);
  for (final item in [
    anItem(
      id: 'call',
      title: 'Call Sam',
      status: ItemStatus.nextAction,
      contextId: 'calls',
    ),
    anItem(
      id: 'call2',
      title: 'Call the bank',
      status: ItemStatus.nextAction,
      contextId: 'calls',
    ),
    anItem(
      id: 'sweep',
      title: 'Sweep porch',
      status: ItemStatus.nextAction,
      contextId: 'home',
    ),
    anItem(
      id: 'copy',
      title: 'Write copy',
      status: ItemStatus.nextAction,
      projectId: 'site',
    ),
    anItem(
      id: 'wait',
      title: 'Logo from Ana',
      status: ItemStatus.waiting,
      waitingOn: 'Ana',
    ),
    anItem(id: 'boat', title: 'Learn to sail', status: ItemStatus.someday),
    anItem(id: 'lease', title: 'Lease', status: ItemStatus.reference),
    anItem(
      id: 'dentist',
      title: 'Dentist',
      status: ItemStatus.calendar,
      dueAt: DateTime(2026, 5, 16, 10),
    ),
    anItem(
      id: 'conf',
      title: 'Conference',
      status: ItemStatus.calendar,
      dueAt: DateTime(2026, 5, 20),
    ).copyWith(isAllDay: true),
    anItem(
      id: 'deposit',
      title: 'Pay deposit',
      status: ItemStatus.calendar,
      dueAt: DateTime(2026, 5, 12, 15),
    ),
  ]) {
    await items.upsert(item);
  }
}
