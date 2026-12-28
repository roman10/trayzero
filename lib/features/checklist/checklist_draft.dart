import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../data/repositories/checklist_repository.dart';
import '../../domain/checklist_text.dart';
import '../../domain/entities/entities.dart';

/// One line as the editor shows it. [saved] is null until it is stored: a
/// line exists only on screen until it has text.
class ChecklistDraftLine {
  ChecklistDraftLine._(this.id, String title, this.done, this.saved)
    : text = TextEditingController(text: title);

  final String id;
  final TextEditingController text;
  final focus = FocusNode(debugLabel: 'Checklist line');
  bool done;
  ChecklistItem? saved;

  String get title => cleanChecklistTitle(text.text);
  bool get _dirty => title.isNotEmpty && title != saved?.title;
}

/// The checklist being edited in the item editor (ADR 0037).
///
/// Lines change on screen at once; writes run one after another behind them,
/// and once the last is done the lines are read back, so a tick in the list
/// beside the editor or a sync shows here without disturbing typing.
class ChecklistDraft extends ChangeNotifier {
  ChecklistDraft({
    required this.itemId,
    required ChecklistRepository repository,
    required String Function() newId,
    required this.onError,
    Checklist? initial,
  }) : _repository = repository,
       _newId = newId {
    if (initial != null) _show(initial);
  }

  /// The delay between typing and saving, as for the title and notes.
  static const saveDelay = Duration(milliseconds: 600);

  final String itemId;
  final ChecklistRepository _repository;
  final String Function() _newId;

  /// A tick, move or removal could not be saved. Typed text reports through
  /// [flush] instead, which the editor's own save calls.
  final VoidCallback onError;

  final _lines = <ChecklistDraftLine>[];
  Future<void> _queue = Future.value();
  int _writes = 0;
  Timer? _debounce;
  bool _disposed = false;

  List<ChecklistDraftLine> get lines => List.unmodifiable(_lines);

  /// Lines with text: an empty new one does not count yet.
  Iterable<ChecklistDraftLine> get _real =>
      _lines.where((l) => l.title.isNotEmpty || l.saved != null);
  int get total => _real.length;
  int get doneCount => _real.where((l) => l.done).length;
  bool get allDone => total > 0 && doneCount == total;

  bool get hasUnsaved => _writes > 0 || _lines.any((line) => line._dirty);

  // ------------------------------------------------------------- editing

  void toggle(ChecklistDraftLine line) {
    line.done = !line.done;
    final done = line.done;
    _changed();
    if (line.saved != null) _write(() => _repository.setDone(line.id, done));
  }

  /// Adds an empty line after [after], or at the end, and focuses it.
  void addLine({ChecklistDraftLine? after}) {
    // One empty line is enough: a second press goes back to it.
    final last = _lines.lastOrNull;
    if (after == null && last != null && last.text.text.trim().isEmpty) {
      _focus(last, 0);
      return;
    }
    final line = _insert(
      after == null ? _lines.length : _lines.indexOf(after) + 1,
      '',
    );
    _changed();
    _focus(line, 0);
  }

  /// Return: the text after the cursor becomes the next line. On an empty
  /// line it ends the list.
  void split(ChecklistDraftLine line) {
    final text = line.text.text;
    if (text.trim().isEmpty) {
      line.focus.unfocus();
      return;
    }
    final cursor = line.text.selection.isValid
        ? line.text.selection.end
        : text.length;
    final before = text.substring(0, cursor);
    final after = text.substring(cursor);
    final index = _lines.indexOf(line);
    if (before.trim().isEmpty) {
      // At the start: room above, and the cursor stays with its text.
      final above = _insert(index, '');
      _changed();
      _focus(above, 0);
      return;
    }
    if (after.isNotEmpty) line.text.text = before.trimRight();
    final next = _insert(index + 1, after.trimLeft());
    _changed();
    _focus(next, 0);
    _saveText();
  }

  /// Typing in [line]. Pasted lines become lines of their own.
  void typed(ChecklistDraftLine line) {
    final text = line.text.text;
    if (text.contains('\n') || text.contains('\r')) {
      final parsed = parseChecklistLines(text);
      if (parsed.isEmpty) {
        line.text.clear();
      } else {
        line.text.text = parsed.first.title;
        if (line.saved == null) line.done = parsed.first.done;
        var last = line;
        var index = _lines.indexOf(line);
        for (final next in parsed.skip(1)) {
          last = _insert(++index, next.title)..done = next.done;
        }
        _focus(last, last.text.text.length);
      }
      _saveText();
    } else {
      _debounce?.cancel();
      _debounce = Timer(saveDelay, _saveText);
    }
    _changed();
  }

  /// Backspace on an empty line: gone, with the cursor at the end of the
  /// line above. Returns what was stored, for Undo.
  ChecklistItem? removeEmpty(ChecklistDraftLine line) {
    final index = _lines.indexOf(line);
    final neighbour = index > 0
        ? _lines[index - 1]
        : _lines.elementAtOrNull(index + 1);
    if (neighbour != null) {
      _focus(neighbour, index > 0 ? neighbour.text.text.length : 0);
    }
    return remove(line);
  }

  /// Takes [line] out. Returns what was stored of it, for [restore].
  ChecklistItem? remove(ChecklistDraftLine line) {
    if (!_lines.remove(line)) return null;
    _changed();
    _retire(line);
    final saved = line.saved;
    if (saved == null) return null;
    _write(() => _repository.remove([line.id]));
    return saved.copyWith(
      title: line.title.isEmpty ? null : line.title,
      done: line.done,
    );
  }

  /// Moves [line] one place; false at the end of the list.
  bool moveBy(ChecklistDraftLine line, int delta) {
    final from = _lines.indexOf(line);
    final to = from + delta;
    if (from < 0 || to < 0 || to >= _lines.length) return false;
    move(from, to);
    return true;
  }

  /// Moves the line at [from] so that it ends up at [to].
  void move(int from, int to) {
    if (from == to) return;
    _lines.insert(to, _lines.removeAt(from));
    _changed();
    _saveText();
    _write(
      () => _repository.reorder(itemId, [for (final line in _lines) line.id]),
    );
  }

  void focusBy(ChecklistDraftLine line, int delta) {
    final next = _lines.elementAtOrNull(
      (_lines.indexOf(line) + delta).clamp(0, _lines.length),
    );
    if (next == null || next == line) return;
    final offset = line.text.selection.isValid
        ? line.text.selection.extentOffset
        : 0;
    _focus(next, offset.clamp(0, next.text.text.length));
  }

  void clearDone() {
    for (final line in _lines) {
      line.done = false;
    }
    _changed();
    _write(() => _repository.clearDone(itemId));
  }

  /// Removes every line. Returns them, for [restore].
  List<ChecklistItem> removeAll() {
    final removed = [for (final line in _lines) ?_snapshot(line)];
    final lines = List.of(_lines);
    _lines.clear();
    _changed();
    lines.forEach(_retire);
    _write(() => _repository.remove([for (final i in removed) i.id]));
    return removed;
  }

  ChecklistItem? _snapshot(ChecklistDraftLine line) => line.saved?.copyWith(
    title: line.title.isEmpty ? null : line.title,
    done: line.done,
  );

  /// [line] lost the focus: saves it, or drops it when it was left empty.
  /// Returns what an emptied stored line held, for Undo.
  ChecklistItem? left(ChecklistDraftLine line) {
    if (_disposed || !_lines.contains(line)) return null;
    if (line.title.isEmpty) return remove(line);
    _saveText();
    return null;
  }

  // -------------------------------------------------------------- saving

  /// Saves typed text and waits for every write. Throws when one failed; the
  /// text stays unsaved, so calling again retries it.
  Future<void> flush() {
    // A closed editor's text was saved as it closed.
    if (_disposed) return Future.value();
    _debounce?.cancel();
    final saving = _saveLines();
    if (saving.isNotEmpty) return Future.wait(saving);
    return _writes > 0 ? _queue : Future.value();
  }

  void _saveText() {
    _debounce?.cancel();
    for (final saving in _saveLines()) {
      saving.catchError((Object _) => onError()).ignore();
    }
  }

  List<Future<void>> _saveLines() {
    final out = <Future<void>>[];
    ChecklistDraftLine? previous;
    for (final line in _lines) {
      if (line._dirty) {
        final before = line.saved;
        final next =
            before?.copyWith(title: line.title) ??
            ChecklistItem(
              id: line.id,
              itemId: itemId,
              title: line.title,
              done: line.done,
            );
        final afterId = previous?.id;
        // Counted as stored from here on, so the next save does not repeat
        // it; a failure takes that back.
        line.saved = next;
        out.add(
          _enqueue(
            () => before == null
                ? _repository.insertLine(next, afterId: afterId)
                : _repository.rename(next.id, next.title),
          ).onError((Object error, stack) {
            if (identical(line.saved, next)) line.saved = before;
            Error.throwWithStackTrace(error, stack);
          }),
        );
      }
      if (line.saved != null) previous = line;
    }
    return out;
  }

  void _write(Future<void> Function() write) =>
      _enqueue(write).catchError((Object _) => onError()).ignore();

  Future<void> _enqueue(Future<void> Function() write) {
    _writes++;
    final result = _queue.then((_) => write());
    _queue = result
        .then<void>((_) {}, onError: (Object _) {})
        .whenComplete(() => _writes--)
        .then((_) => refresh());
    return result;
  }

  // ------------------------------------------------------------- reading

  /// Shows what is stored, unless a write is still on its way (its own
  /// refresh follows). Unsaved text and the cursor stay as they are.
  Future<void> refresh() async {
    if (_disposed || _writes > 0) return;
    final Checklist stored;
    try {
      stored = await _repository.getForItem(itemId);
    } on Object {
      return; // The next change reads again.
    }
    if (_disposed || _writes > 0) return;
    _show(stored);
    _changed();
  }

  void _show(Checklist stored) {
    final byId = {for (final line in _lines) line.id: line};
    // Lines only on screen stay below the line they were written under.
    final unsaved = <String?, List<ChecklistDraftLine>>{};
    String? above;
    for (final line in _lines) {
      if (line.saved == null) {
        (unsaved[above] ??= []).add(line);
      } else {
        above = line.id;
      }
    }
    final next = <ChecklistDraftLine>[...?unsaved.remove(null)];
    for (final item in stored) {
      final line = byId.remove(item.id);
      if (line == null) {
        next.add(ChecklistDraftLine._(item.id, item.title, item.done, item));
      } else {
        final typing = line._dirty || (line.focus.hasFocus && line.title == '');
        line
          ..saved = item
          ..done = item.done;
        if (!typing && line.title != item.title) line.text.text = item.title;
        next.add(line);
      }
      next.addAll(unsaved.remove(item.id) ?? const []);
    }
    // Under a line another device removed meanwhile.
    next.addAll(unsaved.values.expand((lines) => lines));
    final gone = [
      for (final line in _lines)
        if (!next.contains(line)) line,
    ];
    _lines
      ..clear()
      ..addAll(next);
    gone.forEach(_retire);
  }

  ChecklistDraftLine _insert(int index, String title) {
    final line = ChecklistDraftLine._(_newId(), title, false, null);
    _lines.insert(index, line);
    return line;
  }

  void _focus(ChecklistDraftLine line, int offset) {
    line.text.selection = TextSelection.collapsed(offset: offset);
    // The field may only be built in the next frame.
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (_disposed || !_lines.contains(line)) return;
        line.focus.requestFocus();
        // Desktop selects all the text of a field focused from the keyboard.
        line.text.selection = TextSelection.collapsed(
          offset: offset.clamp(0, line.text.text.length),
        );
      })
      ..scheduleFrame();
  }

  /// Frees a removed line once its field has left the screen.
  void _retire(ChecklistDraftLine line) =>
      WidgetsBinding.instance.addPostFrameCallback((_) {
        line.text.dispose();
        line.focus.dispose();
      });

  void _changed() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    // Leaving the editor any way at all keeps the text.
    flush().ignore();
    _disposed = true;
    for (final line in _lines) {
      line.text.dispose();
      line.focus.dispose();
    }
    super.dispose();
  }
}
