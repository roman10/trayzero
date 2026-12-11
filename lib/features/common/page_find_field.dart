import 'package:flutter/widgets.dart';

/// Find fields that narrow the list of the page they sit on, such as the
/// Projects page's. On desktop, ⌘F (Ctrl+F) focuses the one on the current
/// page instead of opening Search (see [focusPageFindField]); the command
/// palette (⌘K) still searches everything.
final _fields = <FocusNode>[];

/// Registers [field] while its page is built; pair with
/// [unregisterPageFindField] in `dispose`.
void registerPageFindField(FocusNode field) => _fields.add(field);

void unregisterPageFindField(FocusNode field) => _fields.remove(field);

/// Focuses, and selects the text of, the newest find field on the current
/// route. False when the page has none, so ⌘F opens Search as before.
bool focusPageFindField() {
  for (final field in _fields.reversed) {
    final context = field.context;
    if (context == null || !context.mounted || !field.canRequestFocus) {
      continue;
    }
    if (ModalRoute.isCurrentOf(context) == false) continue;
    field.requestFocus();
    final editable = context
        .findAncestorStateOfType<EditableTextState>()
        ?.widget
        .controller;
    if (editable != null) {
      editable.selection = TextSelection(
        baseOffset: 0,
        extentOffset: editable.text.length,
      );
    }
    return true;
  }
  return false;
}
