import 'entities/entities.dart';

/// The lists whose Items can be sorted into named sections: Reference and
/// Someday / Maybe (ADR 0025). Each list has its own sections, and an Item is
/// in at most one section of the list it is in.
enum SectionedList {
  reference(ItemStatus.reference),
  someday(ItemStatus.someday);

  const SectionedList(this.status);

  /// The status of the Items the list holds.
  final ItemStatus status;
}
