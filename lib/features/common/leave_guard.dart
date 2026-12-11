import 'dart:async';

import '../item_edit/item_edit_screen.dart';

/// Work a page finishes before the window shows another page in its place.
/// Resolves to false when the page must stay (its work could not be saved);
/// the page then says why itself, as the item editor shows its save error.
typedef LeaveGuard = Future<bool> Function();

final _guards = <LeaveGuard>[];

/// Registers [guard] while its page is mounted (see [readyToLeavePage]).
void addLeaveGuard(LeaveGuard guard) => _guards.add(guard);

void removeLeaveGuard(LeaveGuard guard) => _guards.remove(guard);

/// The one check before the window leaves its pages for another place.
///
/// Opening a section or a deep link (the sidebar, the rail, the command
/// palette, ⌘1–⌘5, the menu bar, a notification) replaces the pages on
/// screen instead of popping them, so their own back handling never runs.
/// This saves every open item editor's draft, including text still inside
/// its save delay ([ItemEditScreen.flushOpenEditors]), and runs each page's
/// [LeaveGuard]: the project outline waits for its outcome to be written,
/// and Clarify and the Weekly Review wait for a decision or step being
/// saved. False when something could not be saved; the caller then stays.
Future<bool> readyToLeavePage() async {
  final results = await Future.wait([
    ItemEditScreen.flushOpenEditors(),
    for (final guard in List.of(_guards)) guard(),
  ]);
  return results.every((ok) => ok);
}

/// A page's save in flight, which leaving waits out instead of cutting
/// short: a Clarify decision or a Weekly Review step being written. Register
/// [call] with [addLeaveGuard]; [dispose] lets any wait go.
class BusyLeaveGuard {
  Completer<void>? _idle;

  bool get busy => _idle != null;

  set busy(bool busy) {
    if (busy) {
      _idle ??= Completer<void>();
    } else {
      _release();
    }
  }

  /// Resolves, always to true, once nothing is being saved.
  Future<bool> call() async {
    for (var idle = _idle; idle != null; idle = _idle) {
      await idle.future;
    }
    return true;
  }

  void dispose() => _release();

  void _release() {
    final idle = _idle;
    _idle = null;
    idle?.complete();
  }
}
