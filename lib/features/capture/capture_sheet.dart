import 'dart:async';
import 'dart:ui' show AppExitResponse;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/current_time.dart';
import '../../application/providers.dart';
import '../../core/dictation.dart';
import '../../core/desktop_window.dart';
import '../../core/platform_capabilities.dart';
import '../../domain/capture_lines.dart';
import '../../domain/entities/entities.dart';
import '../../domain/quick_capture_parser.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/keyboard_shortcut_actions.dart';
import '../common/localized_dates.dart';
import '../common/localized_entity_labels.dart';
import '../common/undo_snack_bar.dart';
import '../settings/settings_controller.dart';

/// Returns the last saved Item, including when continued capture is dismissed.
Future<Item?> showCaptureSheet(
  BuildContext context, {
  String? initialText,
}) async {
  Item? lastCaptured;
  final navigator = Navigator.of(context, rootNavigator: true);
  final result = await navigator.push(
    _captureRoute(
      context,
      initialText: initialText,
      capturedThemes: InheritedTheme.capture(
        from: context,
        to: navigator.context,
      ),
      onCaptured: (items) => lastCaptured = items.lastOrNull,
    ),
  );
  return result ?? lastCaptured;
}

Route<Item> _captureRoute(
  BuildContext context, {
  String? initialText,
  Page<Item>? page,
  CapturedThemes? capturedThemes,
  required ValueChanged<List<Item>> onCaptured,
  VoidCallback? onUndoOffered,
}) {
  final localizations = MaterialLocalizations.of(context);
  CaptureSheet sheet() => CaptureSheet(
    initialText: initialText,
    onCaptured: onCaptured,
    onUndoOffered: onUndoOffered,
  );
  if (isDesktop) {
    return DialogRoute<Item>(
      context: context,
      settings: page,
      themes: capturedThemes,
      barrierColor: DialogTheme.of(context).barrierColor ?? Colors.black54,
      builder: (_) => Dialog(
        constraints: const BoxConstraints(maxWidth: 540),
        insetPadding: const EdgeInsets.all(24),
        child: sheet(),
      ),
    );
  }
  return ModalBottomSheetRoute<Item>(
    settings: page,
    capturedThemes: capturedThemes,
    isScrollControlled: true,
    // PopScope would stop a drag too, to protect a draft or a pending save,
    // but the sheet scrolls and has no handle to drag it by.
    enableDrag: false,
    showDragHandle: false,
    barrierLabel: localizations.scrimLabel,
    barrierOnTapHint: localizations.scrimOnTapHint(
      localizations.bottomSheetLabel,
    ),
    modalBarrierColor: Theme.of(context).bottomSheetTheme.modalBarrierColor,
    builder: (_) => sheet(),
  );
}

/// External capture is a modal page over the Inbox, including on cold launch.
class CapturePage extends Page<Item> {
  const CapturePage({super.key, this.initialText});

  final String? initialText;

  @override
  Route<Item> createRoute(BuildContext context) {
    var capturedCount = 0;
    var undoOffered = false;
    final route = _captureRoute(
      context,
      page: this,
      initialText: initialText,
      onCaptured: (items) => capturedCount = items.length,
      onUndoOffered: () => undoOffered = true,
    );
    unawaited(
      route.popped.then((_) {
        // The sheet's own Undo snackbar already reports its last brain dump.
        if (!context.mounted || capturedCount == 0 || undoOffered) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context).captureAddedCount(capturedCount),
            ),
          ),
        );
      }),
    );
    return route;
  }
}

/// Appends a dictation [transcript] to the [prefix] typed before dictation
/// started, adding a space unless the prefix is empty or already ends in
/// whitespace.
@visibleForTesting
String appendDictation(String prefix, String transcript) {
  if (prefix.isEmpty || RegExp(r'\s$').hasMatch(prefix)) {
    return prefix + transcript;
  }
  return '$prefix $transcript';
}

class CaptureSheet extends ConsumerStatefulWidget {
  const CaptureSheet({
    super.key,
    this.initialText,
    this.onCaptured,
    this.onUndoOffered,
  });
  final String? initialText;

  /// Every Item this sheet session saved and has not undone, oldest first.
  /// Called after each save and each Undo.
  final ValueChanged<List<Item>>? onCaptured;

  /// Called when closing after a multi-item save shows an Undo snackbar.
  final VoidCallback? onUndoOffered;

  @override
  ConsumerState<CaptureSheet> createState() => _CaptureSheetState();
}

class _CaptureSheetState extends ConsumerState<CaptureSheet> {
  late final CaptureTextController _title;

  /// Recognitions the user turned back into text ("Keep as text"), by
  /// [CaptureToken.key], so they stay unrecognized while typing continues.
  final Set<String> _ignored = {};

  /// Chosen projects for ambiguous `#` mentions: mention source → project id.
  /// A choice applies to every line that mentions the same words.
  final Map<String, String> _selectedProjects = {};
  late final TextEditingController _notes;
  final _titleFocus = FocusNode();
  Dictation? _dictation;
  Future<void> _dictationCleanup = Future<void>.value();
  int _dictationGeneration = 0;
  bool _listening = false;
  bool _speechBusy = false;
  bool _dictationFailed = false;
  bool _saving = false;
  bool _savingAndContinuing = false;
  bool _saved = false;
  bool _saveFailed = false;
  bool _confirmingDiscard = false;

  /// Quitting the desktop app would otherwise drop the draft silently.
  AppLifecycleListener? _exitGuard;

  /// The keyboard's Done was pressed with an empty title. Shown inline: a
  /// snackbar would sit under this modal sheet, out of sight.
  bool _emptySubmitted = false;

  /// Items saved in this sheet session and not undone, oldest first.
  final List<Item> _captured = [];

  /// The last save while continuing, when it made several Items: the sheet
  /// covers snackbars, so their Undo is offered inline.
  List<Item> _lastBatch = const [];

  /// "Keep as one" was chosen: stop suggesting a comma split for this draft.
  bool _keptAsOne = false;

  @override
  void initState() {
    super.initState();
    _title = CaptureTextController(text: widget.initialText ?? '');
    // Rebuild on every edit so the parse, highlights, and chips stay live.
    _title.addListener(_onTitleChanged);
    _notes = TextEditingController()..addListener(_onTitleChanged);
    if (isDesktop) {
      _exitGuard = AppLifecycleListener(onExitRequested: _onExitRequested);
    }
    // On cold launch the new Inbox navigator also requests focus while it
    // mounts. Focus the composer after those first-frame requests run.
    unawaited(
      WidgetsBinding.instance.endOfFrame.then((_) {
        if (mounted && ModalRoute.of(context)?.isCurrent == true) {
          _titleFocus.requestFocus();
        }
      }),
    );
  }

  void _selectProject(String source, String id) {
    setState(() => _selectedProjects[source] = id);
  }

  Future<void> _showProjectMatches(
    String source,
    List<Project> choices,
    Map<String, String> labels,
  ) async {
    final id = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: choices.length,
          itemBuilder: (context, index) {
            final project = choices[index];
            return ListTile(
              leading: const Icon(Icons.folder_outlined),
              title: Text(labels[project.id]!),
              onTap: () => Navigator.pop(context, project.id),
            );
          },
        ),
      ),
    );
    if (mounted && id != null) _selectProject(source, id);
  }

  void _onTitleChanged() {
    if (!mounted) return;
    if (_selectedProjects.isNotEmpty) {
      // A choice lapses once its mention is edited away.
      final resolved = {
        for (final t in _parse().tokens)
          if (t.kind == CaptureTokenKind.project) t.source: t.projectId,
      };
      _selectedProjects.removeWhere((source, id) => resolved[source] != id);
    }
    if (_hasTitle) _emptySubmitted = false;
    if (_title.text.isEmpty) _keptAsOne = false;
    setState(() {});
  }

  /// Saving needs a title; notes alone are not a capture.
  bool get _hasTitle => _title.text.trim().isNotEmpty;

  /// Enter on a blank title explains why nothing can be added, instead of
  /// stacking empty lines.
  void _onBlankLineBreak() {
    if (mounted) setState(() => _emptySubmitted = true);
  }

  /// Quick-capture parse of each line of the title (ADR 0007): every
  /// non-blank line becomes one Item. Dates are read in the
  /// app language, where it has date phrases ([CaptureDateLanguage]); `@context`,
  /// `#project`, and `+tag` work in every language.
  CaptureDraftParse _parse() => parseCaptureDraft(
    _title.text,
    now: ref.read(currentTimeProvider),
    contexts: ref.read(contextsProvider).valueOrNull ?? const [],
    projects: ref.read(activeProjectsProvider).valueOrNull ?? const [],
    tags: ref.read(tagsProvider).valueOrNull ?? const [],
    dateLanguage: CaptureDateLanguage.ofLocale(
      AppLocalizations.of(context).localeName,
    ),
    ignored: _ignored,
    selectedProjects: _selectedProjects,
  );

  void _replaceTitle(String text) {
    _title.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    _titleFocus.requestFocus();
  }

  /// Joins a multi-line draft back into one Item.
  void _keepAsOne() {
    _keptAsOne = true;
    _replaceTitle(joinCaptureLines(_title.text));
  }

  /// Puts each comma-separated part on its own line; the user can still edit
  /// them before adding.
  void _splitAtCommas() => _replaceTitle(splitAtCommas(_title.text));

  void _reportCaptured() =>
      widget.onCaptured?.call(List.unmodifiable(_captured));

  /// Undo for the last multi-item save while continuing.
  Future<void> _undoLastBatch() async {
    final batch = _lastBatch;
    if (batch.isEmpty || _saving) return;
    final ids = {for (final i in batch) i.id};
    setState(() => _lastBatch = const []);
    try {
      await ref.read(batchDeleteItemsProvider)(ids.toList());
    } catch (_) {
      if (mounted) setState(() => _saveFailed = true);
      return;
    }
    if (!mounted) return;
    setState(() => _captured.removeWhere((i) => ids.contains(i.id)));
    _reportCaptured();
  }

  /// The sheet hides snackbars beneath it, so a closing multi-item save
  /// shows its Undo snackbar on the screen below.
  void _offerUndo(List<Item> batch) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    // Resolved now: the snackbar outlives this sheet and its ref.
    final delete = ref.read(batchDeleteItemsProvider);
    final ids = [for (final i in batch) i.id];
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      undoSnackBar(
        context,
        message: AppLocalizations.of(context).captureAddedCount(batch.length),
        onUndo: () => unawaited(
          delete(ids).catchError((Object _) {
            // Best effort: the Items stay in the Inbox to delete by hand.
          }),
        ),
      ),
    );
    widget.onUndoOffered?.call();
  }

  @override
  void dispose() {
    _exitGuard?.dispose();
    _title.removeListener(_onTitleChanged);
    _title.dispose();
    _notes.removeListener(_onTitleChanged);
    _notes.dispose();
    _titleFocus.dispose();
    unawaited(_cancelDictation());
    super.dispose();
  }

  Future<void> _cancelDictation() {
    // Results from the saved draft must not overwrite the next blank draft.
    _dictationGeneration++;
    final dictation = _dictation;
    _dictation = null;
    if (dictation == null) return _dictationCleanup;
    return _dictationCleanup = _finishDictationCleanup(dictation);
  }

  Future<void> _finishDictationCleanup(Dictation dictation) async {
    try {
      await dictation.cancel();
    } catch (_) {
      // Device speech cleanup must not prevent saving or dismissing a capture.
    }
  }

  void _dictationError() {
    if (!mounted || _saving) return;
    setState(() {
      _listening = false;
      _dictationFailed = true;
    });
    unawaited(_cancelDictation());
  }

  Future<void> _toggleListen() async {
    if (_saving || _speechBusy) return;
    final haptics = ref.read(hapticsEnabledProvider);
    if (haptics) unawaited(HapticFeedback.selectionClick());
    setState(() {
      _speechBusy = true;
      _dictationFailed = false;
    });
    var generation = _dictationGeneration;
    try {
      // A delayed native cancel must finish before a new session can start.
      await _dictationCleanup;
      if (!mounted) return;
      final dictation = _dictation ??= ref.read(dictationFactoryProvider)();
      if (_listening) {
        await dictation.stop();
        if (mounted) setState(() => _listening = false);
      } else {
        generation = ++_dictationGeneration;
        // Transcripts are cumulative per session, so keep what was already
        // typed and append to it instead of replacing the whole title.
        final prefix = _title.text;
        setState(() => _listening = true);
        final started = await dictation.start(
          languageCode: Localizations.localeOf(context).languageCode,
          onText: (text) {
            if (!mounted ||
                _saving ||
                generation != _dictationGeneration ||
                text.isEmpty) {
              return;
            }
            final joined = appendDictation(prefix, text);
            _title.value = TextEditingValue(
              text: joined,
              selection: TextSelection.collapsed(offset: joined.length),
            );
          },
          onStopped: () {
            if (mounted && generation == _dictationGeneration) {
              setState(() => _listening = false);
            }
          },
          onError: () {
            if (generation == _dictationGeneration) _dictationError();
          },
        );
        if (!started && generation == _dictationGeneration) _dictationError();
      }
    } catch (_) {
      if (generation == _dictationGeneration) _dictationError();
    } finally {
      if (mounted) setState(() => _speechBusy = false);
    }
  }

  Future<void> _save({bool continueCapture = false}) async {
    if (_saving || _saved || _speechBusy) return;
    final lines = captureLines(_title.text);
    final parsed = _parse().lines;
    if (parsed.isEmpty) {
      setState(() => _emptySubmitted = true);
      _titleFocus.requestFocus();
      return;
    }
    final notes = _notes.text.trim();
    final capture = ref.read(captureItemProvider);
    setState(() {
      _saving = true;
      _savingAndContinuing = continueCapture;
      _saveFailed = false;
      _listening = false;
    });
    unawaited(_cancelDictation());
    final batch = <Item>[];
    try {
      // One Item per line, each with its own recognized details.
      for (final line in parsed) {
        batch.add(
          await capture(
            title: line.title.trim(),
            notes: notes.isEmpty ? null : notes,
            contextId: line.contextId,
            projectId: line.projectId,
            deferUntil: line.deferUntil,
            dueAt: line.dueAt,
            hasTime: line.hasTime,
            tagNames: line.tagNames,
          ),
        );
      }
      if (!mounted) return;
      _captured.addAll(batch);
      _reportCaptured();
      setState(() {
        _saved = !continueCapture;
        _lastBatch = continueCapture && batch.length > 1 ? batch : const [];
        if (continueCapture) {
          _ignored.clear();
          _selectedProjects.clear();
          _keptAsOne = false;
          _title.clear();
          _notes.clear();
          _dictationFailed = false;
        }
      });
      if (ref.read(hapticsEnabledProvider)) {
        unawaited(HapticFeedback.mediumImpact());
      }
      if (continueCapture) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _titleFocus.requestFocus();
        });
      } else {
        if (batch.length > 1) _offerUndo(batch);
        Navigator.of(context).pop(batch.last);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saveFailed = true;
        if (batch.isNotEmpty) {
          // Keep only the lines not yet saved, so a retry never duplicates.
          _captured.addAll(batch);
          _lastBatch = const [];
          _title.text = [
            for (final line in lines.skip(batch.length)) line.text,
          ].join('\n');
        }
      });
      if (batch.isNotEmpty) _reportCaptured();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// Unsaved typed text that closing the sheet would lose.
  bool get _hasUnsavedText =>
      !_saved &&
      (_title.text.trim().isNotEmpty || _notes.text.trim().isNotEmpty);

  /// Runs when a pop was blocked by [PopScope] (back, barrier tap, or the close
  /// button): confirm before discarding typed text. While a save is in flight
  /// the pop is simply ignored.
  Future<void> _onPopBlocked(bool didPop, Object? result) async {
    if (didPop || _saving || _confirmingDiscard) return;
    final discard = await _confirmDiscard();
    if (discard && mounted && !_saving) Navigator.of(context).pop();
  }

  /// Asks before an app quit discards typed text. Keeping the draft cancels
  /// the quit.
  Future<AppExitResponse> _onExitRequested() async {
    if (!_hasUnsavedText) return AppExitResponse.exit;
    // The window may be hidden (menu-bar icon): the question must be seen.
    unawaited(raiseMainWindow());
    if (_confirmingDiscard || !mounted) return AppExitResponse.cancel;
    return await _confirmDiscard()
        ? AppExitResponse.exit
        : AppExitResponse.cancel;
  }

  Future<bool> _confirmDiscard() async {
    _confirmingDiscard = true;
    final discard = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        final l10n = AppLocalizations.of(ctx);
        return AlertDialog(
          title: Text(l10n.discardCaptureTitle),
          content: Text(l10n.discardCaptureBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.keepEditing),
            ),
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(ctx).colorScheme.error,
              ),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.discard),
            ),
          ],
        );
      },
    );
    _confirmingDiscard = false;
    return discard == true;
  }

  @override
  Widget build(BuildContext context) => CallbackShortcuts(
    // Enter adds a line in both fields, so a hardware keyboard saves with
    // ⌘↩ / Ctrl+Enter.
    bindings: {
      submitShortcut(Theme.of(context).platform): () => unawaited(_save()),
    },
    child: _buildSheet(context),
  );

  Widget _buildSheet(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final viewInsets = MediaQuery.viewInsetsOf(context).bottom;
    final l10n = AppLocalizations.of(context);
    // Watched so the parse refreshes when names load or change.
    final now = ref.watch(currentTimeProvider);
    final contexts = ref.watch(contextsProvider).valueOrNull ?? const [];
    final projects = ref.watch(activeProjectsProvider).valueOrNull ?? const [];
    final tags = ref.watch(tagsProvider).valueOrNull ?? const [];
    final parsed = _parse();
    final itemCount = parsed.lines.length;
    final commaCount = itemCount == 1 && !_keptAsOne
        ? commaSplitCount(_title.text)
        : 0;
    final projectLabels =
        parsed.projectPrompt != null ||
            parsed.tokens.any((t) => t.kind == CaptureTokenKind.project)
        ? projectChoiceLabels(
            projects,
            ref.watch(areasProvider).valueOrNull ?? const [],
            l10n,
          )
        : const <String, String>{};
    _title.highlight(parsed.tokens, scheme.primary);
    final readsDates = CaptureDateLanguage.ofLocale(l10n.localeName) != null;
    return PopScope(
      canPop: (!_saving || _saved) && !_hasUnsavedText,
      onPopInvokedWithResult: _onPopBlocked,
      child: Padding(
        padding: EdgeInsets.only(bottom: viewInsets),
        child: SingleChildScrollView(
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(Icons.inbox, color: scheme.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.captureTitle,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (!isDesktop)
                        IconButton(
                          tooltip: _listening
                              ? l10n.stopDictation
                              : l10n.dictate,
                          onPressed: _saving || _speechBusy
                              ? null
                              : _toggleListen,
                          icon: _speechBusy
                              ? const SizedBox.square(
                                  dimension: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Icon(
                                  _listening ? Icons.mic : Icons.mic_none,
                                  color: _listening
                                      ? scheme.error
                                      : scheme.primary,
                                ),
                        ),
                      IconButton(
                        tooltip: _captured.isEmpty ? l10n.cancel : l10n.done,
                        onPressed: _saving
                            ? null
                            : () => Navigator.of(context).maybePop(),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  if (_captured.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4, bottom: 8),
                      child: _InlineNotice(
                        icon: Icons.check_circle_outline,
                        message: l10n.captureAddedCount(_captured.length),
                        color: scheme.primary,
                        actionLabel: _lastBatch.isEmpty ? null : l10n.undo,
                        onAction: _saving ? null : _undoLastBatch,
                      ),
                    ),
                  const SizedBox(height: 4),
                  _titleField(l10n, readsDates),
                  if (itemCount > 1)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: _InlineNotice(
                        icon: Icons.content_cut,
                        message: l10n.captureSplitNotice(itemCount),
                        color: scheme.onSurfaceVariant,
                        actionLabel: l10n.captureKeepAsOne,
                        onAction: _saving ? null : _keepAsOne,
                      ),
                    )
                  else if (commaCount > 0)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: _InlineNotice(
                        icon: Icons.call_split,
                        message: l10n.captureCommaSuggestion(commaCount),
                        color: scheme.onSurfaceVariant,
                        actionLabel: l10n.captureSplitAtCommas,
                        onAction: _saving ? null : _splitAtCommas,
                      ),
                    ),
                  if (parsed.projectPrompt case final prompt?)
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final project in prompt.choices.take(2))
                          ActionChip(
                            avatar: const Icon(Icons.folder_outlined, size: 18),
                            label: Text(projectLabels[project.id]!),
                            onPressed: _saving
                                ? null
                                : () =>
                                      _selectProject(prompt.source, project.id),
                          ),
                        if (prompt.choices.length > 2)
                          TextButton(
                            onPressed: _saving
                                ? null
                                : () => _showProjectMatches(
                                    prompt.source,
                                    prompt.choices,
                                    projectLabels,
                                  ),
                            child: Text(
                              l10n.captureShowProjects(prompt.choices.length),
                            ),
                          ),
                      ],
                    ),
                  if (parsed.tokens.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Semantics(
                        container: true,
                        label: l10n.captureRecognized,
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            for (final token in parsed.distinctTokens)
                              _TokenChip(
                                key: ValueKey(token.key),
                                token: token,
                                now: now,
                                contexts: contexts,
                                projectLabels: projectLabels,
                                tags: tags,
                                onKeepAsText: _saving
                                    ? null
                                    : () => setState(
                                        () => _ignored.add(token.key),
                                      ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 10),
                  TextField(
                    enabled: !_saving,
                    controller: _notes,
                    textCapitalization: TextCapitalization.sentences,
                    minLines: 1,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: l10n.captureNotesHint,
                      border: const OutlineInputBorder(),
                      // Notes are never dropped: a brain dump saves them on
                      // every Item it makes.
                      helperText: itemCount > 1
                          ? l10n.captureNotesEachItem
                          : null,
                      helperMaxLines: 3,
                    ),
                  ),
                  if (_dictationFailed) ...[
                    const SizedBox(height: 8),
                    Text(
                      l10n.dictationUnavailable,
                      style: TextStyle(color: scheme.error),
                    ),
                  ],
                  const SizedBox(height: 16),
                  _CaptureActions(
                    submitLabel: itemCount > 1
                        ? l10n.captureSubmitCount(itemCount)
                        : l10n.captureSubmit,
                    disabled: _saving || _speechBusy || !_hasTitle,
                    saving: _saving,
                    continuing: _savingAndContinuing,
                    onContinue: () => _save(continueCapture: true),
                    onSubmit: _save,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The brain dump: one Item per line. Enter adds a line (it explains the
  /// empty-title error instead when nothing is typed yet); the field grows
  /// to a few lines, then scrolls.
  Widget _titleField(AppLocalizations l10n, bool readsDates) => TextField(
    enabled: !_saving,
    controller: _title,
    focusNode: _titleFocus,
    autofocus: true,
    keyboardType: TextInputType.multiline,
    textInputAction: TextInputAction.newline,
    textCapitalization: TextCapitalization.sentences,
    minLines: 1,
    maxLines: 6,
    inputFormatters: [_BlankLineGuard(_onBlankLineBreak)],
    style: const TextStyle(fontSize: 16),
    decoration: InputDecoration(
      hintText: l10n.captureHint,
      border: const OutlineInputBorder(),
      errorText: _saveFailed
          ? l10n.saveError
          : (_emptySubmitted ? l10n.captureEmptyError : null),
      errorMaxLines: 3,
      helperText: _title.text.isEmpty
          ? (readsDates ? l10n.captureTipDates : l10n.captureTipSigils)
          : null,
      helperMaxLines: 3,
    ),
  );
}

/// Rejects a line break that would leave the title blank, reporting it
/// through [onBlocked]: Enter on an empty brain dump has nothing to split.
class _BlankLineGuard extends TextInputFormatter {
  _BlankLineGuard(this.onBlocked);

  final VoidCallback onBlocked;

  static int _breaks(String text) => '\n'.allMatches(text).length;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.trim().isEmpty &&
        _breaks(newValue.text) > _breaks(oldValue.text)) {
      onBlocked();
      return oldValue;
    }
    return newValue;
  }
}

/// A one-line status under the title with an optional text action. Wraps,
/// so the action moves below the message at large text sizes or with long
/// translations instead of squeezing it.
class _InlineNotice extends StatelessWidget {
  const _InlineNotice({
    required this.icon,
    required this.message,
    required this.color,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String message;
  final Color color;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final label = actionLabel;
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 4,
      children: [
        Semantics(
          liveRegion: true,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  message,
                  style: TextStyle(fontSize: 12.5, color: color),
                ),
              ),
            ],
          ),
        ),
        if (label != null)
          TextButton(
            style: TextButton.styleFrom(
              visualDensity: VisualDensity.compact,
              padding: const EdgeInsets.symmetric(horizontal: 8),
            ),
            onPressed: onAction,
            child: Text(label),
          ),
      ],
    );
  }
}

/// A capture field's controller: draws recognized quick-capture tokens in
/// the accent color so the user sees exactly which words became a date,
/// context, or project. Falls back to plain text while an IME is composing,
/// where span offsets would fight the composing underline. Shared by this
/// sheet's title and the desktop toolbar's capture field.
class CaptureTextController extends TextEditingController {
  CaptureTextController({super.text});

  List<CaptureToken> _tokens = const [];
  Color _color = Colors.transparent;

  /// Sets the spans to draw. Called from build, before the field paints, so
  /// it updates fields without notifying listeners.
  void highlight(List<CaptureToken> tokens, Color color) {
    _tokens = tokens;
    _color = color;
  }

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final composing = value.composing;
    final spans = [..._tokens]..sort((a, b) => a.start.compareTo(b.start));
    if (spans.isEmpty ||
        (withComposing && composing.isValid && !composing.isCollapsed) ||
        spans.any((t) => t.end > text.length)) {
      return super.buildTextSpan(
        context: context,
        style: style,
        withComposing: withComposing,
      );
    }
    final accent = (style ?? const TextStyle()).copyWith(
      color: _color,
      fontWeight: FontWeight.w600,
      backgroundColor: _color.withValues(alpha: 0.12),
    );
    final children = <TextSpan>[];
    var at = 0;
    for (final t in spans) {
      if (t.start < at) continue;
      if (t.start > at) {
        children.add(TextSpan(text: text.substring(at, t.start)));
      }
      children.add(
        TextSpan(text: text.substring(t.start, t.end), style: accent),
      );
      at = t.end;
    }
    if (at < text.length) children.add(TextSpan(text: text.substring(at)));
    return TextSpan(style: style, children: children);
  }
}

/// States one recognized interpretation; its delete action ("Keep as text")
/// puts the words back into the title.
class _TokenChip extends StatelessWidget {
  const _TokenChip({
    required this.token,
    required this.now,
    required this.contexts,
    required this.projectLabels,
    required this.tags,
    required this.onKeepAsText,
    super.key,
  });

  final CaptureToken token;

  /// App-clock time, so the year is shown exactly when the date falls in
  /// another year of the same clock the parser used.
  final DateTime now;
  final List<GtdContext> contexts;
  final Map<String, String> projectLabels;
  final List<Tag> tags;
  final VoidCallback? onKeepAsText;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (icon, label) = switch (token.kind) {
      CaptureTokenKind.date => (
        token.isDue ? Icons.event : Icons.schedule_send_outlined,
        token.isDue
            ? l10n.dueOnDate(_date(context, l10n))
            : l10n.startsOnDate(_date(context, l10n)),
      ),
      CaptureTokenKind.context => (
        Icons.label_outline,
        contexts.where((c) => c.id == token.contextId).firstOrNull?.name ??
            token.source,
      ),
      CaptureTokenKind.project => (
        Icons.folder_outlined,
        l10n.captureChipProject(projectLabels[token.projectId] ?? token.source),
      ),
      CaptureTokenKind.tag => _tag(l10n),
    };
    return InputChip(
      avatar: Icon(icon, size: 18),
      label: Text(label),
      onDeleted: onKeepAsText,
      deleteIcon: const Icon(Icons.close, size: 18),
      deleteButtonTooltipMessage: l10n.captureKeepAsText,
    );
  }

  (IconData, String) _tag(AppLocalizations l10n) {
    final tag = tags.where((t) => t.id == token.tagId).firstOrNull;
    if (tag == null) {
      return (Icons.sell_outlined, l10n.captureChipNewTag(token.tagName!));
    }
    return (
      tag.isPerson ? Icons.person_outline : Icons.sell_outlined,
      tag.name,
    );
  }

  String _date(BuildContext context, AppLocalizations l10n) =>
      localizedDeferLabel(
        token.date!,
        l10n,
        now: now,
        alwaysShowTime: token.hasTime,
        use24h: use24HourOf(context),
      );
}

/// Equal buttons when both labels fit; full-width stacking keeps translations
/// and accessibility text readable without shrinking fonts or clipping labels.
class _CaptureActions extends StatelessWidget {
  const _CaptureActions({
    required this.submitLabel,
    required this.disabled,
    required this.saving,
    required this.continuing,
    required this.onContinue,
    required this.onSubmit,
  });

  final String submitLabel;
  final bool disabled;
  final bool saving;
  final bool continuing;
  final VoidCallback onContinue;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textStyle = Theme.of(context).textTheme.labelLarge!.copyWith(
      fontSize: 15.5,
      fontWeight: FontWeight.w600,
    );
    const padding = EdgeInsets.symmetric(horizontal: 16, vertical: 12);
    Widget progress() => const SizedBox.square(
      dimension: 18,
      child: CircularProgressIndicator(strokeWidth: 2),
    );
    final addMore = OutlinedButton.icon(
      style: OutlinedButton.styleFrom(padding: padding, textStyle: textStyle),
      onPressed: disabled ? null : onContinue,
      icon: saving && continuing
          ? progress()
          : const Icon(Icons.playlist_add, size: 18),
      label: Text(l10n.captureAddContinue),
    );
    final finish = FilledButton.icon(
      style: FilledButton.styleFrom(padding: padding, textStyle: textStyle),
      onPressed: disabled ? null : onSubmit,
      icon: saving && !continuing
          ? progress()
          : const Icon(Icons.add, size: 18),
      label: Text(submitLabel),
    );
    double requiredWidth(String label) {
      final painter = TextPainter(
        text: TextSpan(text: label, style: textStyle),
        textDirection: Directionality.of(context),
        locale: Localizations.localeOf(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      // Two 16px insets, icon, gap, and a little border/rounding tolerance.
      final width = painter.width + 60;
      painter.dispose();
      return width;
    }

    final continueWidth = requiredWidth(l10n.captureAddContinue);
    final finishWidth = requiredWidth(submitLabel);
    return LayoutBuilder(
      builder: (context, constraints) {
        final buttonWidth = (constraints.maxWidth - 12) / 2;
        if (buttonWidth >= continueWidth && buttonWidth >= finishWidth) {
          return Row(
            children: [
              Expanded(child: addMore),
              const SizedBox(width: 12),
              Expanded(child: finish),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [addMore, const SizedBox(height: 12), finish],
        );
      },
    );
  }
}
