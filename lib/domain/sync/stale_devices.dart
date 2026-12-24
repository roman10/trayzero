/// Another device in the sync space and when it last synced, by this
/// device's knowledge of it.
typedef DeviceContact = ({String id, String name, DateTime lastSynced});

/// Calendar days without a sync after which a device counts as stale...
const staleDeviceAfterDays = 3;

/// ...and after which it no longer does: it is probably not coming back.
const staleDeviceGiveUpAfterDays = 30;

/// The devices in [contacts] whose changes may be missing here (ADR 0020
/// §10): last heard from [staleDeviceAfterDays] to
/// [staleDeviceGiveUpAfterDays] calendar days before [now], the most recent
/// first.
///
/// Of devices with the same name only the one that synced last counts: a
/// phone that was paired again has a new id under its old name. A time in
/// the future comes from a clock that is off, and says nothing is stale.
List<DeviceContact> staleDevices(
  Iterable<DeviceContact> contacts,
  DateTime now,
) {
  final latest = <String, DeviceContact>{};
  for (final contact in contacts) {
    final name = contact.name.trim().toLowerCase();
    final known = latest[name];
    if (known == null || contact.lastSynced.isAfter(known.lastSynced)) {
      latest[name] = contact;
    }
  }
  final today = _day(now);
  return [
    for (final contact in latest.values)
      if (today.difference(_day(contact.lastSynced)).inDays
          case >= staleDeviceAfterDays && <= staleDeviceGiveUpAfterDays)
        contact,
  ]..sort((a, b) => b.lastSynced.compareTo(a.lastSynced));
}

/// The local calendar day of [time], as UTC midnight so that days are always
/// 24 hours apart.
DateTime _day(DateTime time) {
  final local = time.toLocal();
  return DateTime.utc(local.year, local.month, local.day);
}
