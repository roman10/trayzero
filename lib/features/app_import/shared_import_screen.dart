import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/import/import_plan.dart';
import '../../domain/import/shared_project_text.dart';
import 'app_import_controller.dart';
import 'app_import_source_screen.dart';

/// `/import/shared`: a Project shared into the app as text (ADR 0017),
/// previewed at once by the plain-text importer. Import, "Add as 1 Inbox
/// item" and Cancel all close the page.
class SharedImportScreen extends ConsumerStatefulWidget {
  const SharedImportScreen({required this.shared, super.key});
  final SharedProjectImport shared;

  @override
  ConsumerState<SharedImportScreen> createState() => _SharedImportScreenState();
}

class _SharedImportScreenState extends ConsumerState<SharedImportScreen> {
  @override
  void initState() {
    super.initState();
    // After the first build, so the page already holds the (auto-disposed)
    // import controller when the preview starts.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref
          .read(appImportControllerProvider.notifier)
          .pasteText(ImportSourceApp.plainText, widget.shared.text);
    });
  }

  @override
  Widget build(BuildContext context) => AppImportSourceScreen(
    source: ImportSourceApp.plainText,
    sharedText: widget.shared,
  );
}
