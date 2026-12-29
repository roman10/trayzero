import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/updates/update_controller.dart';
import '../../core/app_updates.dart';
import '../../l10n/gen/app_localizations.dart';
import '../settings/feedback_links.dart' show externalLinkLauncherProvider;

/// Finds the update notice in tests.
const updateNoticeKey = ValueKey('update_notice');

/// Starts desktop update checks and shows the "new version available"
/// notice over the bottom corner of the page: calm, non-modal, never taking
/// focus. Windows and Linux only; on macOS Sparkle shows its own window and
/// the controller never sets a notice. Place it below the pages'
/// [ScaffoldMessenger].
class UpdateNoticeHost extends ConsumerStatefulWidget {
  const UpdateNoticeHost({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<UpdateNoticeHost> createState() => _UpdateNoticeHostState();
}

class _UpdateNoticeHostState extends ConsumerState<UpdateNoticeHost> {
  @override
  void initState() {
    super.initState();
    unawaited(ref.read(updateControllerProvider.notifier).start());
  }

  @override
  Widget build(BuildContext context) {
    final notice = ref.watch(updateControllerProvider.select((s) => s.notice));
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        if (notice != null)
          PositionedDirectional(
            end: 16,
            bottom: 16,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: 380,
                maxHeight: MediaQuery.sizeOf(context).height - 32,
              ),
              child: UpdateNoticeCard(release: notice),
            ),
          ),
      ],
    );
  }
}

class UpdateNoticeCard extends ConsumerWidget {
  const UpdateNoticeCard({required this.release, super.key});

  final AppRelease release;

  Future<void> _open(BuildContext context, WidgetRef ref, Uri uri) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final message = AppLocalizations.of(context).moreCouldntOpenLink;
    var opened = false;
    try {
      opened = await ref.read(externalLinkLauncherProvider)(uri);
    } catch (_) {}
    if (!opened) {
      messenger?.showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final controller = ref.read(updateControllerProvider.notifier);
    final critical = release.critical;
    final managed = ref.watch(packageManagedUpdatesProvider);
    final (background, foreground) = critical
        ? (scheme.primaryContainer, scheme.onPrimaryContainer)
        : (scheme.secondaryContainer, scheme.onSecondaryContainer);
    final buttonStyle = TextButton.styleFrom(
      foregroundColor: foreground,
      minimumSize: const Size(48, 36),
    );
    return Semantics(
      container: true,
      liveRegion: true,
      child: Material(
        key: updateNoticeKey,
        color: background,
        elevation: 3,
        borderRadius: BorderRadius.circular(14),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 14, 8, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    critical
                        ? Icons.priority_high_rounded
                        : Icons.system_update_alt_outlined,
                    color: foreground,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l.updateAvailableTitle(release.version),
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: foreground,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              if (critical || !managed) ...[
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 36, end: 8),
                  child: Text(
                    critical ? l.updateCriticalBody : l.updateAvailableBody,
                    style: TextStyle(color: foreground),
                  ),
                ),
              ],
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Wrap(
                  alignment: WrapAlignment.end,
                  children: [
                    TextButton(
                      style: buttonStyle,
                      onPressed: () => _open(
                        context,
                        ref,
                        release.releaseNotesUrl ?? desktopDownloadPage,
                      ),
                      child: Text(l.updateReleaseNotes),
                    ),
                    if (!critical) ...[
                      TextButton(
                        key: const ValueKey('update_notice_skip'),
                        style: buttonStyle,
                        onPressed: controller.skipNotice,
                        child: Text(l.updateSkipVersion),
                      ),
                      TextButton(
                        key: const ValueKey('update_notice_later'),
                        style: buttonStyle,
                        onPressed: controller.snoozeNotice,
                        child: Text(l.updateLater),
                      ),
                    ],
                    if (!managed)
                      TextButton(
                        key: const ValueKey('update_notice_download'),
                        style: buttonStyle,
                        onPressed: () async {
                          await _open(context, ref, release.downloadUrl);
                          controller.hideNotice();
                        },
                        child: Text(l.updateDownload),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Check for updates" from Settings or the command palette: checks now and
/// says what it found. A newer version shows as the notice; on macOS Sparkle
/// answers in its own window.
Future<void> runUpdateCheck(BuildContext context, WidgetRef ref) async {
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.maybeOf(context);
  final result = await ref.read(updateControllerProvider.notifier).checkNow();
  final message = switch (result) {
    UpToDate() => l.updatesUpToDate,
    UpdateCheckFailed() => l.updatesCheckFailed,
    UpdateAvailable() || UpdateCheckHandedOff() => null,
  };
  if (message != null) {
    messenger?.showSnackBar(SnackBar(content: Text(message)));
  }
}
