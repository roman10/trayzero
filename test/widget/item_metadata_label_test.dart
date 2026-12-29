import 'package:cleartray/features/common/item_metadata_label.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const project = 'Renovate the study and the hallway';

  Future<void> pumpLabel(WidgetTester tester, {String? suffix}) =>
      tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 300,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: ItemMetadataLabel(
                    text: project,
                    suffix: suffix,
                    icon: Icons.folder,
                    maxLines: 2,
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

  RenderParagraph paragraph(WidgetTester tester, String text) =>
      tester.renderObject<RenderParagraph>(find.text(text));

  testWidgets('without a suffix the label wraps to its line limit', (
    tester,
  ) async {
    await pumpLabel(tester);
    expect(find.text(' › '), findsNothing);
    expect(paragraph(tester, project).didExceedMaxLines, isFalse);
    expect(tester.getSize(find.text(project)).height, greaterThan(20));
  });

  testWidgets('a suffix keeps one line and shortens the text first', (
    tester,
  ) async {
    await pumpLabel(tester, suffix: 'Shelves');
    expect(paragraph(tester, project).didExceedMaxLines, isTrue);
    expect(tester.getSize(find.text(project)).height, lessThan(20));
    expect(paragraph(tester, 'Shelves').didExceedMaxLines, isFalse);
    // The shortened text ends where its last glyph does, leaving no gap
    // before the separator.
    final shortened = paragraph(tester, project);
    final painted = shortened.getBoxesForSelection(
      const TextSelection(baseOffset: 0, extentOffset: project.length),
    );
    expect(shortened.size.width, closeTo(painted.last.right, 0.5));
    expect(shortened.size.width, lessThan(shortened.constraints.maxWidth));
    // The separator keeps the space after its mark.
    final mark = paragraph(
      tester,
      ' › ',
    ).getBoxesForSelection(const TextSelection(baseOffset: 0, extentOffset: 2));
    expect(
      tester.getSize(find.text(' › ')).width,
      greaterThan(mark.last.right),
    );

    final semantics = tester.ensureSemantics();
    expect(find.bySemanticsLabel('$project › Shelves'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('a long suffix keeps at most half the width', (tester) async {
    const section = 'Shelves, cupboards, and the reading nook by the window';
    await pumpLabel(tester, suffix: section);
    expect(paragraph(tester, section).didExceedMaxLines, isTrue);
    expect(tester.getSize(find.text(section)).width, lessThanOrEqualTo(150));
    expect(tester.getSize(find.text(project)).width, greaterThan(40));
  });
}
