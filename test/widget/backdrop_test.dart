import 'dart:async';

import 'package:cleartray/app/theme.dart';
import 'package:cleartray/features/capture/capture_sheet.dart';
import 'package:cleartray/features/common/adaptive_sheet.dart';
import 'package:cleartray/features/settings/backup_io.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/harness.dart';

/// Some dialogs and sheets are built as routes, without the function that
/// picks Material's backdrop. All of them darken the page alike.
void main() {
  late TestEnv env;
  setUp(() async => env = await TestEnv.create());
  tearDown(() => env.dispose());

  for (final (name, show) in <(String, void Function(BuildContext))>[
    (
      'dialog',
      (c) => unawaited(
        showDialog<void>(context: c, builder: (_) => const Dialog()),
      ),
    ),
    (
      'sheet',
      (c) => unawaited(
        showAdaptiveSheet<void>(context: c, builder: (_) => const SizedBox()),
      ),
    ),
    ('capture', (c) => unawaited(showCaptureSheet(c))),
    (
      'progress',
      (c) => unawaited(
        withProgress(c, 'Working', () => Completer<void>().future),
      ),
    ),
  ]) {
    testWidgets(
      '$name darkens the page as every other',
      (tester) async {
        await pumpApp(
          tester,
          const Scaffold(body: SizedBox(key: Key('page'))),
          env: env,
          theme: AppTheme.dark(),
        );
        final context = tester.element(find.byKey(const Key('page')));
        show(context);
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));

        final barriers = tester.widgetList<ModalBarrier>(
          find.byType(ModalBarrier),
        );
        expect(
          barriers.last.color,
          Theme.of(context).colorScheme.scrim.withValues(alpha: 0.32),
        );
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.android,
        TargetPlatform.macOS,
      }),
    );
  }
}
