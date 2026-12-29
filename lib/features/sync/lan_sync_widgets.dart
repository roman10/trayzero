import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/sync/lan_sync.dart';
import '../../application/sync/merge_join_reports.dart';
import '../../application/sync/safety_backup.dart';
import '../../core/platform_capabilities.dart';
import '../../core/system_settings.dart';
import '../../domain/sync/sync_problem.dart';
import '../../domain/sync/lan_pairing_code.dart';
import '../../domain/sync/sync_traffic.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/desktop_menu.dart';
import '../common/localized_dates.dart';
import '../settings/settings_tiles.dart';
import 'package:intl/intl.dart';
import 'merge_join_summary.dart';
import 'sync_key_qr.dart';
import 'sync_key_scan_screen.dart';

LanPairingCode? _parseCode(String? qr) {
  try {
    return qr == null ? null : LanPairingCode.parse(qr);
  } on FormatException {
    return null;
  }
}

bool _isBluetoothOnly(String qr) {
  final code = _parseCode(qr);
  return code != null && code.endpoint == null;
}

/// What keeps this device from hosting, for the person who tried to.
String lanHostProblemText(AppLocalizations l10n, LanWifiProblem problem) =>
    switch (problem) {
      LanPermissionDenied(blocked: false) => l10n.syncLanAccessHostHelp,
      LanPermissionDenied(blocked: true) => l10n.syncLanAccessBlockedHelp,
      LanNoWifi() => l10n.syncLanNoWifiHostStartHelp,
    };

/// Goes on with what local network access or Wi-Fi stopped once the person
/// comes back to the app, from system settings most often, and access is
/// there now. Reads access without asking.
mixin LanSettingsReturn<T extends StatefulWidget> on State<T> {
  late final AppLifecycleListener _settingsReturn;

  /// Whether a problem settings can put right is on show, with nothing
  /// running.
  bool get waitsForLanSettings;

  /// Local network access as it is now, without asking.
  Future<LanAccess?> readLanAccess();

  /// Tries again what failed.
  Future<void> retryAfterLanSettings();

  @override
  void initState() {
    super.initState();
    _settingsReturn = AppLifecycleListener(
      onResume: () => unawaited(_returned()),
    );
  }

  @override
  void dispose() {
    _settingsReturn.dispose();
    super.dispose();
  }

  Future<void> _returned() async {
    if (!waitsForLanSettings) return;
    if (await readLanAccess() != LanAccess.granted) return;
    if (mounted && waitsForLanSettings) await retryAfterLanSettings();
  }
}

bool get canHostLanBluetooth =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.macOS;

bool get isLinuxLanHost =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.linux;

bool get canHostLanSync =>
    isPhonePlatform || canHostLanBluetooth || isLinuxLanHost;

/// Why this computer can't host, when nothing more is known.
String lanComputerHostUnavailable(AppLocalizations l10n) => isLinuxLanHost
    ? l10n.syncLanLinuxHostUnavailable
    : l10n.syncLanHostUnavailable;

typedef LanSyncScanner = Future<String?> Function(BuildContext);

final lanSyncScannerProvider = Provider<LanSyncScanner?>(
  (ref) => isPhonePlatform
      ? (context) => Navigator.of(context).push<String>(
          MaterialPageRoute(
            fullscreenDialog: true,
            builder: (_) => const LanSyncScanScreen(),
          ),
        )
      : null,
);

/// A separate code format from the sync key used for shared folders.
class LanSyncScanScreen extends ConsumerWidget {
  const LanSyncScanScreen({super.key, this.viewBuilder});

  final ScanViewBuilder? viewBuilder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return SyncQrScanScreen<String>(
      parse: (text) => LanPairingCode.fromQr(text).encode(),
      title: l10n.syncLanScanQr,
      hint: l10n.syncLanNearbyScanHint,
      invalidCode: l10n.syncLanScanInvalid,
      cameraDenied: l10n.syncLanCameraDenied,
      cameraUnavailable: l10n.syncLanCameraUnavailable,
      closeLabel: l10n.cancel,
      openCameraSettings: () async =>
          ref.read(systemSettingsProvider).openAppSettings(),
      settingsLabel: l10n.syncLanOpenSettings,
      retryLabel: l10n.retry,
      viewBuilder: viewBuilder,
    );
  }
}

/// What joining with Merge did here, for the finished dialog (ADR 0020 §9).
typedef LanJoinOutcome = ({JoinCounts? counts, BackupPlace? backup});

/// [backUp] saves this device's data before each try, before anything is
/// sent to the host, so a backup not saved leaves the code usable. [join]
/// then pairs and runs the first sync; it returns whether that sync
/// finished without an issue, so the dialog can show what it moved.
/// [traffic] reads what the sync has moved so far, and [outcome] what it
/// did to this device's items and where the backup went. [backupNote] says,
/// before anything happens, where the backup made first will go; null when
/// this device has nothing to back up. [awayNote] follows the Merge help
/// when this device keeps changes made since it left a space. [access]
/// reads whether the system will ask about the local network, without
/// asking.
Future<bool> showLanJoin(
  BuildContext context, {
  required Future<bool> Function(VoidCallback onPaired) join,
  Future<void> Function()? backUp,
  String? invitation,
  String? backupNote,
  String? awayNote,
  SyncTraffic Function()? traffic,
  LanJoinOutcome Function()? outcome,
  Future<LanAccess> Function()? access,
  Future<LanBluetoothState> Function()? allowBluetooth,
  VoidCallback? openSettings,
  VoidCallback? openWifiSettings,
}) async =>
    await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _LanJoinDialog(
        join: join,
        backUp: backUp,
        invitation: invitation,
        backupNote: backupNote,
        awayNote: awayNote,
        traffic: traffic,
        outcome: outcome,
        access: access,
        allowBluetooth: allowBluetooth,
        openSettings: openSettings,
        openWifiSettings: openWifiSettings,
      ),
    ) ??
    false;

class _LanJoinDialog extends StatefulWidget {
  const _LanJoinDialog({
    required this.join,
    required this.invitation,
    this.backUp,
    this.backupNote,
    this.awayNote,
    this.traffic,
    this.outcome,
    this.access,
    this.allowBluetooth,
    this.openSettings,
    this.openWifiSettings,
  });

  final Future<bool> Function(VoidCallback onPaired) join;
  final Future<void> Function()? backUp;
  final String? invitation;
  final String? backupNote;
  final String? awayNote;
  final SyncTraffic Function()? traffic;
  final LanJoinOutcome Function()? outcome;
  final Future<LanAccess> Function()? access;
  final Future<LanBluetoothState> Function()? allowBluetooth;
  final VoidCallback? openSettings;
  final VoidCallback? openWifiSettings;

  @override
  State<_LanJoinDialog> createState() => _LanJoinDialogState();
}

class _LanJoinDialogState extends State<_LanJoinDialog> with LanSettingsReturn {
  bool _busy = false;

  /// Saving the backup, before anything is sent to the host.
  bool _backingUp = false;
  bool _paired = false;
  bool _askedForBluetooth = false;

  /// Whether pairing will make the system ask about the local network.
  bool _willAsk = false;
  Object? _error;

  /// Rebuilds once a second during the first sync, for its counts and the
  /// stall hint.
  Timer? _ticker;

  /// What the first sync moved and how long it took, once it finished.
  ({SyncTraffic traffic, Duration took})? _finished;

  /// What it did to this device's items, and where the backup went.
  LanJoinOutcome? _outcome;

  @override
  void initState() {
    super.initState();
    unawaited(readLanAccess());
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Future<LanAccess?> readLanAccess() async {
    final invitation = widget.invitation;
    if (invitation == null || _isBluetoothOnly(invitation)) return null;
    final access = await widget.access?.call();
    if (mounted) setState(() => _willAsk = access == LanAccess.denied);
    return access;
  }

  /// Back from system settings, the same invitation goes on.
  @override
  bool get waitsForLanSettings => !_busy && _error is LanWifiProblem;

  @override
  Future<void> retryAfterLanSettings() => _join();

  void _onPaired() {
    if (!mounted) return;
    setState(() => _paired = true);
    if (widget.traffic != null) {
      _ticker ??= Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() {});
      });
    }
  }

  Future<void> _join({bool allow = false}) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _paired = false;
    });
    try {
      if (allow) {
        _askedForBluetooth = true;
        final state = await widget.allowBluetooth?.call();
        if (state == LanBluetoothState.permission) {
          throw const LanBluetoothPermission();
        }
        if (state == LanBluetoothState.off) throw const LanBluetoothOff();
      }
      if (widget.backUp case final backUp?) {
        setState(() => _backingUp = true);
        try {
          await backUp();
        } finally {
          if (mounted) setState(() => _backingUp = false);
        }
      }
      final synced = await widget.join(_onPaired);
      _ticker?.cancel();
      _ticker = null;
      if (!mounted) return;
      final traffic = widget.traffic?.call();
      if (synced && traffic != null) {
        // Stays open on what was moved; the person closes it.
        setState(() {
          _busy = false;
          _finished = (
            traffic: traffic,
            took: DateTime.now().difference(traffic.startedAt),
          );
          _outcome = widget.outcome?.call();
        });
      } else {
        Navigator.of(context).pop(false);
      }
    } on Object catch (error) {
      _ticker?.cancel();
      _ticker = null;
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final expired = _error is LanPairingExpired;
    final needsUpdate = _error is NewerSyncFormat;
    // The backup made before joining was not saved, or the data changed
    // while it was made: nothing reached the host and the code is still
    // unused, so trying again backs up again. Data that changed after the
    // device paired spent the code; that needs a new one.
    final backupFailed = switch (_error) {
      BackupNotSaved() || LocalDataChanged() => !_paired,
      _ => false,
    };
    final permission = _error is LanBluetoothPermission;
    final bluetoothOff = _error is LanBluetoothOff;
    final wifiProblem = switch (_error) {
      final LanWifiProblem problem when !_paired => problem,
      _ => null,
    };
    final code = _parseCode(widget.invitation);
    final accessHint = code != null && isMacLanHost(code.hostId)
        ? l10n.syncLanAccessHintMac
        : l10n.syncLanAccessHintDevice;
    final finished = _finished;
    if (finished != null) return _finishedDialog(l10n, finished);
    final traffic = _busy && _paired ? widget.traffic?.call() : null;
    // Only said for a device that has something to back up; for one
    // without, this step passes too quickly to read.
    final backupNote = widget.backupNote;
    final savingBackup = _busy && _backingUp && backupNote != null;
    final title = savingBackup
        ? l10n.syncLanSavingBackup
        : _busy
        ? (_paired ? l10n.syncLanFirstSync : l10n.syncLanNearbyConnecting)
        : expired
        ? l10n.syncLanCodeExpired
        : wifiProblem is LanPermissionDenied
        ? l10n.syncLanAccessTitleAny
        : wifiProblem is LanNoWifi
        ? l10n.syncLanNoWifiTitle
        : _error != null && !backupFailed
        ? l10n.syncLanNearbyPairIssue
        : l10n.syncLanJoinTitle;
    final message = savingBackup
        ? backupNote
        : _busy
        ? (_paired
              ? l10n.syncLanNearbyFirstSyncHelp
              : l10n.syncLanNearbyConnectHelp)
        : expired
        ? l10n.syncLanNearbyExpiredHelp
        : needsUpdate
        ? l10n.syncNewerFormat
        : wifiProblem != null
        ? switch (wifiProblem) {
            LanPermissionDenied(blocked: false) => accessHint,
            LanPermissionDenied(blocked: true) => l10n.syncLanAccessBlockedHelp,
            LanNoWifi() => l10n.syncLanNoWifiPairHelp,
          }
        : permission
        ? l10n.syncBluetoothPermissionHelp
        : bluetoothOff
        ? l10n.syncBluetoothOffHelp
        : _error is LanIdentityMismatch
        ? l10n.syncBluetoothIdentityMismatch
        : _error is BackupNotSaved
        ? l10n.syncReplaceNoBackup
        : _error is LocalDataChanged
        ? l10n.syncReplaceChanged
        : _error != null
        ? l10n.syncLanNearbyJoinFailed
        : widget.awayNote == null
        ? l10n.syncLanMergeHelp
        : '${l10n.syncLanMergeHelp}\n${widget.awayNote}';
    return PopScope(
      canPop: !_busy,
      child: AlertDialog(
        scrollable: true,
        title: Semantics(liveRegion: true, child: Text(title)),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message),
            if (widget.backupNote case final note?
                when !_busy && _error == null) ...[
              const SizedBox(height: 12),
              Text(note),
            ],
            if (_willAsk && !_busy && _error == null) ...[
              const SizedBox(height: 12),
              Text(accessHint),
            ],
            if (traffic != null)
              SyncTrafficSteps(
                traffic: traffic,
                order: SyncTrafficSteps.joinerOrder,
              )
            else if (_busy) ...[
              const SizedBox(height: 16),
              const LinearProgressIndicator(),
            ],
          ],
        ),
        actions: [
          if (!_busy)
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.cancel),
            ),
          if (!_busy &&
              !_paired &&
              permission &&
              widget.invitation != null &&
              !_isBluetoothOnly(widget.invitation!))
            TextButton(onPressed: _join, child: Text(l10n.syncLanRetryWifi)),
          if (!_busy &&
              permission &&
              _askedForBluetooth &&
              widget.openSettings != null)
            TextButton(
              onPressed: widget.openSettings,
              child: Text(l10n.syncLanOpenSettings),
            ),
          if (!_busy &&
              wifiProblem is LanNoWifi &&
              widget.openWifiSettings != null)
            TextButton(onPressed: _join, child: Text(l10n.syncLanTryAgain)),
          if (!_busy && !needsUpdate)
            FilledButton(
              onPressed: switch (_error) {
                LanPermissionDenied(blocked: true) when wifiProblem != null =>
                  widget.openSettings,
                LanNoWifi() when wifiProblem != null =>
                  widget.openWifiSettings ?? _join,
                LanBluetoothPermission() when widget.allowBluetooth != null =>
                  () => _join(allow: true),
                _ when wifiProblem != null || bluetoothOff => _join,
                _ when backupFailed => _join,
                null => _join,
                _ => () => Navigator.of(context).pop(true),
              },
              child: Text(switch (_error) {
                LanPermissionDenied(:final blocked) when wifiProblem != null =>
                  blocked ? l10n.syncLanOpenSettings : l10n.syncLanAllowAccess,
                LanNoWifi() when wifiProblem != null =>
                  widget.openWifiSettings == null
                      ? l10n.syncLanTryAgain
                      : l10n.syncLanOpenWifiSettings,
                LanBluetoothPermission() when widget.allowBluetooth != null =>
                  l10n.syncLanAllowAccess,
                LanBluetoothOff() => l10n.retry,
                _ when backupFailed => l10n.syncLanTryAgain,
                null => l10n.syncLanPairAndSync,
                _ => l10n.syncLanScanAgain,
              }),
            ),
        ],
      ),
    );
  }

  Widget _finishedDialog(
    AppLocalizations l10n,
    ({SyncTraffic traffic, Duration took}) finished,
  ) => AlertDialog(
    scrollable: true,
    title: Semantics(liveRegion: true, child: Text(l10n.syncProgressDoneTitle)),
    content: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        SyncTrafficSteps(
          traffic: finished.traffic,
          order: SyncTrafficSteps.joinerOrder,
          took: finished.took,
        ),
        MergeJoinSummary(counts: _outcome?.counts, backup: _outcome?.backup),
      ],
    ),
    actions: [
      FilledButton(
        onPressed: () => Navigator.of(context).pop(false),
        child: Text(l10n.done),
      ),
    ],
  );
}

/// The steps of a nearby first sync with what each has moved so far: the
/// devices found each other, then list updates and attachment files went
/// each way. Neither device knows the totals in advance, so the counts grow
/// instead of filling a bar. A step is current from its first file until a
/// later one starts; the last runs until the sync finishes ([took] given).
class SyncTrafficSteps extends StatelessWidget {
  const SyncTrafficSteps({
    super.key,
    required this.traffic,
    required this.order,
    this.took,
    this.now,
  });

  /// The device that runs the sync reads the other's updates first, moves
  /// attachments, then sends its own.
  static const joinerOrder = [
    SyncTrafficKind.received,
    SyncTrafficKind.files,
    SyncTrafficKind.sent,
  ];

  /// The hosting device serves those same requests, so it sees the mirror.
  static const hostOrder = [
    SyncTrafficKind.sent,
    SyncTrafficKind.files,
    SyncTrafficKind.received,
  ];

  final SyncTraffic traffic;
  final List<SyncTrafficKind> order;

  /// How long the finished sync took; null while it runs.
  final Duration? took;

  /// For tests: the time the stall hint is measured against.
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final finished = took != null;
    var current = 0;
    for (var i = 0; i < order.length; i++) {
      if (traffic.count(order[i]) > 0) current = i;
    }
    if (finished) current = order.length;
    final stalled = !finished && traffic.stalled(now ?? DateTime.now());
    String label(SyncTrafficKind kind) => switch (kind) {
      SyncTrafficKind.sent => l10n.syncProgressSending,
      SyncTrafficKind.received => l10n.syncProgressReceiving,
      SyncTrafficKind.files => l10n.syncProgressFiles,
    };
    String? count(SyncTrafficKind kind) {
      final n = traffic.count(kind);
      if (n == 0) return null;
      return kind == SyncTrafficKind.files
          ? l10n.syncProgressFileCount(n)
          : l10n.syncProgressUpdates(n);
    }

    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          _StepRow(label: l10n.syncProgressConnected, state: _StepState.done),
          for (var i = 0; i < order.length; i++)
            _StepRow(
              label: label(order[i]),
              count: count(order[i]),
              state: i < current
                  ? _StepState.done
                  : i == current
                  ? _StepState.current
                  : _StepState.pending,
            ),
          if (took case final took?) ...[
            const SizedBox(height: 8),
            Text(
              l10n.syncProgressTook(_elapsed(took)),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          if (stalled) ...[
            const SizedBox(height: 12),
            Semantics(
              liveRegion: true,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 20,
                    color: theme.colorScheme.tertiary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(l10n.syncProgressStalled)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

enum _StepState { done, current, pending }

class _StepRow extends StatelessWidget {
  const _StepRow({required this.label, required this.state, this.count});

  final String label;
  final String? count;
  final _StepState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final leading = switch (state) {
      _StepState.done => Icon(
        Icons.check_circle,
        size: 20,
        color: theme.colorScheme.primary,
      ),
      _StepState.current => const SizedBox.square(
        dimension: 16,
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
      _StepState.pending => Icon(
        Icons.radio_button_unchecked,
        size: 20,
        color: muted,
      ),
    };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          SizedBox.square(dimension: 20, child: Center(child: leading)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: state == _StepState.pending ? muted : null,
                fontWeight: state == _StepState.current
                    ? FontWeight.w600
                    : null,
              ),
            ),
          ),
          if (count case final count?) ...[
            const SizedBox(width: 12),
            Text(
              count,
              style: theme.textTheme.bodySmall?.copyWith(
                color: muted,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

String _elapsed(Duration d) {
  final seconds = d.inSeconds < 0 ? 0 : d.inSeconds;
  return '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
}

Future<void> showLanPairingCode(
  BuildContext context, {
  required String code,
  required Future<String> Function() refreshCode,
  required Future<LanInvitationStatus> Function(String) status,
  required Future<void> Function(String) cancelCode,
}) async {
  var activeCode = code;
  var closed = false;
  try {
    await showDialog<void>(
      context: context,
      useRootNavigator: !isDesktop,
      builder: (_) => _PairingCodeDialog(
        code: code,
        refreshCode: () async {
          final refreshed = await refreshCode();
          // A refresh can finish after the dialog was dismissed.
          if (closed) {
            await cancelCode(refreshed);
          } else {
            activeCode = refreshed;
          }
          return refreshed;
        },
        status: status,
      ),
    );
  } finally {
    closed = true;
    await cancelCode(activeCode);
  }
}

class _PairingCodeDialog extends StatefulWidget {
  const _PairingCodeDialog({
    required this.code,
    required this.refreshCode,
    required this.status,
  });

  final String code;
  final Future<String> Function() refreshCode;
  final Future<LanInvitationStatus> Function(String) status;

  @override
  State<_PairingCodeDialog> createState() => _PairingCodeDialogState();
}

class _PairingCodeDialogState extends State<_PairingCodeDialog> {
  late String _code = widget.code;
  late final Timer _timer;
  LanInvitationStatus? _status;
  bool _refreshing = false;
  bool _checking = false;
  bool _failed = false;

  /// Why a new code couldn't be made, when the cause is known.
  LanWifiProblem? _problem;
  bool _legacyQr = false;

  @override
  void initState() {
    super.initState();
    unawaited(_check());
    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => unawaited(_check()),
    );
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  Future<void> _check() async {
    if (_checking || _refreshing || _status?.peer?.lastCompletedAt != null) {
      return;
    }
    final code = _code;
    _checking = true;
    try {
      final status = await widget.status(code);
      if (mounted && code == _code && !_refreshing) {
        final endedEarly = _endedEarly(_status, status);
        setState(() {
          _status = status;
          _failed = false;
        });
        // A phone host that joined or left a network (turned its hotspot on)
        // ends the code, which lists its old addresses. Show the new one
        // rather than "expired".
        if (endedEarly && _autoRefreshed != code) {
          _autoRefreshed = code;
          unawaited(_refresh());
        }
      }
    } on Object {
      if (mounted && code == _code && !_refreshing) {
        setState(() => _failed = true);
      }
    } finally {
      _checking = false;
    }
  }

  /// The code that was last replaced without a tap, so a host that can't
  /// make a new one isn't asked again and again.
  String? _autoRefreshed;

  static bool _endedEarly(
    LanInvitationStatus? before,
    LanInvitationStatus now,
  ) {
    final expiresAt = before?.expiresAt;
    return expiresAt != null &&
        now.expiresAt == null &&
        now.peer == null &&
        DateTime.now().isBefore(expiresAt.subtract(const Duration(seconds: 1)));
  }

  Future<void> _refresh() async {
    if (_refreshing) return;
    setState(() {
      _refreshing = true;
      _failed = false;
      _problem = null;
    });
    try {
      final code = await widget.refreshCode();
      if (mounted) {
        setState(() {
          _code = code;
          _status = null;
        });
      }
    } on Object catch (error) {
      if (mounted) {
        setState(() {
          _failed = true;
          _problem = error is LanWifiProblem ? error : null;
        });
      }
    } finally {
      if (mounted) setState(() => _refreshing = false);
    }
    if (mounted && !_failed) unawaited(_check());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final peer = _status?.peer;
    final expiresAt = _status?.expiresAt;
    final remaining = expiresAt?.difference(DateTime.now());
    final expired =
        _status != null &&
        peer == null &&
        (remaining == null || remaining <= Duration.zero);
    final done = peer?.lastCompletedAt != null;
    final bluetoothOnly = _isBluetoothOnly(_code);
    final phoneHost = isPhoneLanHost(LanPairingCode.parse(_code).hostId);
    final showLegacyQr = _legacyQr && !bluetoothOnly && !phoneHost;
    final title = done
        ? l10n.syncLanPeerSynced(peer!.name)
        : peer != null
        ? l10n.syncLanPeerPaired(peer.name)
        : expired
        ? l10n.syncLanCodeExpired
        : l10n.syncLanScanWithDevice;
    return AlertDialog(
      title: Semantics(liveRegion: true, child: Text(title)),
      scrollable: true,
      content: SizedBox(
        width: 330,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (peer == null && !expired) ...[
              Text(
                phoneHost
                    ? l10n.syncLanPhoneQrHint
                    : showLegacyQr
                    ? l10n.syncLanQrLegacyHint
                    : l10n.syncLanMacQrHint,
              ),
              if (bluetoothOnly) Text(l10n.syncBluetoothQrHelp),
              const SizedBox(height: 16),
              if (_refreshing || _status == null && !_failed)
                const Center(child: CircularProgressIndicator())
              else if (!_failed)
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: SyncQr(
                    showLegacyQr
                        ? _code
                        : LanPairingCode.appLink(_code).toString(),
                    label: l10n.syncLanQrLabel,
                    size: 260,
                  ),
                ),
              if (remaining != null && !_refreshing && !_failed) ...[
                const SizedBox(height: 8),
                Text(
                  l10n.syncLanCodeCountdown(_countdown(remaining)),
                  textAlign: TextAlign.center,
                ),
                if (!bluetoothOnly && !phoneHost)
                  CheckboxListTile(
                    dense: isDesktop,
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.syncLanQrLegacy),
                    value: showLegacyQr,
                    onChanged: (value) =>
                        setState(() => _legacyQr = value ?? false),
                  ),
              ],
            ] else if (expired)
              Text(l10n.syncLanHostExpiredHelp)
            else if (done) ...[
              Text(l10n.syncLanPairMoreHelp),
              if (_status?.traffic case final traffic?)
                SyncTrafficSteps(
                  traffic: traffic,
                  order: SyncTrafficSteps.hostOrder,
                  took: peer!.lastCompletedAt!.difference(traffic.startedAt),
                ),
            ] else ...[
              Text(l10n.syncLanNearbyFirstSyncHelp),
              if (_status?.traffic case final traffic?)
                SyncTrafficSteps(
                  traffic: traffic,
                  order: SyncTrafficSteps.hostOrder,
                )
              else ...[
                const SizedBox(height: 12),
                const LinearProgressIndicator(),
              ],
            ],
            if (_failed) ...[
              const SizedBox(height: 12),
              Text(switch (_problem) {
                final problem? => lanHostProblemText(l10n, problem),
                _ when phoneHost => l10n.syncLanPhoneHostUnavailable,
                _ => lanComputerHostUnavailable(l10n),
              }),
            ],
          ],
        ),
      ),
      actions: [
        if (peer == null)
          TextButton(
            onPressed: _refreshing ? null : _refresh,
            child: Text(l10n.syncLanNewCode),
          ),
        if (done)
          TextButton(
            onPressed: _refreshing ? null : _refresh,
            child: Text(l10n.syncLanAddDevice),
          ),
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            done
                ? l10n.done
                : MaterialLocalizations.of(context).closeButtonLabel,
          ),
        ),
      ],
    );
  }
}

String _countdown(Duration remaining) {
  final seconds = (remaining.inMilliseconds + 999) ~/ 1000;
  return '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
}

/// Lists paired phones by their authorized credentials. The sync
/// space's device records can still include a phone after access is removed.
class LanSyncPeerList extends ConsumerStatefulWidget {
  const LanSyncPeerList({
    super.key,
    required this.revision,
    required this.enabled,
    required this.onRemove,
    required this.onAdd,
  });

  final Object revision;
  final bool enabled;
  final Future<void> Function(LanSyncPeer) onRemove;
  final VoidCallback onAdd;

  @override
  ConsumerState<LanSyncPeerList> createState() => _LanSyncPeerListState();
}

class _LanSyncPeerListState extends ConsumerState<LanSyncPeerList> {
  late Future<List<LanSyncPeer>> _peers = ref.read(lanSyncProvider).peers();
  late final Timer _poll;

  @override
  void initState() {
    super.initState();
    _poll = Timer.periodic(const Duration(seconds: 5), (_) => _reload());
  }

  void _reload() {
    if (!mounted ||
        !widget.enabled ||
        ModalRoute.of(context)?.isCurrent == false) {
      return;
    }
    // A block body: an arrow would hand setState the Future it assigns.
    setState(() {
      _peers = ref.read(lanSyncProvider).peers();
    });
  }

  @override
  void dispose() {
    _poll.cancel();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant LanSyncPeerList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.revision != oldWidget.revision) {
      _peers = ref.read(lanSyncProvider).peers();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SettingsGroup(
      label: l10n.syncDevices,
      children: [
        SettingsRow(
          icon: Icons.add_link,
          title: l10n.syncLanAddDevice,
          onTap: widget.enabled ? widget.onAdd : null,
        ),
        FutureBuilder<List<LanSyncPeer>>(
          future: _peers,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return SettingsRow(
                icon: Icons.error_outline,
                title: l10n.syncActionFailed,
                chevron: false,
              );
            }
            final peers = snapshot.data;
            if (peers == null) {
              return const LinearProgressIndicator();
            }
            if (peers.isEmpty) {
              return SettingsRow(
                icon: Icons.devices_other_outlined,
                title: l10n.syncLanNoPeers,
                chevron: false,
              );
            }
            return Column(
              children: [
                for (final peer in peers)
                  SettingsRow(
                    key: ValueKey(peer.id),
                    icon: Icons.smartphone_outlined,
                    title: peer.name,
                    subtitle: switch (peer.lastCompletedAt) {
                      final time? => l10n.syncLastSynced(
                        dayWithTime(
                          DateFormat.yMMMd(l10n.dateLocaleName),
                          use24h: use24HourOf(context),
                        ).format(time.toLocal()),
                      ),
                      null => l10n.syncLanNoPeerReport,
                    },
                    chevron: false,
                    trailing: PopupMenuButton<bool>(
                      enabled: widget.enabled,
                      tooltip: l10n.syncLanManagePeer(peer.name),
                      onSelected: (_) => widget.onRemove(peer),
                      itemBuilder: (_) => [
                        AppMenuItem<bool>(
                          value: true,
                          child: Text(l10n.syncLanRemove(peer.name)),
                        ),
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}
