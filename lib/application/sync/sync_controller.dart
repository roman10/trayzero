import 'dart:async';

import 'package:drift/drift.dart' show TableUpdateQuery;
import 'package:flutter/foundation.dart' show setEquals;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/clock.dart';
import '../../core/platform_capabilities.dart';
import '../../core/sync_location.dart';
import '../../domain/sync/lan_pairing_code.dart';
import '../../data/providers.dart';
import '../../data/sync/sync_store.dart';
import '../../data/sync/synced_schema.dart';
import '../../domain/sync/device_name.dart';
import '../../domain/sync/sync_problem.dart';
import '../../infrastructure/sync/lan_bluetooth.dart';
import '../../infrastructure/sync/lan_sync_locations.dart';
import '../../infrastructure/sync/lan_sync_transport.dart';
import 'device_identity.dart';
import 'lan_sync_host.dart';
import 'run_sync.dart';
import 'sync_history.dart';
import 'sync_providers.dart';

/// Why the last sync did not finish, in terms a person can act on.
enum SyncIssue {
  /// The folder is gone, moved, or no longer granted to the app.
  locationUnavailable,

  /// This device no longer holds the space's key (restored or reinstalled):
  /// it must join again.
  missingKey,

  /// The folder holds another space, or one with a different key.
  differentSpace,

  /// Another device runs a newer Trayzero.
  newerFormat,

  /// A file in the folder does not open; a folder sync tool may still be
  /// delivering it.
  damagedFile,

  /// The Mac is off, asleep, unreachable, or no longer proves its identity.
  lanUnavailable,
  lanBluetoothPermission,
  lanBluetoothOff,
  lanIdentityMismatch,

  /// The system needs the person's OK before this device can use the local
  /// network, and can still ask for it...
  lanPermission,

  /// ...or only its settings can give it now.
  lanPermissionBlocked,

  /// This device is on no Wi-Fi.
  lanNoWifi,

  /// The code scanned to reconnect belongs to another host.
  lanWrongCode,

  /// The Mac no longer authorizes this device.
  lanAccessRevoked,

  /// Anything else: tried again at the next trigger.
  failed,
}

/// The space this device is in.
final class SyncMembership {
  const SyncMembership({
    required this.spaceId,
    required this.deviceId,
    required this.deviceName,
    required this.location,
  });

  final String spaceId;
  final String deviceId;
  final String deviceName;
  final SyncLocation location;
}

final class SyncStatus {
  const SyncStatus({
    this.loaded = false,
    this.membership,
    this.running = false,
    this.lastSuccess,
    this.issue,
    this.reidentified = false,
    this.pendingLocalChanges = false,
    this.usingBluetooth = false,
    this.looking = false,
    this.requested = false,
  });

  /// False until the first read of the database.
  final bool loaded;

  /// Null while sync is off.
  final SyncMembership? membership;
  final bool running;

  /// When this device last finished syncing its lists.
  final DateTime? lastSuccess;
  final SyncIssue? issue;
  final bool pendingLocalChanges;
  final bool usingBluetooth;

  /// The running sync follows one that could not find the host, and the host
  /// has not answered yet. Until then [issue] still holds.
  final bool looking;

  /// Whether the person asked for the running sync.
  final bool requested;

  /// Whether this device found it had been copied and now syncs under a new
  /// id (ADR 0020 §5). Stays until sync is turned off.
  final bool reidentified;

  SyncStatus copyWith({
    bool? running,
    DateTime? Function()? lastSuccess,
    bool? pendingLocalChanges,
    bool? usingBluetooth,
    bool? looking,
    bool? requested,
    SyncIssue? Function()? issue,
    bool? reidentified,
    SyncMembership? membership,
  }) => SyncStatus(
    loaded: true,
    membership: membership ?? this.membership,
    running: running ?? this.running,
    lastSuccess: lastSuccess == null ? this.lastSuccess : lastSuccess(),
    pendingLocalChanges: pendingLocalChanges ?? this.pendingLocalChanges,
    usingBluetooth: usingBluetooth ?? this.usingBluetooth,
    // Only a running sync looks for its host.
    looking: (running ?? this.running) && (looking ?? this.looking),
    requested: requested ?? this.requested,
    issue: issue == null ? this.issue : issue(),
    reidentified: reidentified ?? this.reidentified,
  );
}

/// Runs device sync while the app is in front (ADR 0020 §8): at launch and
/// resume, a few seconds after local edits (at most a minute while editing
/// goes on) or as the app leaves the front, every few minutes for other
/// devices' changes, sooner while a nearby host can't be found, when the
/// network changes, and on request.
/// One sync at a time; a request while one runs is served by one more right
/// after it. Leaving goes through here too, so it never overlaps a sync.
class SyncController extends StateNotifier<SyncStatus> {
  SyncController({
    required SyncStore store,
    required RunSync Function() run,
    required Future<void> Function() leave,
    required Clock clock,
    required Stream<void> localChanges,
    Future<void> Function(LanHostLocation)? prepareHost,
    void Function()? prepareClient,
    Future<bool> Function(SyncLocation)? hasWifi,
    Future<List<String>> Function()? localAddresses,
    SyncHistory? history,
    this.settle = const Duration(seconds: 5),
    this.settleAtMost = const Duration(minutes: 1),
    this.pollEvery = const Duration(minutes: 5),
    this.checkNetworkEvery = const Duration(seconds: 3),
  }) : _store = store,
       _run = run,
       _leave = leave,
       _prepareHost = prepareHost,
       _prepareClient = prepareClient,
       _hasWifi = hasWifi,
       _localAddresses = localAddresses,
       _history = history,
       _clock = clock,
       super(const SyncStatus()) {
    _subscription = localChanges.listen((_) => _changed());
    unawaited(refresh());
  }

  /// How long edits settle before they go out...
  final Duration settle;

  /// ...unless editing goes on: then they go out this long after the first.
  final Duration settleAtMost;

  /// How often to look for other devices' changes.
  final Duration pollEvery;

  /// How soon to look again for a Mac that was not found, before going back
  /// to [pollEvery]. A phone host is open only for a while, so its clients
  /// keep to the first of these.
  static const retryAfter = [
    Duration(seconds: 15),
    Duration(seconds: 30),
    Duration(seconds: 60),
  ];

  /// How often to look whether this device moved to another network or is
  /// back on Wi-Fi. Nothing is sent to find out.
  final Duration checkNetworkEvery;

  final SyncStore _store;
  final RunSync Function() _run;
  final Future<void> Function() _leave;
  final Future<void> Function(LanHostLocation)? _prepareHost;
  final void Function()? _prepareClient;
  final Future<bool> Function(SyncLocation)? _hasWifi;

  /// Reads this device's local addresses (Wi-Fi, its own hotspot), empty
  /// without any; throws when they can't be told. Null where a new address
  /// needs no sync: desktops listen on every interface.
  final Future<List<String>> Function()? _localAddresses;
  final SyncHistory? _history;
  final Clock _clock;
  late final StreamSubscription<void> _subscription;
  void Function()? _cancelSettle;
  DateTime? _firstUnsettled;
  void Function()? _cancelPoll;
  void Function()? _cancelNetworkCheck;
  void Function()? _cancelRemote;
  bool _active = false;
  Future<void>? _current;
  bool _again = false;

  /// Whether a request for the sync after the running one was not `quick`.
  bool _againFull = false;
  bool _leaving = false;

  /// Whether the person asked for a sync since the running ones began.
  bool _requested = false;

  /// How many of [retryAfter] were used since the host could last be found,
  /// or there was a reason to start over.
  int _retries = 0;

  bool _checkingNetwork = false;

  /// The addresses last read, once [_addressKnown], and how many reads since
  /// then found none.
  Set<String> _addresses = const {};
  bool _addressKnown = false;
  int _missingReads = 0;

  /// Reads membership again: after creating, joining or leaving a space.
  Future<void> refresh() async {
    final row = await _store.state();
    if (!mounted) return;
    if (row == null) {
      state = const SyncStatus(loaded: true);
      _cancelTimers();
      return;
    }
    final previous = state.membership;
    final sameDevice =
        previous?.spaceId == row.spaceId && previous?.deviceId == row.deviceId;
    state = state.copyWith(
      lastSuccess: sameDevice
          ? null
          : () => _history?.lastSuccess(row.spaceId, row.deviceId),
      membership: SyncMembership(
        spaceId: row.spaceId,
        deviceId: row.deviceId,
        deviceName: row.deviceName,
        location: SyncLocation.decode(row.location),
      ),
    );
    if (_active) _schedulePoll();
  }

  /// Gives this device a new name (trimmed, at most
  /// [syncDeviceNameMaxLength] characters). It is kept here at once; the
  /// device's record in the space, which other devices list it by, is
  /// rewritten by the sync this starts, or by the next one when the space
  /// cannot be reached now. Throws [ArgumentError] for a blank name and
  /// [StateError] when sync is off.
  Future<void> rename(String name) async {
    final clean = cleanDeviceName(name);
    if (clean == null) throw ArgumentError.value(name, 'name', 'Blank');
    if (state.membership == null) throw StateError('Sync is off');
    await _store.setDeviceName(clean);
    await refresh();
    await syncNow();
  }

  /// The app came to the front (or launched): sync, then keep polling.
  Future<void> resume() {
    _active = true;
    _retries = 0;
    return _sync();
  }

  /// The app went to the back: no more timers until [resume]. Edits that were
  /// still settling go out now, as the app may not run again for hours.
  /// Resolves once no sync runs; null when there is nothing to wait for.
  Future<void>? pause() {
    final unsettled = _cancelSettle != null;
    _active = false;
    _cancelTimers();
    // A phone host stops listening now: its edits wait for its next resume
    // whether or not they are written out.
    final hosting = state.membership?.location is LanHostLocation;
    return unsettled && !hosting ? _sendUnsettled() : _current;
  }

  Future<void> _sendUnsettled() async {
    await _syncIfLocalChanges();
    await _current;
  }

  /// Syncs now because the person asked; resolves once a sync that started
  /// after this call is done.
  Future<void> syncNow() {
    if (!mounted || _leaving) return Future.value();
    _retries = 0;
    _requested = true;
    if (state.running) state = state.copyWith(requested: true);
    return _sync();
  }

  /// A [quick] sync looks for the host on Wi-Fi only.
  Future<void> _sync({bool quick = false}) {
    if (!mounted || _leaving) return Future.value();
    final current = _current;
    if (current != null) {
      _again = true;
      if (!quick) _againFull = true;
      return current;
    }
    return _current = _loop(quick);
  }

  /// Takes this device out of its space (`LeaveSyncSpace`), after one last
  /// sync so edits made here since the previous one reach the others. Leaves
  /// even when that sync fails: a folder that is gone must not trap a device.
  Future<void> leave() async {
    await syncNow();
    _leaving = true;
    try {
      _cancelTimers();
      _cancelRemote?.call();
      _cancelRemote = null;
      await _current;
      await _leave();
      await _persistHistory(() => _history?.clear());
    } finally {
      _leaving = false;
    }
    await refresh();
  }

  Future<void> _loop(bool quick) async {
    try {
      await _once(quick: quick);
      while (_again && mounted && !_leaving) {
        // The app may have left the front since the request, and Bluetooth
        // takes too long there (see [_syncIfLocalChanges]).
        await _once(quick: !_againFull || !_active);
      }
    } finally {
      _requested = false;
      // Before this future completes, so a request arriving next starts a
      // new run instead of joining a finished one.
      _current = null;
    }
  }

  void _usingBluetooth(String hostId) {
    if (!mounted || !state.running || state.usingBluetooth) return;
    final location = state.membership?.location;
    if (location is LanClientLocation && location.hostId == hostId) {
      state = state.copyWith(usingBluetooth: true);
    }
  }

  /// The paired host answered the running sync.
  void hostAnswered(String hostId) {
    if (!mounted || !state.looking) return;
    final location = state.membership?.location;
    if (location is LanClientLocation && location.hostId == hostId) {
      state = state.copyWith(looking: false);
    }
  }

  /// Whether the last sync could not find the host this device is paired
  /// with. Without Bluetooth it wasn't found on Wi-Fi either.
  bool get _hostNotFound =>
      state.membership?.location is LanClientLocation &&
      switch (state.issue) {
        SyncIssue.lanUnavailable ||
        SyncIssue.lanBluetoothPermission ||
        SyncIssue.lanBluetoothOff => true,
        _ => false,
      };

  Future<void> _once({bool quick = false}) async {
    _again = false;
    _againFull = false;
    _cancelSettle?.call();
    _cancelSettle = null;
    _firstUnsettled = null;
    try {
      await refresh();
      if (!mounted || state.membership == null) return;
      state = state.copyWith(
        running: true,
        usingBluetooth: false,
        looking: _hostNotFound,
        requested: _requested,
      );
      final location = state.membership!.location;
      if (location is LanHostLocation) await _prepareHost?.call(location);
      if (location is LanClientLocation) _prepareClient?.call();
      final result = await _run()(wifiOnly: quick);
      if (!mounted) return;
      if (result == null) {
        state = state.copyWith(running: false);
        await refresh();
        return;
      }
      final reidentified = result.identity == IdentityCheck.reidentified;
      if (reidentified) await refresh();
      if (!mounted) return;
      _retries = 0;
      final completed = result.awaitingSnapshot ? null : _clock.now().toUtc();
      final member = state.membership;
      if (completed != null && member != null) {
        await _persistHistory(
          () => _history?.record(member.spaceId, member.deviceId, completed),
        );
      }
      if (!mounted) return;
      state = state.copyWith(
        running: false,
        lastSuccess: completed == null ? null : () => completed,
        issue: () => null,
        pendingLocalChanges: false,
        reidentified: state.reidentified || reidentified,
      );
    } on Object catch (error) {
      if (!mounted) return;
      final issue = issueOf(error);
      // Without Bluetooth, not finding the host is no news, and would hide
      // what Bluetooth needs. Nor is any failure on the way to the back,
      // where the system may cut a sync short: the next resume tries again.
      final known = quick && (issue == SyncIssue.lanUnavailable || !_active);
      state = state.copyWith(running: false, issue: known ? null : () => issue);
      try {
        if (state.membership?.location is LanClientLocation) {
          final pending = await _store.hasLocalChanges();
          if (mounted) state = state.copyWith(pendingLocalChanges: pending);
        }
        await refresh(); // Sync may have been turned off meanwhile.
      } on Object {
        // The issue above stands.
      }
    } finally {
      if (mounted && _active) _schedulePoll();
    }
  }

  Future<void> _persistHistory(Future<void>? Function() save) async {
    try {
      await save();
    } on Object {
      // Preference failures do not change the outcome of a completed sync.
    }
  }

  /// Coalesces writes by Wi-Fi peers, including while the Mac app is open
  /// behind another window. A device's progress records do not trigger it.
  void remoteChanges() {
    if (!mounted ||
        _leaving ||
        state.membership?.location is! LanHostLocation) {
      return;
    }
    _cancelRemote ??= _clock.scheduleAt(
      _clock.now().add(const Duration(seconds: 1)),
      () {
        _cancelRemote = null;
        unawaited(_sync());
      },
    );
  }

  void _changed() {
    if (!_active || _leaving || state.membership == null) return;
    final now = _clock.now();
    final first = _firstUnsettled ??= now;
    final settled = now.add(settle);
    final latest = first.add(settleAtMost);
    _cancelSettle?.call();
    _cancelSettle = _clock.scheduleAt(
      settled.isBefore(latest) ? settled : latest,
      () {
        _cancelSettle = null;
        _firstUnsettled = null;
        unawaited(_syncIfLocalChanges());
      },
    );
  }

  // A sync's own writes notify too; only this device's edits need a run.
  Future<void> _syncIfLocalChanges() async {
    if (!mounted) return;
    final pending = await _store.hasLocalChanges();
    // Bluetooth takes too long for an app on its way to the back.
    if (pending && mounted) await _sync(quick: !_active);
  }

  void _schedulePoll() {
    _cancelPoll?.call();
    final retry = _retryDelay;
    _cancelPoll = state.membership == null
        ? null
        : _clock.scheduleAt(_clock.now().add(retry ?? pollEvery), () {
            _cancelPoll = null;
            // A running sync schedules the next one when it ends.
            if (!_active || _current != null) return;
            if (retry != null) _retries++;
            unawaited(_sync(quick: retry != null));
          });
    _watchNetwork();
  }

  /// How long until the next quick look for the host, or null when the
  /// regular poll is next.
  Duration? get _retryDelay => switch (state.membership?.location) {
    LanHostLocation(:final hostId)
        when isPhoneLanHost(hostId) &&
            state.issue == SyncIssue.lanUnavailable =>
      retryAfter.first,
    LanClientLocation(:final hostId) when _hostNotFound =>
      isPhoneLanHost(hostId)
          ? retryAfter.first
          : retryAfter.elementAtOrNull(_retries),
    _ => null,
  };

  /// Where this device syncs, when that depends on its local network.
  SyncLocation? get _nearby => switch (state.membership?.location) {
    final LanHostLocation location => location,
    final LanClientLocation location => location,
    _ => null,
  };

  void _watchNetwork() {
    if (_checkingNetwork || _cancelNetworkCheck != null) return;
    // Read the first address before the sync uses it, so that any later one
    // is noticed.
    if (_localAddresses != null && !_addressKnown) {
      unawaited(_checkNetwork());
    } else {
      _scheduleNetworkCheck();
    }
  }

  void _scheduleNetworkCheck() {
    if (_nearby == null) return;
    if (_localAddresses == null && !_awaitingWifi) return;
    _cancelNetworkCheck = _clock.scheduleAt(
      _clock.now().add(checkNetworkEvery),
      () {
        _cancelNetworkCheck = null;
        unawaited(_checkNetwork());
      },
    );
  }

  bool get _awaitingWifi =>
      _hasWifi != null && state.issue == SyncIssue.lanNoWifi;

  Future<void> _checkNetwork() async {
    final location = _nearby;
    if (location == null) return;
    final awaitingWifi = _awaitingWifi;
    _checkingNetwork = true;
    var addresses = const <String>[];
    var connected = false;
    var known = false;
    try {
      addresses = await _localAddresses?.call() ?? const [];
      connected = awaitingWifi && await _hasWifi!(location);
      known = true;
    } on Object {
      // Not known is not changed.
    } finally {
      _checkingNetwork = false;
    }
    if (!mounted || !_active || _leaving) return;
    if (known) {
      final moved = _addressChanged(addresses.toSet());
      // A sync that is running finds out by itself whether there is Wi-Fi.
      if (moved || connected && _awaitingWifi && _current == null) {
        _retries = 0;
        unawaited(_sync());
      }
    }
    _scheduleNetworkCheck();
  }

  /// Takes in the [addresses] just read. Whether they call for a sync: one
  /// came or went (a phone host on Wi-Fi turned its hotspot on or off), they
  /// are back after none, or a host lost them all and must say so.
  bool _addressChanged(Set<String> addresses) {
    if (_localAddresses == null) return false;
    final known = _addressKnown;
    _addressKnown = true;
    if (addresses.isEmpty) {
      // Two in a row: a brief drop is not worth a word.
      return ++_missingReads == 2 &&
          state.membership?.location is LanHostLocation &&
          state.issue != SyncIssue.lanNoWifi;
    }
    final changed =
        known && (!setEquals(addresses, _addresses) || _missingReads > 0);
    _addresses = addresses;
    _missingReads = 0;
    return changed;
  }

  void _cancelTimers() {
    _cancelSettle?.call();
    _cancelPoll?.call();
    _cancelNetworkCheck?.call();
    _cancelSettle = _cancelPoll = _cancelNetworkCheck = null;
    _firstUnsettled = null;
    _addressKnown = false;
    _missingReads = 0;
  }

  @override
  void dispose() {
    _cancelTimers();
    _cancelRemote?.call();
    unawaited(_subscription.cancel());
    super.dispose();
  }
}

SyncIssue issueOf(Object error) => switch (error) {
  SyncLocationUnavailable() => SyncIssue.locationUnavailable,
  MissingSyncKey() => SyncIssue.missingKey,
  WrongSyncKey() || DifferentSyncSpace() => SyncIssue.differentSpace,
  NewerSyncFormat() => SyncIssue.newerFormat,
  DamagedSyncFile() => SyncIssue.damagedFile,
  LanHostUnavailable() => SyncIssue.lanUnavailable,
  LanBluetoothPermission() => SyncIssue.lanBluetoothPermission,
  LanBluetoothOff() => SyncIssue.lanBluetoothOff,
  LanIdentityMismatch() => SyncIssue.lanIdentityMismatch,
  LanAccessRevoked() => SyncIssue.lanAccessRevoked,
  LanPermissionDenied(blocked: false) => SyncIssue.lanPermission,
  LanPermissionDenied(blocked: true) => SyncIssue.lanPermissionBlocked,
  LanNoWifi() => SyncIssue.lanNoWifi,
  LanWrongCode() => SyncIssue.lanWrongCode,
  _ => SyncIssue.failed,
};

/// Built once for the app: the lifecycle hooks in `main` hold it, and its
/// timers must survive settings changes. So it reads its collaborators
/// rather than watching them, and resolves the sync use case per run (it
/// changes with reminder settings).
final syncControllerProvider =
    StateNotifierProvider<SyncController, SyncStatus>((ref) {
      final db = ref.read(databaseProvider);
      final synced = SyncSchema.of(db).tables.keys.toSet();
      StreamSubscription<void>? remoteChanges;
      StreamSubscription<String>? bluetooth;
      StreamSubscription<String>? answers;
      ref.onDispose(() {
        unawaited(remoteChanges?.cancel());
        unawaited(bluetooth?.cancel());
        unawaited(answers?.cancel());
      });
      late final SyncController controller;
      controller = SyncController(
        store: ref.read(syncStoreProvider),
        run: () => ref.read(runSyncProvider),
        leave: () => ref.read(leaveSyncSpaceProvider)(),
        clock: ref.read(clockProvider),
        history: ref.read(syncHistoryProvider),
        prepareHost: (location) async {
          final host = ref.read(lanSyncHostProvider);
          remoteChanges ??= host.remoteChanges.listen(
            (_) => controller.remoteChanges(),
          );
          await host.prepare(location);
        },
        prepareClient: () {
          final locations = ref.read(lanSyncLocationsProvider);
          bluetooth ??= locations.bluetoothUsed.listen(
            controller._usingBluetooth,
          );
          answers ??= locations.hostAnswered.listen(controller.hostAnswered);
        },
        hasWifi: (location) =>
            ref.read(lanSyncLocationsProvider).hasWifi(location),
        localAddresses: isPhonePlatform
            ? () => ref.read(lanSyncLocationsProvider).readLocalAddresses()
            : null,
        localChanges: db
            .tableUpdates(
              TableUpdateQuery.onAllTables([
                for (final table in db.allTables)
                  if (synced.contains(table.actualTableName)) table,
              ]),
            )
            .map((_) {}),
      );
      return controller;
    });
