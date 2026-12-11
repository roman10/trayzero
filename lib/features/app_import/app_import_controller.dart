import '../../core/apple_reminders_gateway.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/microsoft_todo_gateway.dart';
import '../../core/platform_capabilities.dart';
import '../../application/read_microsoft_todo_import.dart';
import '../../application/import_from_app.dart';
import '../../application/providers.dart';
import '../../domain/import/import_choice.dart';
import '../../domain/import/import_plan.dart';
import '../../domain/import/import_resolution.dart';
import '../settings/settings_controller.dart';

/// Steps of the import-from-another-app flow (ADR 0008).
enum AppImportStep {
  sources,
  appleLists,
  reading,
  preview,
  importing,
  done,
  undoing,
  undone,
}

/// Why the last attempt stopped; localized by the screen.
enum AppImportError {
  unrecognized,
  noTasks,
  unreadable,
  invalidJson,
  encrypted,
  writeFailed,
  undoFailed,
  microsoftSignIn,
  microsoftPermission,
  microsoftNetwork,
  microsoftUnavailable,
  appleDenied,
  appleUnavailable,
  appleListsChanged,
}

/// A file the user picked: its name (for Todoist's project name) and bytes.
typedef PickedImportFile = ({String name, List<int> bytes});

/// Opens the system file picker. Any file type: Android's picker cannot
/// reliably filter `.csv`/`.taskpaper`. Overridden in widget tests.
final pickImportFileProvider = Provider<Future<PickedImportFile?> Function()>(
  (ref) => () async {
    final result = await FilePicker.pickFiles(
      type: FileType.any,
      withData: true,
    );
    final file = result?.files.firstOrNull;
    final bytes = file?.bytes;
    if (file == null || bytes == null) return null;
    return (name: file.name, bytes: bytes);
  },
);

@immutable
class AppImportState {
  const AppImportState({
    this.step = AppImportStep.sources,
    this.source,
    this.plan,
    this.choice,
    this.preview,
    this.receipt,
    this.error,
    this.appleLists = const [],
    this.selectedAppleListIds = const {},
    this.previouslyImported = false,
    this.viewingHistory = false,
    this.keptTasks = 0,
    this.prioritiesTurnedOn = false,
  });

  final AppImportStep step;
  final ImportSourceApp? source;
  final ImportPlan? plan;

  /// What the preview checklist leaves in; its plan is [plan].
  final ImportChoice? choice;

  /// Counts and names for what [choice] leaves in.
  final ImportPreview? preview;
  final ImportReceipt? receipt;
  final AppImportError? error;
  final List<AppleRemindersList> appleLists;
  final Set<String> selectedAppleListIds;
  final bool previouslyImported;
  final bool viewingHistory;
  final int keptTasks;

  /// The import brought priorities in, so the action-priorities setting was
  /// switched on to make them visible.
  final bool prioritiesTurnedOn;

  /// Back must not interrupt a write in progress.
  bool get busy =>
      step == AppImportStep.reading ||
      step == AppImportStep.importing ||
      step == AppImportStep.undoing;
}

class AppImportController extends AutoDisposeNotifier<AppImportState> {
  bool _disposed = false;

  @override
  AppImportState build() {
    _disposed = false;
    ref.onDispose(() {
      _disposed = true;
      _attempt++;
    });
    return const AppImportState();
  }

  int _attempt = 0;

  /// Cancel a Microsoft read; late browser/HTTP responses cannot change state.
  void cancelMicrosoftRead() {
    if (state.source != ImportSourceApp.microsoftToDo ||
        state.step != AppImportStep.reading) {
      return;
    }
    _attempt++;
    state = const AppImportState();
  }

  Future<void> connectMicrosoftTodo() async {
    if (state.busy) return;
    final attempt = ++_attempt;
    bool cancelled() => _disposed || attempt != _attempt;
    state = const AppImportState(
      step: AppImportStep.reading,
      source: ImportSourceApp.microsoftToDo,
    );
    try {
      final plan = await ref.read(readMicrosoftTodoImportProvider)(
        isCancelled: cancelled,
      );
      if (cancelled()) return;
      final preview = await _import.preview(plan);
      if (cancelled()) return;
      state = AppImportState(
        step: AppImportStep.preview,
        source: ImportSourceApp.microsoftToDo,
        plan: plan,
        choice: ImportChoice(plan),
        preview: preview,
      );
    } on MicrosoftTodoException catch (e) {
      if (cancelled()) return;
      if (e.failure == MicrosoftTodoFailure.cancelled) {
        state = const AppImportState();
        return;
      }
      state = AppImportState(
        source: ImportSourceApp.microsoftToDo,
        error: switch (e.failure) {
          MicrosoftTodoFailure.unavailable =>
            AppImportError.microsoftUnavailable,
          MicrosoftTodoFailure.permission => AppImportError.microsoftPermission,
          MicrosoftTodoFailure.signIn => AppImportError.microsoftSignIn,
          _ => AppImportError.microsoftNetwork,
        },
      );
    } on ImportFormatException catch (e) {
      if (cancelled()) return;
      state = AppImportState(
        source: ImportSourceApp.microsoftToDo,
        error: e.failure == ImportFailure.noTasks
            ? AppImportError.noTasks
            : AppImportError.unreadable,
      );
    } catch (_) {
      if (cancelled()) return;
      state = const AppImportState(
        source: ImportSourceApp.microsoftToDo,
        error: AppImportError.microsoftNetwork,
      );
    }
  }

  Future<void> loadAppleLists() async {
    if (state.busy) return;
    final gateway = ref.read(appleRemindersGatewayProvider);
    state = const AppImportState(
      step: AppImportStep.reading,
      source: ImportSourceApp.appleReminders,
    );
    try {
      final lists = await gateway.requestLists();
      if (_disposed) return;
      state = AppImportState(
        step: AppImportStep.appleLists,
        source: ImportSourceApp.appleReminders,
        appleLists: List.unmodifiable(lists),
      );
    } catch (error) {
      if (_disposed) return;
      state = AppImportState(
        source: ImportSourceApp.appleReminders,
        error: _appleError(error),
      );
    }
  }

  void toggleAppleList(String id) {
    if (state.step != AppImportStep.appleLists ||
        !state.appleLists.any((list) => list.id == id)) {
      return;
    }
    final selected = {...state.selectedAppleListIds};
    if (!selected.add(id)) selected.remove(id);
    state = AppImportState(
      step: AppImportStep.appleLists,
      source: ImportSourceApp.appleReminders,
      appleLists: state.appleLists,
      selectedAppleListIds: Set.unmodifiable(selected),
    );
  }

  Future<void> previewAppleReminders() async {
    if (state.step != AppImportStep.appleLists ||
        state.selectedAppleListIds.isEmpty) {
      return;
    }
    final before = state;
    final prepare = ref.read(prepareAppleRemindersImportProvider);
    final importer = _import;
    state = AppImportState(
      step: AppImportStep.reading,
      source: before.source,
      appleLists: before.appleLists,
      selectedAppleListIds: before.selectedAppleListIds,
    );
    try {
      final plan = await prepare(
        before.appleLists,
        before.selectedAppleListIds,
      );
      final preview = await importer.preview(plan);
      if (_disposed) return;
      state = AppImportState(
        step: AppImportStep.preview,
        source: before.source,
        plan: plan,
        choice: ImportChoice(plan),
        preview: preview,
        appleLists: before.appleLists,
        selectedAppleListIds: before.selectedAppleListIds,
      );
    } catch (error) {
      if (_disposed) return;
      state = AppImportState(
        step: AppImportStep.appleLists,
        source: before.source,
        appleLists: before.appleLists,
        selectedAppleListIds: before.selectedAppleListIds,
        error:
            error is ImportFormatException &&
                error.failure == ImportFailure.noTasks
            ? AppImportError.noTasks
            : _appleError(error),
      );
    }
  }

  AppImportError _appleError(Object error) => switch (error) {
    AppleRemindersException(failure: AppleRemindersFailure.denied) =>
      AppImportError.appleDenied,
    AppleRemindersException(failure: AppleRemindersFailure.listsChanged) =>
      AppImportError.appleListsChanged,
    _ => AppImportError.appleUnavailable,
  };

  ImportFromApp get _import => ref.read(importFromAppProvider);

  /// Picks a file and previews it as [source]; a cancelled picker is a no-op.
  Future<void> chooseFile(ImportSourceApp source) async {
    if (state.busy) return;
    final before = state;
    state = AppImportState(step: AppImportStep.reading, source: source);
    try {
      final file = await ref.read(pickImportFileProvider)();
      if (_disposed) return;
      if (file == null) {
        state = before;
        return;
      }
      await _previewWith(
        source,
        () => _import.parseFile(source, fileName: file.name, bytes: file.bytes),
      );
    } catch (_) {
      if (_disposed) return;
      state = AppImportState(source: source, error: AppImportError.unreadable);
    }
  }

  /// Previews pasted [text] as [source].
  Future<void> pasteText(ImportSourceApp source, String text) async {
    if (state.busy) return;
    await _previewWith(source, () => _import.parseText(source, text));
  }

  Future<void> _previewWith(
    ImportSourceApp source,
    ImportPlan Function() parse,
  ) async {
    state = AppImportState(step: AppImportStep.reading, source: source);
    try {
      // The checklist offers only what can still import.
      final plan = await _import.withoutImported(parse());
      final preview = await _import.preview(plan);
      if (_disposed) return;
      final previouslyImported = await _import.wasImported(plan);
      if (_disposed) return;
      state = AppImportState(
        step: AppImportStep.preview,
        source: source,
        plan: plan,
        choice: ImportChoice(plan),
        preview: preview,
        previouslyImported: previouslyImported,
      );
    } on ImportFormatException catch (e) {
      if (_disposed) return;
      state = AppImportState(
        source: source,
        error: switch (e.failure) {
          ImportFailure.unrecognized => AppImportError.unrecognized,
          ImportFailure.noTasks => AppImportError.noTasks,
          ImportFailure.unreadable => AppImportError.unreadable,
          ImportFailure.invalidJson => AppImportError.invalidJson,
          ImportFailure.encrypted => AppImportError.encrypted,
        },
      );
    } catch (_) {
      // A parser bug on odd input must not strand the flow.
      if (_disposed) return;
      state = AppImportState(source: source, error: AppImportError.unreadable);
    }
  }

  /// Back from the preview or list choice, or entering a source: nothing was written.
  void reset() {
    if (state.busy) return;
    if (state.step == AppImportStep.preview &&
        state.source == ImportSourceApp.appleReminders &&
        state.appleLists.isNotEmpty) {
      state = AppImportState(
        step: AppImportStep.appleLists,
        source: state.source,
        appleLists: state.appleLists,
        selectedAppleListIds: state.selectedAppleListIds,
      );
    } else {
      state = const AppImportState();
    }
  }

  /// Reopens a saved receipt from the source page, where it can be undone.
  void showLastImport(ImportReceipt receipt) {
    final history = receipt.history;
    if (history == null || state.busy || state.step != AppImportStep.sources) {
      return;
    }
    state = AppImportState(
      step: AppImportStep.done,
      source: history.source,
      receipt: receipt,
      viewingHistory: true,
    );
  }

  /// Ticks or unticks one task in the preview checklist.
  void toggleItem(int item) => _choose((c) => c.toggleItem(item));

  /// Ticks or unticks a Project or status group in the preview checklist.
  void toggleGroup(ImportChoiceGroup group) =>
      _choose((c) => c.toggleGroup(group));

  /// Ticks or unticks everything in the preview checklist.
  void chooseAll(bool chosen) => _choose((c) => c.chooseAll(chosen));

  int _choiceSeq = 0;
  int _recounts = 0;

  /// A checklist change is still being counted (tests wait on this).
  @visibleForTesting
  bool get recounting => _recounts > 0;

  /// Applies a checklist change at once, then recounts the preview.
  Future<void> _choose(ImportChoice Function(ImportChoice) change) async {
    final current = state;
    final choice = current.choice;
    if (choice == null || current.step != AppImportStep.preview) return;
    final next = change(choice);
    if (identical(next, choice)) return;
    final seq = ++_choiceSeq;
    AppImportState withPreview(ImportPreview? preview) => AppImportState(
      step: AppImportStep.preview,
      source: current.source,
      plan: current.plan,
      choice: next,
      preview: preview,
      previouslyImported: current.previouslyImported,
      appleLists: current.appleLists,
      selectedAppleListIds: current.selectedAppleListIds,
    );
    state = withPreview(current.preview);
    _recounts++;
    try {
      final preview = await _import.preview(next.chosenPlan);
      if (_disposed || seq != _choiceSeq || !identical(state.choice, next)) {
        return;
      }
      state = withPreview(preview);
    } catch (_) {
      // The ticks stand; the counts catch up on the next change or import.
    } finally {
      _recounts--;
    }
  }

  /// Writes the previewed plan, as far as the checklist leaves it, in one
  /// transaction.
  Future<void> confirm() async {
    final plan = state.choice?.chosenPlan ?? state.plan;
    if (plan == null ||
        state.step != AppImportStep.preview ||
        !plan.hasImportableData ||
        (plan.mindwtrDetails != null &&
            plan.items.isEmpty &&
            (state.preview?.writesNothing ?? false))) {
      return;
    }
    final before = state;
    _choiceSeq++;
    state = AppImportState(
      step: AppImportStep.importing,
      source: before.source,
      plan: before.plan,
      choice: before.choice,
      preview: before.preview,
      previouslyImported: before.previouslyImported,
    );
    try {
      final receipt = await _import(plan);
      if (_disposed) return;
      if (receipt.history != null) ref.invalidate(lastImportProvider);
      if (plan.mindwtrDetails != null &&
          receipt.itemIds.isEmpty &&
          receipt.projectIds.isEmpty &&
          receipt.areaIds.isEmpty) {
        // Everything chosen arrived meanwhile: offer what is left.
        final fresh = await _import.withoutImported(before.plan ?? plan);
        final preview = await _import.preview(fresh);
        if (!_disposed) {
          state = AppImportState(
            step: AppImportStep.preview,
            source: before.source,
            plan: fresh,
            choice: ImportChoice(fresh),
            preview: preview,
          );
        }
        return;
      }
      // Priorities are off by default, which would hide the ones just
      // imported. Remember what the import switched on so Undo can restore it.
      final priorities = ref.read(actionPriorityModeProvider.notifier);
      final turnedOn =
          receipt.hasPriorities &&
          ref.read(actionPriorityModeProvider) == ActionPriorityMode.disabled;
      if (turnedOn) await priorities.setEnabled(true);
      await _rememberPrioritiesTurnedOn(
        receipt,
        turnedOn ? ref.read(actionPriorityModeProvider) : null,
      );
      if (_disposed) return;
      state = AppImportState(
        step: AppImportStep.done,
        source: before.source,
        preview: before.preview,
        previouslyImported: before.previouslyImported,
        receipt: receipt,
        prioritiesTurnedOn: turnedOn,
      );
    } catch (_) {
      // The transaction rolled back: nothing was added.
      if (_disposed) return;
      state = AppImportState(
        step: AppImportStep.preview,
        source: before.source,
        plan: before.plan,
        choice: before.choice,
        preview: before.preview,
        previouslyImported: before.previouslyImported,
        error: AppImportError.writeFailed,
        appleLists: before.appleLists,
        selectedAppleListIds: before.selectedAppleListIds,
      );
    }
  }

  static const _prioritiesMarkerKey = 'import_turned_on_priorities';

  String? _receiptKey(ImportReceipt receipt) =>
      receipt.batchId ?? receipt.itemIds.firstOrNull;

  /// Stored in preferences (not the receipt) because the switch happens after
  /// the import transaction commits; it also survives reopening the last
  /// import. One marker for all sources: each import overwrites or clears
  /// it, so only the most recent import can switch priorities back off.
  /// Undoing an older import from another source leaves the setting as is,
  /// which is the safe side, since a later import may rely on it.
  Future<void> _rememberPrioritiesTurnedOn(
    ImportReceipt receipt,
    ActionPriorityMode? mode,
  ) async {
    final prefs = ref.read(sharedPreferencesProvider);
    final key = _receiptKey(receipt);
    if (mode == null || key == null) {
      await prefs.remove(_prioritiesMarkerKey);
    } else {
      await prefs.setString(_prioritiesMarkerKey, '$key|${mode.name}');
    }
  }

  /// Switches priorities back off if this import turned them on and the user
  /// has not changed the sort since.
  Future<void> _restorePriorities(ImportReceipt receipt) async {
    final prefs = ref.read(sharedPreferencesProvider);
    final marker = prefs.getString(_prioritiesMarkerKey);
    final key = _receiptKey(receipt);
    if (marker == null || key == null || !marker.startsWith('$key|')) return;
    await prefs.remove(_prioritiesMarkerKey);
    final mode = marker.substring(key.length + 1);
    if (ref.read(actionPriorityModeProvider).name == mode) {
      await ref.read(actionPriorityModeProvider.notifier).setEnabled(false);
    }
  }

  /// Removes everything the import added.
  Future<void> undo() async {
    final receipt = state.receipt;
    if (receipt == null || state.step != AppImportStep.done) return;
    final before = state;
    state = AppImportState(
      step: AppImportStep.undoing,
      source: before.source,
      preview: before.preview,
      previouslyImported: before.previouslyImported,
      receipt: receipt,
      viewingHistory: before.viewingHistory,
    );
    try {
      final kept = await _import.undo(receipt);
      await _restorePriorities(receipt);
      if (_disposed) return;
      ref.invalidate(lastImportProvider);
      state = AppImportState(
        step: AppImportStep.undone,
        source: before.source,
        viewingHistory: before.viewingHistory,
        keptTasks: kept,
      );
    } catch (_) {
      if (_disposed) return;
      state = AppImportState(
        step: AppImportStep.done,
        source: before.source,
        preview: before.preview,
        previouslyImported: before.previouslyImported,
        receipt: receipt,
        viewingHistory: before.viewingHistory,
        error: AppImportError.undoFailed,
      );
    }
  }
}

final appImportControllerProvider =
    NotifierProvider.autoDispose<AppImportController, AppImportState>(
      AppImportController.new,
    );

/// Platform filtering stays out of widget build methods.
final appImportSourcesProvider = Provider<List<ImportSourceApp>>(
  (ref) => [
    if (ref.watch(appleRemindersGatewayProvider).supported)
      ImportSourceApp.appleReminders,
    for (final source in ImportSourceApp.values)
      if (source != ImportSourceApp.appleReminders &&
          (!isDesktop || source != ImportSourceApp.microsoftToDo))
        source,
  ],
);

/// The latest import from each source that can still be undone.
final lastImportProvider = FutureProvider.autoDispose
    .family<ImportReceipt?, ImportSourceApp>(
      (ref, source) => ref.watch(importFromAppProvider).latestImport(source),
    );
