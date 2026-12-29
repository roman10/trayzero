import 'package:cleartray/app/theme.dart';
import 'package:cleartray/application/providers.dart';
import 'package:cleartray/domain/entities/entities.dart';
import 'package:cleartray/features/projects/adaptive_project_field.dart';
import 'package:cleartray/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 11, 28);
  final projects = [
    for (final (id, title) in [
      ('p1', 'Launch plan'),
      ('p2', 'Kitchen remodel'),
    ])
      Project(
        id: id,
        title: title,
        status: ProjectStatus.active,
        createdAt: now,
        updatedAt: now,
      ),
  ];

  for (final scale in [1.0, 1.3, 2.0]) {
    for (final selectedId in [null, 'p1']) {
      testWidgets('chip labels fit at text scale $scale with '
          '${selectedId ?? 'no project'} selected', (tester) async {
        // Test glyphs are wide; leave room so the chips stay inline.
        await tester.binding.setSurfaceSize(const Size(1400, 640));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              areasProvider.overrideWith((ref) => Stream.value(const [])),
            ],
            child: MaterialApp(
              theme: AppTheme.light(),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(scale)),
                child: child!,
              ),
              home: Scaffold(
                body: Padding(
                  padding: const EdgeInsets.all(16),
                  child: AdaptiveProjectField(
                    projects: projects,
                    selectedId: selectedId,
                    onProject: (_) {},
                    onCreate: () {},
                    onPick: () {},
                    inlineSection: (chips) => chips,
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final labels = [
          'None',
          'Launch plan',
          'Kitchen remodel',
          'New project',
        ];
        for (final label in labels) {
          final paragraph = tester.renderObject<RenderParagraph>(
            find.text(label),
          );
          expect(paragraph.didExceedMaxLines, isFalse, reason: label);
        }

        // The checkmark is drawn at the avatar slot's height, so a slot with
        // no height draws a dot instead of a check.
        final selectedChip = find.widgetWithText(
          ChoiceChip,
          selectedId == null ? 'None' : 'Launch plan',
        );
        final avatarSlot = tester.getSize(
          find
              .descendant(
                of: selectedChip,
                matching: find.byType(AnimatedSwitcher),
              )
              .first,
        );
        expect(avatarSlot.height, greaterThanOrEqualTo(24));
        expect(avatarSlot.width, avatarSlot.height);
      });
    }
  }
}
