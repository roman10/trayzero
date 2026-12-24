import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

// Dart's local time zone is the process's (`TZ`) and cannot change while a
// test runs. A value "saved in another zone" is crafted instead: the instant
// a device in [zone] would have stored, computed with the IANA database.
// test/time_zone/travel_test.dart covers real zone changes across processes.

var _loaded = false;

tz.Location _zone(String name) {
  if (!_loaded) {
    tzdata.initializeTimeZones();
    _loaded = true;
  }
  return tz.getLocation(name);
}

/// The instant of [hour]:[minute] on the given day in [zone].
DateTime instantIn(
  String zone,
  int year,
  int month,
  int day, [
  int hour = 0,
  int minute = 0,
]) => DateTime.fromMillisecondsSinceEpoch(
  tz.TZDateTime(_zone(zone), year, month, day, hour, minute)
      .millisecondsSinceEpoch,
);

/// Unix seconds of [instantIn], as Drift stores a DateTime.
int secondsIn(
  String zone,
  int year,
  int month,
  int day, [
  int hour = 0,
  int minute = 0,
]) =>
    instantIn(zone, year, month, day, hour, minute).millisecondsSinceEpoch ~/
    1000;

/// A zone whose midnight on [day] is far from this process's: at least nine
/// hours away, so a local midnight saved there falls on another day or far
/// from midnight here, whatever `TZ` the suite runs under.
String farZone(DateTime day) {
  final here = DateTime(day.year, day.month, day.day).timeZoneOffset;
  const candidates = ['Pacific/Kiritimati', 'Pacific/Pago_Pago'];
  Duration offset(String name) => Duration(
    milliseconds: tz.TZDateTime(_zone(name), day.year, day.month, day.day)
        .timeZoneOffset
        .inMilliseconds,
  );
  return candidates.reduce(
    (a, b) => (offset(a) - here).abs() >= (offset(b) - here).abs() ? a : b,
  );
}
