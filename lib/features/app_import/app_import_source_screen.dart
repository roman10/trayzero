import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../application/providers.dart';
import '../../core/microsoft_todo_gateway.dart';
import '../../core/platform_capabilities.dart';
import '../../domain/entities/entities.dart';
import '../../domain/import/import_choice.dart';
import '../../domain/import/import_plan.dart';
import '../../domain/import/import_resolution.dart';
import '../../domain/import/shared_project_text.dart';
import '../../l10n/gen/app_localizations.dart';
import '../settings/feedback_links.dart' show externalLinkLauncherProvider;
import '../common/adaptive_sheet.dart';
import '../common/localized_entity_labels.dart';
import '../common/readable_page_body.dart';
import '../settings/settings_controller.dart';
import '../shell/desktop_toolbar.dart' show ShellAppBar;
import 'app_import_controller.dart';
import 'import_reminder_warning.dart';
import 'import_source_catalog.dart';

/// One source's page (`/settings/import/:source`, ADR 0008): its numbered
/// steps and a pinned primary action, then every later step of the flow
/// (list choice, preview, import, undo) in place.
class AppImportSourceScreen extends ConsumerWidget {
  const AppImportSourceScreen({
    super.key,
    required this.source,
    this.fromOnboarding = false,
    this.sharedText,
  });

  final bool fromOnboarding;

  final ImportSourceApp source;

  /// Text shared into the app as a Project (ADR 0017). The page then
  /// previews it straight away, offers to keep it as one Inbox item instead,
  /// and closes back to wherever the user was.
  final SharedProjectImport? sharedText;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    // The controller is autoDispose, so entering a source page usually starts
    // clean. If two source pages are stacked (fast double tap on the list),
    // they share the controller: ignore state that belongs to another source
    // so this page never shows that source's preview or result.
    final shared = ref.watch(appImportControllerProvider);
    final state = shared.source == null || shared.source == source
        ? shared
        : const AppImportState();
    final controller = ref.read(appImportControllerProvider.notifier);
    final inPreview =
        state.step == AppImportStep.preview ||
        state.step == AppImportStep.importing;
    final fromShare = sharedText != null;
    final finishOnBack =
        !fromShare &&
        (state.viewingHistory ||
            (fromOnboarding && state.step == AppImportStep.done));
    void leave() {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/inbox');
      }
    }

    Future<void> addToInbox() async {
      final messenger = ScaffoldMessenger.maybeOf(context);
      final added = l10n.sharedAddedToInbox(1);
      await ref.read(captureSharedTextProvider)(sharedText!.original);
      if (!context.mounted) return;
      leave();
      messenger?.showSnackBar(SnackBar(content: Text(added)));
    }

    final sharedActions = fromShare
        ? (cancel: leave, addToInbox: addToInbox)
        : null;

    Future<void> finish() async {
      if (fromShare) {
        leave();
      } else if (state.viewingHistory) {
        controller.reset();
      } else if (!fromOnboarding) {
        context.go('/settings');
      } else if (state.step == AppImportStep.undone) {
        context.go('/onboarding');
      } else {
        final groups = state.receipt?.titlesByStatus;
        final destination =
            groups == null ||
                groups.isEmpty ||
                groups.containsKey(ItemStatus.inbox)
            ? '/inbox'
            : groups.containsKey(ItemStatus.nextAction)
            ? '/do'
            : '/review';
        // Completing onboarding recreates the router. Navigate on its successor.
        final container = ProviderScope.containerOf(context, listen: false);
        await ref.read(onboardingCompleteProvider.notifier).complete();
        container.read(routerProvider).go(destination);
      }
    }

    return PopScope(
      // Back from the preview or list choice returns to the source page;
      // nothing is written. Back never interrupts a write in progress.
      canPop:
          !state.busy &&
          (fromShare ||
              (!finishOnBack &&
                  state.step != AppImportStep.preview &&
                  state.step != AppImportStep.appleLists)),
      onPopInvokedWithResult: (didPop, _) {
        if (didPop || state.busy) return;
        if (finishOnBack) {
          finish();
        } else {
          controller.reset();
        }
      },
      child: Scaffold(
        appBar: (inPreview
            ? AppBar(
                leading: IconButton(
                  icon: const Icon(Icons.close),
                  tooltip: l10n.cancel,
                  onPressed: state.busy
                      ? null
                      : fromShare
                      ? leave
                      : controller.reset,
                ),
                title: Text(l10n.importReviewTitle),
              )
            : AppBar(
                title: Text(
                  fromShare
                      ? l10n.importReviewTitle
                      : importSpec(source).name(l10n),
                ),
              )).inShell(context),
        body: ReadablePageBody(
          child: switch (state.step) {
            AppImportStep.appleLists => _AppleLists(state: state),
            AppImportStep.reading when state.appleLists.isNotEmpty =>
              _AppleLists(state: state),
            AppImportStep.sources || AppImportStep.reading when fromShare =>
              _SharedReading(state: state, actions: sharedActions!),
            AppImportStep.sources ||
            AppImportStep.reading => _SourceSteps(source: source, state: state),
            AppImportStep.preview || AppImportStep.importing => _Preview(
              state: state,
              shared: sharedActions,
            ),
            AppImportStep.done ||
            AppImportStep.undoing => _Result(state: state, onFinish: finish),
            AppImportStep.undone => _Undone(state: state, onFinish: finish),
          },
        ),
      ),
    );
  }
}

/// What the preview of shared Project text offers besides importing.
typedef _SharedActions = ({
  VoidCallback cancel,
  Future<void> Function() addToInbox,
});

/// Shared text being read; if it cannot be previewed after all, the text can
/// still go to the Inbox.
class _SharedReading extends StatelessWidget {
  const _SharedReading({required this.state, required this.actions});
  final AppImportState state;
  final _SharedActions actions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (state.error == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _ErrorBanner(_errorText(state, l10n)),
        const SizedBox(height: 16),
        FilledButton.icon(
          style: _tallButton,
          onPressed: actions.addToInbox,
          icon: const Icon(Icons.inbox_outlined),
          label: Text(l10n.importSharedAddToInbox, textAlign: TextAlign.center),
        ),
        const SizedBox(height: 8),
        TextButton(
          style: _tallButton,
          onPressed: actions.cancel,
          child: Text(l10n.cancel),
        ),
      ],
    );
  }
}

/// Buttons in this flow meet the 48dp touch target at any text size; desktop
/// keeps its own size.
ButtonStyle? get _tallButton => isDesktop
    ? null
    : const ButtonStyle(minimumSize: WidgetStatePropertyAll(Size(64, 48)));

String _errorText(AppImportState state, AppLocalizations l10n) =>
    switch (state.error!) {
      AppImportError.unrecognized => l10n.importErrorUnrecognized(
        importSpec(state.source!).name(l10n),
      ),
      AppImportError.noTasks => l10n.importErrorNoTasks,
      AppImportError.unreadable => l10n.importErrorUnreadable,
      AppImportError.invalidJson => l10n.importErrorInvalidJson,
      AppImportError.encrypted => l10n.importErrorEncrypted,
      AppImportError.writeFailed => l10n.importErrorWrite,
      AppImportError.undoFailed => l10n.importErrorUndo,
      AppImportError.microsoftSignIn => l10n.importMicrosoftSignInError,
      AppImportError.microsoftPermission => l10n.importMicrosoftPermissionError,
      AppImportError.microsoftNetwork => l10n.importMicrosoftNetworkError,
      AppImportError.microsoftUnavailable => l10n.importMicrosoftUnavailable,
      AppImportError.appleDenied => l10n.importAppleDenied,
      AppImportError.appleUnavailable => l10n.importAppleUnavailable,
      AppImportError.appleListsChanged => l10n.importAppleListsChanged,
    };

String _warningText(ImportWarning w, int n, AppLocalizations l10n) =>
    switch (w) {
      ImportWarning.detailsInNotes => l10n.importWarnDetailsInNotes(n),
      ImportWarning.thingsRecurrence => l10n.importWarnThingsRecurrence,
      ImportWarning.sourceReminders => l10n.importWarnSourceReminders(n),
      ImportWarning.completedSkipped => l10n.importWarnCompleted(n),
      ImportWarning.datedToCalendar => l10n.importWarnCalendar(n),
      ImportWarning.unparsedDate => l10n.importWarnDates(n),
      ImportWarning.repeatInNotes => l10n.importWarnRepeats(n),
      ImportWarning.subtasksFlattened => l10n.importWarnSubtasks(n),
      ImportWarning.sectionsInNotes => l10n.importWarnSections(n),
      ImportWarning.notImported => l10n.importWarnNotImported(n),
      ImportWarning.sourceDetailsNotImported => l10n.importWarnSourceDetails(n),
      ImportWarning.unreadableRows => l10n.importWarnUnreadable(n),
      ImportWarning.sectionFlowSimplified => l10n.importWarnSectionFlow(n),
    };

/// The pinned bottom bar every step of the flow puts its buttons in.
class _ActionBar extends StatelessWidget {
  const _ActionBar({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surface,
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: child,
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner(this.message);
  final String message;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      liveRegion: true,
      child: Card(
        color: scheme.errorContainer,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Icon(Icons.error_outline, color: scheme.onErrorContainer),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: TextStyle(color: scheme.onErrorContainer),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SourceSteps extends ConsumerStatefulWidget {
  const _SourceSteps({required this.source, required this.state});
  final ImportSourceApp source;
  final AppImportState state;

  @override
  ConsumerState<_SourceSteps> createState() => _SourceStepsState();
}

class _SourceStepsState extends ConsumerState<_SourceSteps> {
  // A Mac user most likely exports from Things for Mac.
  ThingsDevice _device =
      isDesktop && defaultTargetPlatform == TargetPlatform.macOS
      ? ThingsDevice.mac
      : ThingsDevice.ios;

  Future<void> _paste() async {
    final text = await showDialog<String>(
      context: context,
      builder: (_) => const _PasteDialog(),
    );
    if (text == null) return;
    await ref
        .read(appImportControllerProvider.notifier)
        .pasteText(widget.source, text);
  }

  Future<void> _openExport(Uri url) async {
    var opened = false;
    try {
      opened = await ref.read(externalLinkLauncherProvider)(url);
    } on PlatformException {
      // Reported below, with the address to open by hand.
    }
    if (opened || !mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).importOpenLinkFailed(url.host),
          ),
        ),
      );
  }

  Future<void> _copyCode() async {
    await Clipboard.setData(const ClipboardData(text: thingsDiagnosticsCode));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).importCodeCopied)),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final source = widget.source;
    final state = widget.state;
    final spec = importSpec(source);
    final controller = ref.read(appImportControllerProvider.notifier);
    final reading = state.step == AppImportStep.reading;
    final isThings = source == ImportSourceApp.things;
    final isMicrosoft = source == ImportSourceApp.microsoftToDo;
    final isApple = source == ImportSourceApp.appleReminders;
    final msAvailable =
        !isMicrosoft || ref.watch(microsoftTodoGatewayProvider).available;
    final steps = spec.resolveSteps(l10n, _device);
    final note = spec.note?.call(l10n);

    final VoidCallback? primary = reading || !msAvailable
        ? null
        : isMicrosoft
        ? controller.connectMicrosoftTodo
        : isApple
        ? controller.loadAppleLists
        : () => controller.chooseFile(source);

    return Column(
      children: [
        if (reading) const LinearProgressIndicator(),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (state.error != null && state.source == source) ...[
                _ErrorBanner(_errorText(state, l10n)),
                const SizedBox(height: 8),
              ],
              if (ref.watch(lastImportProvider(source)).valueOrNull
                  case final receipt?)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.history),
                    title: Text(l10n.importLastImport),
                    subtitle: Text(
                      [
                        MaterialLocalizations.of(
                          context,
                        ).formatMediumDate(receipt.history!.importedAt),
                        l10n.importTotalTasks(receipt.itemIds.length),
                      ].join(' · '),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: reading
                        ? null
                        : () => controller.showLastImport(receipt),
                  ),
                ),
              if (isThings) ...[
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final (device, label) in [
                      (ThingsDevice.ios, l10n.importThingsDeviceIos),
                      (ThingsDevice.mac, l10n.importThingsDeviceMac),
                    ])
                      ChoiceChip(
                        label: Text(label),
                        selected: _device == device,
                        onSelected: (_) => setState(() => _device = device),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
              for (var i = 0; i < steps.length; i++)
                _StepRow(
                  number: i + 1,
                  text: steps[i],
                  trailing: isThings && _device == ThingsDevice.ios && i == 0
                      ? Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: ActionChip(
                            avatar: const Icon(Icons.copy, size: 18),
                            label: Text(
                              thingsDiagnosticsCode,
                              style: theme.textTheme.titleMedium,
                            ),
                            tooltip: l10n.importCopyCode,
                            onPressed: _copyCode,
                          ),
                        )
                      : spec.exportLink != null && spec.exportLink!.step == i
                      ? Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: ActionChip(
                            avatar: const Icon(Icons.open_in_new, size: 18),
                            label: Text(spec.exportLink!.label(l10n)),
                            onPressed: () => _openExport(spec.exportLink!.url),
                          ),
                        )
                      : null,
                ),
              if (note != null) ...[
                const SizedBox(height: 8),
                _InfoCard(title: l10n.importGoodToKnow, text: note),
              ],
            ],
          ),
        ),
        _ActionBar(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!msAvailable) ...[
                Text(
                  l10n.importMicrosoftUnavailable,
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 8),
              ],
              FilledButton.icon(
                style: _tallButton,
                onPressed: primary,
                icon: Icon(
                  isMicrosoft
                      ? Icons.login
                      : isApple
                      ? Icons.checklist
                      : Icons.folder_open_outlined,
                ),
                label: Text(
                  isMicrosoft
                      ? l10n.importConnect
                      : isApple
                      ? l10n.importAppleChooseLists
                      : l10n.importChooseFile,
                ),
              ),
              if (spec.acceptsPaste) ...[
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  style: _tallButton,
                  onPressed: reading ? null : _paste,
                  icon: const Icon(Icons.content_paste),
                  label: Text(l10n.importPasteText),
                ),
              ],
              if (isMicrosoft && reading && state.source == source) ...[
                const SizedBox(height: 8),
                TextButton(
                  style: _tallButton,
                  onPressed: controller.cancelMicrosoftRead,
                  child: Text(l10n.cancel),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// A numbered instruction: a circular badge and wrapping text.
class _StepRow extends StatelessWidget {
  const _StepRow({required this.number, required this.text, this.trailing});
  final int number;
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: MergeSemantics(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ExcludeSemantics(
              child: Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: theme.colorScheme.primaryContainer,
                ),
                child: Text(
                  '$number',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Text(text, style: theme.textTheme.bodyLarge),
                  ),
                  ?trailing,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({this.title, required this.text});
  final String? title;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ExcludeSemantics(
              child: Icon(
                Icons.info_outline,
                size: 20,
                color: scheme.onSecondaryContainer,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (title != null) ...[
                    Text(
                      title!,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: scheme.onSecondaryContainer,
                      ),
                    ),
                    const SizedBox(height: 4),
                  ],
                  Text(
                    text,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSecondaryContainer,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AppleLists extends ConsumerWidget {
  const _AppleLists({required this.state});
  final AppImportState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(appImportControllerProvider.notifier);
    return Column(
      children: [
        if (state.busy) const LinearProgressIndicator(),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                l10n.importAppleChooseLists,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(l10n.importAppleLimits),
              if (state.error != null) _ErrorBanner(_errorText(state, l10n)),
              if (state.appleLists.isEmpty) Text(l10n.importAppleNoLists),
              for (final list in state.appleLists)
                CheckboxListTile(
                  key: ValueKey('apple-list-${list.id}'),
                  title: Text(list.title),
                  subtitle: list.account.isEmpty ? null : Text(list.account),
                  value: state.selectedAppleListIds.contains(list.id),
                  onChanged: state.busy
                      ? null
                      : (_) => controller.toggleAppleList(list.id),
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                ),
              TextButton(
                onPressed: state.busy ? null : controller.loadAppleLists,
                style: _tallButton,
                child: Text(l10n.importAppleReloadLists),
              ),
            ],
          ),
        ),
        _ActionBar(
          child: Row(
            children: [
              TextButton(
                onPressed: state.busy ? null : controller.reset,
                style: _tallButton,
                child: Text(l10n.cancel),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton(
                  onPressed: state.busy || state.selectedAppleListIds.isEmpty
                      ? null
                      : controller.previewAppleReminders,
                  style: _tallButton,
                  child: Text(l10n.importPasteContinue),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PasteDialog extends StatefulWidget {
  const _PasteDialog();

  @override
  State<_PasteDialog> createState() => _PasteDialogState();
}

class _PasteDialogState extends State<_PasteDialog> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.importPasteTitle),
      content: TextField(
        controller: _text,
        autofocus: true,
        minLines: 6,
        maxLines: 12,
        keyboardType: TextInputType.multiline,
        decoration: InputDecoration(
          hintText: l10n.importPasteHint,
          hintMaxLines: 4,
          border: const OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          style: _tallButton,
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        ListenableBuilder(
          listenable: _text,
          builder: (context, _) => FilledButton(
            style: _tallButton,
            onPressed: _text.text.trim().isEmpty
                ? null
                : () => Navigator.of(context).pop(_text.text),
            child: Text(l10n.importPasteContinue),
          ),
        ),
      ],
    );
  }
}

/// A label and its value, wrapping instead of truncating at large text.
class _Preview extends ConsumerWidget {
  const _Preview({required this.state, this.shared});
  final AppImportState state;
  final _SharedActions? shared;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final ImportPreview p = state.preview!;
    final details = p.mindwtrDetails;
    final notes = p.warnings.entries
        .where(
          (entry) =>
              details == null ||
              !const {
                ImportWarning.completedSkipped,
                ImportWarning.repeatInNotes,
                ImportWarning.unreadableRows,
              }.contains(entry.key),
        )
        .toList();
    final importing = state.step == AppImportStep.importing;
    final controller = ref.read(appImportControllerProvider.notifier);
    final statusTiles = [
      for (final status in ItemStatus.values)
        if (p.byStatus[status] case final n? when n > 0)
          (status.localizedLabel(l10n), n),
      if (p.projects.isNotEmpty)
        (l10n.importPreviewProjects, p.projects.length),
    ];
    final hasAreas = p.newAreas.isNotEmpty || p.existingAreas.isNotEmpty;
    final hasLabels =
        p.newContexts.isNotEmpty ||
        p.existingContexts.isNotEmpty ||
        p.newTags.isNotEmpty ||
        p.existingTags.isNotEmpty;
    // At very large text a pinned bar would leave no room for the list.
    final inlineActions = MediaQuery.textScalerOf(context).scale(16) >= 40;
    final cancel = TextButton(
      style: _tallButton,
      onPressed: importing ? null : shared?.cancel ?? controller.reset,
      child: Text(l10n.cancel),
    );
    final choice = state.choice;
    final skipsAny = choice?.skipsAny ?? false;
    final nothingChosen =
        !(choice?.chosenPlan ?? state.plan!).hasImportableData;
    // Only a file with nothing left to add offers another file; the counts
    // can lag a tap behind, so this never rests on the preview alone.
    final primary =
        details != null &&
            p.writesNothing &&
            !skipsAny &&
            (choice?.plan.items.isEmpty ?? true)
        ? FilledButton.icon(
            style: _tallButton,
            onPressed: () => controller.chooseFile(ImportSourceApp.mindwtr),
            icon: const Icon(Icons.folder_open),
            label: Text(l10n.importChooseFile),
          )
        : FilledButton.icon(
            style: _tallButton,
            onPressed: importing || nothingChosen ? null : controller.confirm,
            icon: const Icon(Icons.download_done),
            label: Text(
              nothingChosen
                  ? l10n.importNothingChosen
                  : skipsAny
                  ? l10n.importActionCountOf(
                      choice!.chosenTasks,
                      choice.totalTasks,
                    )
                  : l10n.importActionCount(p.total),
              textAlign: TextAlign.center,
            ),
          );
    final actionBar = _ActionBar(
      child: inlineActions
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [primary, const SizedBox(height: 8), cancel],
            )
          : Row(
              children: [
                cancel,
                const SizedBox(width: 8),
                Expanded(child: primary),
              ],
            ),
    );
    return Column(
      children: [
        if (importing) const LinearProgressIndicator(),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                l10n.importFromSource(importSpec(state.source!).name(l10n)),
                style: theme.textTheme.labelLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              Semantics(
                header: true,
                child: Text(
                  details == null
                      ? l10n.importTotalTasks(p.total)
                      : l10n.importMindwtrTotal(p.total, details.sourceRows),
                  style: theme.textTheme.headlineMedium,
                ),
              ),
              Text(l10n.importPreviewNothingYet),
              if (shared case final actions?) ...[
                const SizedBox(height: 12),
                _InfoCard(text: l10n.importSharedProjectNotice),
                const SizedBox(height: 8),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: OutlinedButton.icon(
                    key: const Key('shared-import-inbox'),
                    style: _tallButton,
                    onPressed: importing ? null : actions.addToInbox,
                    icon: const Icon(Icons.inbox_outlined),
                    label: Text(
                      l10n.importSharedAddToInbox,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
              if (state.previouslyImported &&
                  ((details?.alreadyImported ?? 0) == 0 ||
                      state.plan!.items.any(
                        (item) => item.stableId == null,
                      ))) ...[
                const SizedBox(height: 12),
                _InfoCard(text: l10n.importDuplicateWarning),
              ],
              if (state.error != null) ...[
                const SizedBox(height: 12),
                _ErrorBanner(_errorText(state, l10n)),
              ],
              if (state.source == ImportSourceApp.appleReminders) ...[
                const SizedBox(height: 12),
                _InfoCard(text: l10n.importAppleLimits),
              ],
              if (details != null) ...[
                if (details.repeatedRows > 0) ...[
                  const SizedBox(height: 8),
                  _InfoCard(
                    text: l10n.importMindwtrRepeatedRows(details.repeatedRows),
                  ),
                ],
                if (details.alreadyImported > 0) ...[
                  const SizedBox(height: 8),
                  _InfoCard(
                    text: l10n.importMindwtrAlreadyImported(
                      details.alreadyImported,
                    ),
                  ),
                ],
                for (final group in [
                  (
                    titles: details.archived,
                    single: l10n.importArchivedTask,
                    many: l10n.importArchivedTasks,
                  ),
                  (
                    titles: details.cancelled,
                    single: l10n.importCancelledTask,
                    many: l10n.importCancelledTasks,
                  ),
                  (
                    titles: details.oneTime,
                    single: l10n.importOneTimeTask,
                    many: l10n.importOneTimeTasks,
                  ),
                ])
                  if (group.titles.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    _AffectedTasks(
                      titles: group.titles,
                      message: group.titles.length == 1
                          ? group.single(group.titles.single)
                          : group.many(group.titles.length),
                    ),
                  ],
                if (p.warnings[ImportWarning.unreadableRows]
                    case final count?) ...[
                  const SizedBox(height: 8),
                  _InfoCard(text: l10n.importWarnUnreadable(count)),
                ],
              ],
              if (statusTiles.isNotEmpty) ...[
                const SizedBox(height: 16),
                _StatusGrid(tiles: statusTiles),
              ],
              if (choice != null && choice.groups.isNotEmpty) ...[
                const SizedBox(height: 16),
                _ChoiceCard(
                  // Keyed so Show all survives rows above it coming and
                  // going (the status tiles vanish when nothing is ticked).
                  key: const ValueKey('import-choice'),
                  choice: choice,
                  preview: p,
                  showAreas: details != null,
                  enabled: !importing,
                ),
              ],
              if (hasAreas) ...[
                const SizedBox(height: 12),
                _PreviewCard(
                  title: l10n.areasTitle,
                  summary: l10n.importNewExistingSummary(
                    p.newAreas.length,
                    p.existingAreas.length,
                  ),
                  child: _NamesBlock(
                    newNames: p.newAreas,
                    existingNames: p.existingAreas,
                  ),
                ),
              ],
              if (hasLabels) ...[
                const SizedBox(height: 12),
                _PreviewCard(
                  title: l10n.importContextsAndTags,
                  summary: l10n.importNewExistingSummary(
                    p.newContexts.length + p.newTags.length,
                    p.existingContexts.length + p.existingTags.length,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (p.newContexts.isNotEmpty ||
                          p.existingContexts.isNotEmpty)
                        _NamesBlock(
                          heading: l10n.contextsTitle,
                          newNames: p.newContexts,
                          existingNames: p.existingContexts,
                        ),
                      if (p.newTags.isNotEmpty || p.existingTags.isNotEmpty)
                        _NamesBlock(
                          heading: l10n.tagsSection,
                          newNames: p.newTags,
                          existingNames: p.existingTags,
                        ),
                    ],
                  ),
                ),
              ],
              if (notes.isNotEmpty) ...[
                const SizedBox(height: 12),
                _PreviewCard(
                  title: l10n.importGoodToKnow,
                  summary: l10n.importNotesCount(notes.length),
                  child: Column(
                    children: [
                      for (final MapEntry(key: w, value: n) in notes)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const ExcludeSemantics(
                                child: Icon(Icons.info_outline, size: 20),
                              ),
                              const SizedBox(width: 8),
                              Expanded(child: Text(_warningText(w, n, l10n))),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
              if (inlineActions) ...[const SizedBox(height: 16), actionBar],
            ],
          ),
        ),
        if (!inlineActions) actionBar,
      ],
    );
  }
}

/// A single consequence is readable immediately. For a batch, keep the
/// preview compact and build the affected titles on demand as the user scrolls.
class _AffectedTasks extends StatelessWidget {
  const _AffectedTasks({required this.titles, required this.message});

  final List<String> titles;
  final String message;

  @override
  Widget build(BuildContext context) {
    if (titles.length == 1) return _InfoCard(text: message);
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.secondaryContainer,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        textColor: scheme.onSecondaryContainer,
        iconColor: scheme.onSecondaryContainer,
        leading: const Icon(Icons.info_outline, size: 20),
        title: Text(message),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => _showTaskTitles(context, message, titles),
      ),
    );
  }
}

void _showTaskTitles(
  BuildContext context,
  String message,
  List<String> titles,
) {
  showAdaptiveSheet<void>(
    context: context,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) => SafeArea(
      top: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Semantics(
              header: true,
              child: Text(
                message,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              itemCount: titles.length,
              itemBuilder: (context, index) =>
                  ListTile(title: Text(titles[index])),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Big-number tiles, three per row (two at large text), wrapping freely.
class _StatusGrid extends StatelessWidget {
  const _StatusGrid({required this.tiles});
  final List<(String, int)> tiles;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    const gap = 8.0;
    final columns = MediaQuery.textScalerOf(context).scale(16) > 22 ? 2 : 3;
    return LayoutBuilder(
      builder: (context, c) {
        final width = (c.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final (label, n) in tiles)
              SizedBox(
                width: width,
                child: MergeSemantics(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('$n', style: theme.textTheme.titleLarge),
                          Text(
                            label,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// A rounded, divider-free collapsible card with a one-line summary.
class _PreviewCard extends StatelessWidget {
  const _PreviewCard({
    required this.title,
    required this.summary,
    required this.child,
  });
  final String title;
  final String summary;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: scheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        shape: const Border(),
        collapsedShape: const Border(),
        title: Semantics(
          header: true,
          child: Text(title, style: theme.textTheme.titleMedium),
        ),
        subtitle: Text(
          summary,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        children: [child],
      ),
    );
  }
}

/// The checklist of what to import (issue #10): each Project, then the
/// loose tasks by status. The first three Projects show until Show all.
/// A group's row opens a sheet for ticking single tasks.
class _ChoiceCard extends ConsumerStatefulWidget {
  const _ChoiceCard({
    super.key,
    required this.choice,
    required this.preview,
    required this.showAreas,
    required this.enabled,
  });
  final ImportChoice choice;
  final ImportPreview preview;
  final bool showAreas;
  final bool enabled;

  @override
  ConsumerState<_ChoiceCard> createState() => _ChoiceCardState();
}

class _ChoiceCardState extends ConsumerState<_ChoiceCard> {
  static const _collapsedCount = 3;
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final choice = widget.choice;
    final controller = ref.read(appImportControllerProvider.notifier);
    final projects = choice.groups.where((g) => g.project != null).toList();
    final loose = choice.groups.where((g) => g.project == null);
    final shown = [
      ...(_all ? projects : projects.take(_collapsedCount)),
      ...loose,
    ];
    final left = choice.totalTasks - choice.chosenTasks;
    final scoped = choice.plan.source == ImportSourceApp.mindwtr;
    (String, String) key(String title, String? area) =>
        (normalizeName(title), scoped ? normalizeName(area ?? '') : '');
    final isNew = {
      for (final p in widget.preview.projects) key(p.title, p.area): p.isNew,
    };
    final everything = !choice.skipsAny;
    return Material(
      color: scheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 8, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 12),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          l10n.importChooseTitle,
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      Text(
                        everything
                            ? l10n.importChooseAllTicked(choice.totalTasks)
                            : l10n.importChooseLeftOut(left),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  TextButton(
                    style: _tallButton,
                    onPressed: widget.enabled
                        ? () => controller.chooseAll(!everything)
                        : null,
                    child: Text(
                      everything ? l10n.importClearAll : l10n.importSelectAll,
                    ),
                  ),
                ],
              ),
            ),
            for (final group in shown)
              _ChoiceRow(
                choice: choice,
                group: group,
                label: _groupLabel(choice, group, l10n, widget.showAreas),
                badge: switch (group.project) {
                  final index? => switch (isNew[key(
                    choice.plan.projects[index].title,
                    choice.plan.projects[index].area,
                  )]) {
                    true => l10n.importProjectNew,
                    false => l10n.importProjectExisting,
                    null => null,
                  },
                  null => null,
                },
                enabled: widget.enabled,
              ),
            if (!_all && projects.length > _collapsedCount)
              TextButton(
                style: _tallButton,
                onPressed: () => setState(() => _all = true),
                child: Text(l10n.importShowAll(projects.length)),
              ),
          ],
        ),
      ),
    );
  }
}

String _groupLabel(
  ImportChoice choice,
  ImportChoiceGroup group,
  AppLocalizations l10n,
  bool showAreas,
) {
  final index = group.project;
  if (index == null) return group.status!.localizedLabel(l10n);
  final project = choice.plan.projects[index];
  return showAreas
      ? '${project.area ?? l10n.filterNoArea} › ${project.title}'
      : project.title;
}

bool? _tick(ImportChoiceState state) => switch (state) {
  ImportChoiceState.all => true,
  ImportChoiceState.some => null,
  ImportChoiceState.none => false,
};

class _ChoiceRow extends ConsumerWidget {
  const _ChoiceRow({
    required this.choice,
    required this.group,
    required this.label,
    required this.badge,
    required this.enabled,
  });
  final ImportChoice choice;
  final ImportChoiceGroup group;
  final String label;
  final String? badge;
  final bool enabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final controller = ref.read(appImportControllerProvider.notifier);
    final count = group.items.isEmpty
        ? l10n.importProjectActions(0)
        : l10n.importGroupCount(choice.chosenIn(group), group.items.length);
    return Row(
      children: [
        Checkbox(
          tristate: true,
          value: _tick(choice.stateOf(group)),
          semanticLabel: label,
          onChanged: enabled ? (_) => controller.toggleGroup(group) : null,
        ),
        Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: group.items.isEmpty
                ? null
                : () => _showGroupTasks(context, group, label),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsetsDirectional.only(start: 4, end: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(label, style: theme.textTheme.bodyLarge),
                            Text(
                              badge == null ? count : '$count · $badge',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (group.items.isNotEmpty)
                      const ExcludeSemantics(child: Icon(Icons.chevron_right)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Every task of one group, each with its own tick; built lazily so a
/// large Inbox stays quick.
void _showGroupTasks(
  BuildContext context,
  ImportChoiceGroup group,
  String label,
) {
  showAdaptiveSheet<void>(
    context: context,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) => SafeArea(
      top: false,
      child: Consumer(
        builder: (context, ref, _) {
          final state = ref.watch(appImportControllerProvider);
          final choice = state.choice;
          if (choice == null || !choice.groups.contains(group)) {
            return const SizedBox.shrink();
          }
          final enabled = state.step == AppImportStep.preview;
          final controller = ref.read(appImportControllerProvider.notifier);
          final items = choice.plan.items;
          return Column(
            children: [
              CheckboxListTile(
                tristate: true,
                controlAffinity: ListTileControlAffinity.leading,
                value: _tick(choice.stateOf(group)),
                onChanged: enabled
                    ? (_) => controller.toggleGroup(group)
                    : null,
                title: Semantics(
                  header: true,
                  child: Text(
                    label,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                subtitle: Text(
                  AppLocalizations.of(context).importGroupCount(
                    choice.chosenIn(group),
                    group.items.length,
                  ),
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView.builder(
                  itemCount: group.items.length,
                  itemBuilder: (context, index) {
                    final item = group.items[index];
                    return CheckboxListTile(
                      controlAffinity: ListTileControlAffinity.leading,
                      value: choice.isItemChosen(item),
                      onChanged: enabled
                          ? (_) => controller.toggleItem(item)
                          : null,
                      title: Text(items[item].title),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    ),
  );
}

/// "New: …" and "Already yours: …" lines, optionally under a small heading.
class _NamesBlock extends StatelessWidget {
  const _NamesBlock({
    this.heading,
    required this.newNames,
    required this.existingNames,
  });
  final String? heading;
  final List<String> newNames;
  final List<String> existingNames;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (heading != null)
            Text(
              heading!,
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          if (newNames.isNotEmpty)
            Text(l10n.importContextsNew(newNames.join(', '))),
          if (existingNames.isNotEmpty)
            Text(l10n.importContextsExisting(existingNames.join(', '))),
        ],
      ),
    );
  }
}

class _Result extends ConsumerWidget {
  const _Result({required this.state, required this.onFinish});
  final VoidCallback onFinish;
  final AppImportState state;

  Future<void> _undo(BuildContext context, WidgetRef ref) async {
    if (state.viewingHistory) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
          final l10n = AppLocalizations.of(dialogContext);
          final colors = Theme.of(dialogContext).colorScheme;
          return AlertDialog(
            scrollable: true,
            title: Text(l10n.importUndoConfirmTitle),
            content: Text(l10n.importUndoHint),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: Text(l10n.cancel),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: colors.error,
                  foregroundColor: colors.onError,
                ),
                onPressed: () => Navigator.pop(dialogContext, true),
                child: Text(l10n.importUndo),
              ),
            ],
          );
        },
      );
      if (confirmed != true || !context.mounted) return;
    }
    await ref.read(appImportControllerProvider.notifier).undo();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final working = state.step == AppImportStep.undoing;
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        if (working) const LinearProgressIndicator(),
        const SizedBox(height: 16),
        Icon(
          Icons.check_circle_outline,
          size: 48,
          color: theme.colorScheme.primary,
        ),
        const SizedBox(height: 16),
        Semantics(
          header: true,
          liveRegion: true,
          child: Text(
            l10n.importDoneTitle(state.receipt!.itemIds.length),
            style: theme.textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 8),
        if (state.receipt!.lastReminderAt case final at? when !working)
          ImportReminderWarning(lastReminderAt: at),
        if (state.receipt!.titlesByStatus.isNotEmpty) ...[
          for (final status in ItemStatus.values)
            if (state.receipt!.titlesByStatus[status] case final titles?)
              ListTile(
                title: Text(
                  '${status.localizedLabel(l10n)} (${titles.length})',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: working
                    ? null
                    : () => _showTaskTitles(
                        context,
                        status.localizedLabel(l10n),
                        titles,
                      ),
              ),
          const SizedBox(height: 12),
        ],
        Text(
          // Right after importing nothing has changed yet, so Undo removes
          // exactly what was added. Later, edited tasks are kept.
          state.viewingHistory || state.source == ImportSourceApp.mindwtr
              ? l10n.importUndoHint
              : l10n.importDoneBody,
          textAlign: TextAlign.center,
        ),
        if (state.prioritiesTurnedOn) ...[
          const SizedBox(height: 8),
          Text(l10n.importPrioritiesTurnedOn, textAlign: TextAlign.center),
        ],
        if (state.receipt!.remindersFailed) ...[
          const SizedBox(height: 8),
          Text(l10n.importRemindersFailed, textAlign: TextAlign.center),
        ],
        if (state.error != null) ...[
          const SizedBox(height: 8),
          _ErrorBanner(_errorText(state, l10n)),
        ],
        const SizedBox(height: 24),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              style: _tallButton,
              onPressed: working ? null : () => _undo(context, ref),
              icon: const Icon(Icons.undo),
              label: Text(l10n.importUndo),
            ),
            FilledButton(
              style: _tallButton,
              onPressed: working ? null : onFinish,
              child: Text(l10n.importFinish),
            ),
          ],
        ),
      ],
    );
  }
}

class _Undone extends StatelessWidget {
  const _Undone({required this.state, required this.onFinish});
  final AppImportState state;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 16),
        Icon(Icons.undo, size: 48, color: theme.colorScheme.primary),
        const SizedBox(height: 16),
        Semantics(
          header: true,
          liveRegion: true,
          child: Text(
            l10n.importUndoneTitle,
            style: theme.textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 8),
        if (state.keptTasks > 0)
          Text(
            l10n.importUndoKept(state.keptTasks),
            textAlign: TextAlign.center,
          )
        else if (state.source != ImportSourceApp.mindwtr)
          Text(l10n.importUndoneBody, textAlign: TextAlign.center),
        const SizedBox(height: 24),
        Center(
          child: FilledButton(
            style: _tallButton,
            onPressed: onFinish,
            child: Text(l10n.importFinish),
          ),
        ),
      ],
    );
  }
}
