/// The most characters a device's name may have, so lists of devices stay
/// readable and a device record stays small.
const syncDeviceNameMaxLength = 40;

/// [raw] as a device name: trimmed, and cut at [syncDeviceNameMaxLength]
/// characters. Null when nothing is left, so the caller keeps the name it
/// had or offers a default.
String? cleanDeviceName(String raw) {
  var name = raw.trim();
  final runes = name.runes;
  if (runes.length > syncDeviceNameMaxLength) {
    name = String.fromCharCodes(
      runes.take(syncDeviceNameMaxLength),
    ).trimRight();
  }
  return name.isEmpty ? null : name;
}
