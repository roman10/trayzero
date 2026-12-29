import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../application/assistant/assistant_approvals.dart';
import '../../application/assistant/assistant_controller.dart';
import '../../core/platform_capabilities.dart';
import '../../domain/assistant/assistant_client.dart';
import '../../l10n/gen/app_localizations.dart';
import 'assistant_labels.dart';
import 'assistant_limits_section.dart';
import 'press_guard.dart';

/// Shows the approval dialog for each assistant app that asks to connect
/// (ADR 0023 §3), and keeps the menu bar text in the app's language.
/// Desktop only; elsewhere it is just [child].
class AssistantApprovalHost extends ConsumerStatefulWidget {
  const AssistantApprovalHost({
    required this.router,
    required this.child,
    super.key,
  });

  final GoRouter router;
  final Widget child;

  @override
  ConsumerState<AssistantApprovalHost> createState() =>
      _AssistantApprovalHostState();
}

class _AssistantApprovalHostState extends ConsumerState<AssistantApprovalHost> {
  AssistantApprovalRequest? _showing;
  Locale? _labelsLocale;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!isDesktop) return;
    final locale = Localizations.maybeLocaleOf(context);
    if (locale == null || locale == _labelsLocale) return;
    _labelsLocale = locale;
    final l10n = AppLocalizations.of(context);
    unawaited(
      ref
          .read(assistantControllerProvider.notifier)
          .setStatusLabels(
            inUse: l10n.assistantsMenuInUse('{clients}'),
            open: l10n.assistantsMenuOpen,
            quit: l10n.assistantsMenuQuit,
          ),
    );
  }

  void _showNext(List<AssistantApprovalRequest> pending) {
    if (_showing != null || pending.isEmpty) return;
    final request = pending.first;
    final approvals = ref.read(assistantApprovalsProvider);
    _showing = request;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (request.isAnswered) {
        _showing = null;
        if (mounted) _showNext(approvals.pending);
        return;
      }
      final navigatorContext =
          widget.router.routerDelegate.navigatorKey.currentContext;
      if (!mounted || navigatorContext == null || !navigatorContext.mounted) {
        _showing = null;
        // The first page is not up yet: try again on the next frame.
        if (mounted) _showNext(approvals.pending);
        return;
      }
      final access = await showAssistantApprovalDialog(
        navigatorContext,
        request,
      );
      approvals.answer(request, access);
      _showing = null;
      if (mounted) _showNext(approvals.pending);
    });
    // A post-frame callback does not ask for the frame it waits on.
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  @override
  void initState() {
    super.initState();
    if (isDesktop) {
      ref.listenManual(
        assistantApprovalRequestsProvider,
        (_, next) => _showNext(next.valueOrNull ?? const []),
        fireImmediately: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}

/// Asks whether [request]'s app may use Trayzero. Returns the access chosen,
/// or null for Don't allow. Closes by itself if the request times out.
Future<AssistantAccess?> showAssistantApprovalDialog(
  BuildContext context,
  AssistantApprovalRequest request,
) => showDialog<AssistantAccess>(
  context: context,
  barrierDismissible: false,
  useRootNavigator: true,
  builder: (_) => AssistantApprovalDialog(request: request),
);

class AssistantApprovalDialog extends StatefulWidget {
  const AssistantApprovalDialog({required this.request, super.key});

  final AssistantApprovalRequest request;

  @override
  State<AssistantApprovalDialog> createState() =>
      _AssistantApprovalDialogState();
}

class _AssistantApprovalDialogState extends State<AssistantApprovalDialog> {
  AssistantAccess _access = AssistantAccess.capture;

  @override
  void initState() {
    super.initState();
    // Answered elsewhere (the time limit): close without an answer.
    widget.request.answer.then((_) {
      if (_closed || !mounted) return;
      final route = ModalRoute.of(context);
      if (route == null || !route.isActive) return;
      _closed = true;
      // Not pop: another dialog may be on top.
      Navigator.of(context).removeRoute(route);
    });
  }

  var _closed = false;

  void _close(AssistantAccess? access) {
    if (_closed) return;
    _closed = true;
    Navigator.of(context).pop(access);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    final key = widget.request.key;
    return AlertDialog(
      icon: Icon(Icons.terminal_rounded, color: scheme.primary),
      title: Text(l10n.assistantsApproveTitle(key.displayName)),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (key.parentPath case final path?)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    l10n.assistantsApproveFrom(path),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              Text(
                l10n.assistantsApproveQuestion,
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: 4),
              RadioGroup<AssistantAccess>(
                groupValue: _access,
                onChanged: (v) => setState(() => _access = v ?? _access),
                child: Column(
                  children: [
                    for (final level in AssistantAccess.values)
                      RadioListTile<AssistantAccess>(
                        key: ValueKey('assistant-access-${level.name}'),
                        value: level,
                        contentPadding: EdgeInsets.zero,
                        title: Text(level.label(l10n)),
                        subtitle: Text(level.description(l10n)),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              const AssistantHiddenAreasNote(),
              const SizedBox(height: 8),
              Text(
                l10n.assistantsApproveWarning,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => _close(null),
          child: Text(l10n.assistantsDontAllow),
        ),
        PressGuard(
          builder: (_, ready) => FilledButton(
            onPressed: ready ? () => _close(_access) : null,
            child: Text(l10n.assistantsAllow),
          ),
        ),
      ],
    );
  }
}
