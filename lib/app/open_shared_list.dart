import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/import/shared_project_text.dart';
import '../domain/share/share_link.dart';
import '../l10n/gen/app_localizations.dart';
import 'router.dart';

/// Where a shared list is previewed before anything is written.
const sharedListPreviewLocation = '/import/shared';

/// Opens a share link (`cleartray://share#v1.…` or the https `/s` page
/// link, ADR 0018): previews its list, or explains why it cannot be read.
Future<void> openShareLink(ProviderContainer container, Uri uri) async {
  final taskPaper = decodeShareLink(uri);
  if (taskPaper != null) return openSharedTaskPaper(container, taskPaper);

  final router = container.read(routerProvider);
  await openDeepLink(router, '/inbox');
  WidgetsBinding.instance.addPostFrameCallback((_) {
    final context = router.routerDelegate.navigatorKey.currentContext;
    if (context == null || !context.mounted) return;
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).shareLinkBroken)),
    );
  });
  WidgetsBinding.instance.scheduleFrame();
}

/// The single entry point for a list another Trayzero user shared, as
/// TaskPaper text: opens the shared-list preview (ADR 0017), where nothing
/// is written until the user confirms and "Add as 1 Inbox item" stays open.
Future<void> openSharedTaskPaper(
  ProviderContainer container,
  String taskPaper,
) async {
  final SharedProjectImport shared = (original: taskPaper, text: taskPaper);
  unawaited(
    container
        .read(routerProvider)
        .push<void>(sharedListPreviewLocation, extra: shared),
  );
}
