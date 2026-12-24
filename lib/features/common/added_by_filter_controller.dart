import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'added_by_filter.dart';

/// One page's "Added by" choice (Inbox, Projects). Kept for the session only.
///
/// [rows] is every row the page has, before any filter, and [addedBy] says
/// who added one. Once no assistant's rows are left, or none of the chosen
/// assistant's, the choice goes back to Anyone for good: rows that return
/// later, by Undo for instance, do not turn it on again.
class AddedByFilterController<T> extends Notifier<AddedByFilter> {
  AddedByFilterController(this.rows, this.addedBy);

  final ProviderListenable<AsyncValue<List<T>>> rows;
  final String? Function(T row) addedBy;

  @override
  AddedByFilter build() {
    ref.listen(rows, (_, next) {
      // Still loading: nothing is known to be gone.
      final list = next.valueOrNull;
      if (list == null) return;
      final choice = state.within(assistantsIn(list.map(addedBy)));
      if (choice != state) state = choice;
    });
    return AddedByFilter.anyone;
  }

  void set(AddedByFilter choice) => state = choice;
}
