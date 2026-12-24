import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../domain/entities/entities.dart';
import '../common/added_by_filter.dart';
import '../common/added_by_filter_controller.dart';

/// The Inbox page's "Added by" choice. Only that page follows it: Clarify at
/// `/process`, the Inbox count and everything else keep the whole Inbox.
final inboxAddedByFilterProvider =
    NotifierProvider<AddedByFilterController<Item>, AddedByFilter>(
      () => AddedByFilterController(
        inboxItemsProvider,
        (Item item) => item.addedBy,
      ),
    );

/// The items of [inbox] the Inbox page shows under [filter], in order. A
/// filter with nothing left to tell apart hides nothing.
List<Item> visibleInboxItems(List<Item> inbox, AddedByFilter filter) {
  final choice = filter.within(assistantsIn(inbox.map((i) => i.addedBy)));
  if (choice.isAnyone) return inbox;
  return [
    for (final item in inbox)
      if (choice.matches(item.addedBy)) item,
  ];
}

/// What the Inbox page shows: [items], of [total] in the Inbox, and the
/// [assistants] that added any of those (empty hides the filter).
typedef InboxView = ({
  List<Item> items,
  int total,
  List<String> assistants,
  AddedByFilter filter,
});

final inboxViewProvider = Provider.autoDispose<AsyncValue<InboxView>>((ref) {
  final inbox = ref.watch(inboxItemsProvider);
  final filter = ref.watch(inboxAddedByFilterProvider);
  return inbox.whenData((list) {
    final assistants = assistantsIn(list.map((i) => i.addedBy));
    return (
      items: visibleInboxItems(list, filter),
      total: list.length,
      assistants: assistants,
      filter: filter.within(assistants),
    );
  });
});
