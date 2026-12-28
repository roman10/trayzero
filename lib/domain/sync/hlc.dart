/// A hybrid logical clock timestamp (ADR 0020): wall-clock milliseconds, a
/// counter for changes within one millisecond (or while a peer's clock runs
/// ahead), and the id of the device that issued it. Every sync change is
/// stamped with one; the greater stamp wins a field.
///
/// Stamps are totally ordered (time, then counter, then device id), so two
/// devices never tie. The text form sorts the same way as [compareTo].
final class Hlc implements Comparable<Hlc> {
  const Hlc(this.millis, this.counter, this.node)
    : assert(millis >= 0 && millis <= _maxMillis),
      assert(counter >= 0 && counter <= _maxCounter);

  /// The zero stamp of [node]: before anything it issues.
  const Hlc.zero(String node) : this(0, 0, node);

  static const _millisDigits = 15;
  static const _counterDigits = 6;
  static const _maxMillis = 999999999999999;
  static const _maxCounter = 0xFFFFFF;

  final int millis;
  final int counter;
  final String node;

  /// Parses [toString]'s form; throws [FormatException] for anything else.
  factory Hlc.parse(String text) {
    final first = text.indexOf('-');
    final second = first < 0 ? -1 : text.indexOf('-', first + 1);
    if (first != _millisDigits ||
        second != first + 1 + _counterDigits ||
        second == text.length - 1) {
      throw FormatException('Not a sync clock stamp', text);
    }
    final millis = int.tryParse(text.substring(0, first));
    final counter = int.tryParse(text.substring(first + 1, second), radix: 16);
    if (millis == null || counter == null || millis < 0 || counter < 0) {
      throw FormatException('Not a sync clock stamp', text);
    }
    return Hlc(millis, counter, text.substring(second + 1));
  }

  /// The stamp for a change made on this device at [nowMillis], after the
  /// last stamp it issued or received ([last]).
  static Hlc send(Hlc last, int nowMillis) {
    if (nowMillis > last.millis) return Hlc(nowMillis, 0, last.node);
    return Hlc(last.millis, _next(last.counter), last.node);
  }

  /// This device's clock after reading [remote] at [nowMillis], so every
  /// later local stamp is greater than everything already seen.
  static Hlc receive(Hlc last, Hlc remote, int nowMillis) {
    final millis = [
      last.millis,
      remote.millis,
      nowMillis,
    ].reduce((a, b) => a > b ? a : b);
    final counter = millis == last.millis && millis == remote.millis
        ? _next(last.counter > remote.counter ? last.counter : remote.counter)
        : millis == last.millis
        ? _next(last.counter)
        : millis == remote.millis
        ? _next(remote.counter)
        : 0;
    return Hlc(millis, counter, last.node);
  }

  /// The clock time that stamps the rows a device already holds when it
  /// turns sync on at [enabledAtMillis] (ADR 0020 §9): earlier than any
  /// change made under sync can be, and the later sync is turned on, the
  /// earlier still. So a copy a device brings into a space never wins over
  /// what the space already holds, the copies of devices that came before
  /// included, and a device on an older version, which knows nothing of
  /// this, merges it by the same stamps.
  static int heldBeforeSyncMillis(int enabledAtMillis) =>
      (2 * _syncEpochMillis - enabledAtMillis).clamp(0, _syncEpochMillis);

  /// Whether a change at [millis] is a row held from before sync
  /// ([heldBeforeSyncMillis]) rather than a change made under sync.
  static bool isHeldBeforeSync(int millis) => millis < _syncEpochMillis;

  /// 2026-01-01 UTC, before any build that could sync: every change made
  /// under sync is stamped later, unless its device's clock is wrong.
  static const _syncEpochMillis = 1767225600000;

  static int _next(int counter) {
    if (counter >= _maxCounter) {
      throw StateError('Sync clock counter overflow');
    }
    return counter + 1;
  }

  @override
  int compareTo(Hlc other) {
    final byMillis = millis.compareTo(other.millis);
    if (byMillis != 0) return byMillis;
    final byCounter = counter.compareTo(other.counter);
    return byCounter != 0 ? byCounter : node.compareTo(other.node);
  }

  bool operator >(Hlc other) => compareTo(other) > 0;
  bool operator <(Hlc other) => compareTo(other) < 0;

  @override
  bool operator ==(Object other) =>
      other is Hlc &&
      other.millis == millis &&
      other.counter == counter &&
      other.node == node;

  @override
  int get hashCode => Object.hash(millis, counter, node);

  @override
  String toString() =>
      '${millis.toString().padLeft(_millisDigits, '0')}-'
      '${counter.toRadixString(16).padLeft(_counterDigits, '0')}-$node';
}
