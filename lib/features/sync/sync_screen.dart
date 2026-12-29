import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../application/sync/lan_sync.dart';
import '../../application/sync/list_sync_devices.dart';
import '../../application/sync/sync_controller.dart';
import '../../application/sync/sync_providers.dart';
import '../../application/updates/update_controller.dart';
import '../../core/platform_capabilities.dart';
import '../../core/sync_location.dart';
import '../../core/system_settings.dart';
import '../../domain/sync/device_name.dart';
import '../../domain/sync/lan_pairing_code.dart';
import '../../domain/sync/pairing.dart';
import '../../domain/sync/sync_problem.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/desktop_readable_width.dart';
import '../common/localized_dates.dart';
import '../common/update_notice.dart';
import '../settings/settings_tiles.dart';
import '../shell/desktop_toolbar.dart' show ShellAppBar;
import 'lan_sync_widgets.dart';
import 'sync_approval_screen.dart';
import 'sync_key_sheet.dart';
import 'sync_setup.dart';

/// Device sync settings (ADR 0020 §10): set up or join, then status,
/// devices, requests to join, the key, and leaving.
class SyncScreen extends ConsumerStatefulWidget {
  const SyncScreen({super.key, this.invitation});

  final LanPairingCode? invitation;

  @override
  ConsumerState<SyncScreen> createState() => _SyncScreenState();
}

class _SyncScreenState extends ConsumerState<SyncScreen> {
  /// The pairing link this screen was opened with, until setup takes it. Setup
  /// is built again after leaving a space, when the link is long used.
  late LanPairingCode? _invitation = widget.invitation;

  @override
  void didUpdateWidget(SyncScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A newer link opened over this screen.
    if (!identical(widget.invitation, oldWidget.invitation)) {
      _invitation = widget.invitation;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final status = ref.watch(syncControllerProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.syncTitle)).inShell(context),
      body: DesktopReadableWidth(
        child: !status.loaded
            ? const Center(child: CircularProgressIndicator())
            : status.membership == null
            ? SyncSetup(
                invitation: _takeInvitation(),
                showPairingCode: (lan, code) async {
                  if (!context.mounted ||
                      ModalRoute.of(context)?.isCurrent == false) {
                    await lan.cancelPairingCode(code);
                    return;
                  }
                  await showLanPairingCode(
                    context,
                    code: code,
                    refreshCode: lan.pairingCode,
                    status: lan.invitationStatus,
                    cancelCode: lan.cancelPairingCode,
                  );
                },
              )
            : _SyncOverview(
                key: ValueKey(status.membership!.spaceId),
                status: status,
              ),
      ),
    );
  }

  LanPairingCode? _takeInvitation() {
    final invitation = _invitation;
    _invitation = null;
    return invitation;
  }
}

String _when(BuildContext context, AppLocalizations l10n, DateTime time) =>
    dayWithTime(
      DateFormat.yMMMd(l10n.dateLocaleName),
      use24h: use24HourOf(context),
    ).format(time.toLocal());

class _SyncOverview extends ConsumerStatefulWidget {
  const _SyncOverview({super.key, required this.status});
  final SyncStatus status;

  @override
  ConsumerState<_SyncOverview> createState() => _SyncOverviewState();
}

class _SyncOverviewState extends ConsumerState<_SyncOverview> {
  static const _lookForRequests = Duration(seconds: 5);

  Timer? _requestsTimer;
  List<PairingRequest> _requests = const [];
  Future<List<SyncDeviceView>>? _devices;
  DateTime? _devicesAt;
  bool _busy = false;
  int _peerRevision = 0;
  Future<bool>? _bluetoothHosting;
  String? _error;

  /// Why something the person just tried failed, shown on the card in place
  /// of the last sync's outcome.
  SyncIssue? _failure;

  /// The last sync as the card shows it.
  SyncStatus get _status {
    final failure = _failure;
    final status = widget.status;
    // Looking for the host again by itself doesn't settle the failure yet.
    final settling = status.running && (!status.looking || status.requested);
    return failure == null || settling
        ? status
        : status.copyWith(running: false, issue: () => failure);
  }

  @override
  void didUpdateWidget(covariant _SyncOverview oldWidget) {
    super.didUpdateWidget(oldWidget);
    final now = widget.status;
    if (identical(now, oldWidget.status)) return;
    // A newer sync tells more than an older failure. But only a scan can say
    // these two, so just a sync that worked takes them away.
    final fromScan =
        _failure == SyncIssue.lanWrongCode ||
        _failure == SyncIssue.lanAccessRevoked;
    if (!fromScan || !now.running && now.issue == null) _failure = null;
  }

  @override
  void initState() {
    super.initState();
    if (widget.status.membership?.location is FolderLocation) {
      unawaited(_loadRequests());
      _requestsTimer = Timer.periodic(
        _lookForRequests,
        (_) => unawaited(_loadRequests()),
      );
    }
  }

  @override
  void dispose() {
    _requestsTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadRequests() async {
    try {
      final requests = await ref.read(listJoinRequestsProvider)();
      if (mounted) setState(() => _requests = requests);
    } on Exception {
      // The status card reports why the space cannot be reached.
    }
  }

  /// Devices are read again after every sync, and after a failed read.
  Future<List<SyncDeviceView>> _loadDevices() {
    final at = widget.status.lastSuccess;
    if (_devices == null || at != _devicesAt) {
      _devicesAt = at;
      final devices = _devices = ref.read(listSyncDevicesProvider)();
      devices.catchError((Object _) {
        if (identical(_devices, devices)) _devices = null;
        return const <SyncDeviceView>[];
      });
    }
    return _devices!;
  }

  Future<void> _run(
    Future<void> Function() action, {
    String? failureMessage,
    bool failOnCard = false,
  }) async {
    setState(() {
      _busy = true;
      _error = null;
      _failure = null;
    });
    try {
      await action();
    } on Object catch (error) {
      if (mounted && (failOnCard || error is LanWifiProblem)) {
        setState(() => _failure = issueOf(error));
      } else if (mounted) {
        final l10n = AppLocalizations.of(context);
        setState(() {
          _error = switch (error) {
            DifferentSyncSpace() ||
            NotASyncSpace() ||
            WrongSyncKey() => failureMessage ?? l10n.syncWrongFolder,
            NewerSyncFormat() => l10n.syncNewerFormat,
            _ => failureMessage ?? l10n.syncActionFailed,
          };
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _chooseAgain() => _run(() async {
    final folders = ref.read(syncFoldersProvider);
    final controller = ref.read(syncControllerProvider.notifier);
    final location = await folders.choose();
    if (location == null) return;
    try {
      await folders.relocate(location);
    } on Object {
      unawaited(folders.discard(location));
      rethrow;
    }
    await controller.syncNow();
  });

  Future<void> _showKey() => _run(() async {
    final joined = await ref.read(joinedSpacesProvider).open();
    if (joined == null || !mounted) return;
    await showSyncKeySheet(context, joined.key);
  });

  Future<void> _setBluetoothHosting(bool enabled) {
    final l10n = AppLocalizations.of(context);
    final lan = ref.read(lanSyncProvider);
    return _run(() async {
      if (!await lan.setBluetoothHosting(enabled)) {
        throw const LanBluetoothOff();
      }
      if (mounted) setState(() => _bluetoothHosting = Future.value(enabled));
    }, failureMessage: l10n.syncBluetoothHostFailed);
  }

  Future<void> _allowBluetooth() {
    final l10n = AppLocalizations.of(context);
    final lan = ref.read(lanSyncProvider);
    final controller = ref.read(syncControllerProvider.notifier);
    final settings = ref.read(systemSettingsProvider);
    return _run(() async {
      final state = await lan.bluetoothState(request: true);
      if (state == LanBluetoothState.permission) {
        await settings.openAppSettings();
      } else {
        await controller.syncNow();
      }
    }, failureMessage: l10n.syncBluetoothPermissionHelp);
  }

  Future<void> _pairDevice() {
    final l10n = AppLocalizations.of(context);
    final lan = ref.read(lanSyncProvider);
    final controller = ref.read(syncControllerProvider.notifier);
    return _run(
      () async {
        final code = await lan.pairingCode();
        if (!mounted || ModalRoute.of(context)?.isCurrent == false) {
          await lan.cancelPairingCode(code);
          return;
        }
        await showLanPairingCode(
          context,
          code: code,
          refreshCode: lan.pairingCode,
          status: lan.invitationStatus,
          cancelCode: lan.cancelPairingCode,
        );
        if (mounted) setState(() => _peerRevision++);
        await controller.syncNow();
      },
      failureMessage: isPhonePlatform
          ? l10n.syncLanPhoneHostUnavailable
          : lanComputerHostUnavailable(l10n),
    );
  }

  /// Asks for local network access. The sync after it starts by itself when
  /// allowed, and otherwise reports what is left to do.
  Future<void> _allowAccess() {
    final lan = ref.read(lanSyncProvider);
    final controller = ref.read(syncControllerProvider.notifier);
    return _run(() async {
      await lan.requestLocalNetwork();
      await controller.syncNow();
    });
  }

  /// The way out of a nearby sync [issue]: the one main button, then what
  /// else may help. Null for issues that have the general card actions.
  ({_RepairAction main, List<_RepairAction> others})? _lanRepair(
    AppLocalizations l10n,
    SyncIssue? issue,
    LanSyncScanner? scanner,
  ) {
    final controller = ref.read(syncControllerProvider.notifier);
    final lan = ref.read(lanSyncProvider);
    final android = defaultTargetPlatform == TargetPlatform.android;
    final isClient = widget.status.membership!.location is LanClientLocation;
    final tryAgain = (
      label: l10n.syncLanTryAgain,
      onPressed: () => _run(controller.syncNow),
    );
    final reconnect = scanner == null || !isClient
        ? null
        : (label: l10n.syncLanReconnect, onPressed: () => _reconnect(scanner));
    return switch (issue) {
      SyncIssue.lanPermission => (
        main: (label: l10n.syncLanAllowAccess, onPressed: _allowAccess),
        others: const [],
      ),
      SyncIssue.lanPermissionBlocked => (
        main: (
          label: l10n.syncLanOpenSettings,
          onPressed: () =>
              _run(ref.read(systemSettingsProvider).openAppSettings),
        ),
        others: const [],
      ),
      // iOS has no way to open its Wi-Fi settings.
      SyncIssue.lanNoWifi => (
        main: android
            ? (
                label: l10n.syncLanOpenWifiSettings,
                onPressed: () => _run(lan.openWifiSettings),
              )
            : tryAgain,
        others: const [],
      ),
      SyncIssue.lanUnavailable when isClient => (
        main: tryAgain,
        others: [?reconnect],
      ),
      SyncIssue.lanBluetoothPermission when isClient => (
        main: tryAgain,
        others: [
          (label: l10n.syncLanAllowAccess, onPressed: _allowBluetooth),
          ?reconnect,
        ],
      ),
      SyncIssue.lanBluetoothOff when isClient => (
        main: tryAgain,
        others: [
          if (android)
            (
              label: l10n.syncLanOpenBluetoothSettings,
              onPressed: () => _run(lan.openBluetoothSettings),
            ),
          ?reconnect,
        ],
      ),
      SyncIssue.lanIdentityMismatch when isClient => (
        main: reconnect ?? tryAgain,
        others: [if (reconnect != null) tryAgain],
      ),
      SyncIssue.lanWrongCode when scanner != null => (
        main: (
          label: l10n.syncLanScanSameAgain,
          onPressed: () => _reconnect(scanner),
        ),
        others: const [],
      ),
      SyncIssue.lanAccessRevoked => (
        main: (label: l10n.syncLanPairAgain, onPressed: _leave),
        others: const [],
      ),
      _ => null,
    };
  }

  Future<void> _reconnect(LanSyncScanner scan) {
    return _run(failOnCard: true, () async {
      final code = await scan(context);
      if (code == null || !mounted) return;
      await ref.read(lanSyncProvider).reconnect(code);
    });
  }

  Future<void> _removePeer(LanSyncPeer peer) async {
    final l10n = AppLocalizations.of(context);
    final lan = ref.read(lanSyncProvider);
    final confirmed = await showDialog<bool>(
      context: context,
      useRootNavigator: !isDesktop,
      builder: (context) => AlertDialog(
        title: Text(l10n.syncLanRemove(peer.name)),
        content: Text(
          isPhonePlatform
              ? l10n.syncLanPhoneRemoveHelp
              : isLinuxLanHost
              ? l10n.syncLanLinuxRemoveHelp
              : l10n.syncLanRemoveHelp,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.remove),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _run(() async {
      await lan.removePeer(peer.id);
      if (mounted) setState(() => _peerRevision++);
    });
  }

  Future<void> _rename() async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) =>
          _RenameDialog(current: widget.status.membership!.deviceName),
    );
    if (name == null || !mounted) return;
    await _run(() => ref.read(syncControllerProvider.notifier).rename(name));
  }

  Future<void> _review(PairingRequest request) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => SyncApprovalScreen(request: request)),
    );
    if (!mounted) return;
    setState(() => _devices = null); // A new device may be in.
    await _loadRequests();
  }

  Future<void> _leave() async {
    final l10n = AppLocalizations.of(context);
    final revoked = _status.issue == SyncIssue.lanAccessRevoked;
    final confirmed = await showDialog<bool>(
      context: context,
      useRootNavigator: !isDesktop,
      builder: (context) => AlertDialog(
        title: Text(revoked ? l10n.syncLanPairAgain : l10n.syncLeave),
        content: Text(
          revoked
              ? l10n.syncLanNearbyPairAgainHelp
              : widget.status.membership!.location is LanHostLocation
              ? l10n.syncLanNearbyStopHostingHelp
              : l10n.syncLeaveBody,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              revoked ? l10n.syncLanReturnToSetup : l10n.syncLeaveAction,
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _run(ref.read(syncControllerProvider.notifier).leave);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final status = _status;
    final membership = status.membership!;
    final controller = ref.read(syncControllerProvider.notifier);
    final issue = status.issue;
    final location = membership.location;
    final isHost = location is LanHostLocation;
    final isClient = location is LanClientLocation;
    final isWiFi = isHost || isClient;
    final scanner = location is LanClientLocation
        ? ref.watch(lanSyncScannerProvider)
        : null;
    final repair = isWiFi ? _lanRepair(l10n, issue, scanner) : null;
    final canCheckForUpdates = ref.watch(
      updateControllerProvider.select((s) => s.mode != UpdateMode.none),
    );
    final relocatable =
        location is FolderLocation &&
        (issue == SyncIssue.locationUnavailable ||
            issue == SyncIssue.differentSpace);

    return RefreshIndicator(
      onRefresh: controller.syncNow,
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          _StatusCard(
            status: status,
            action: repair != null
                // While a sync runs, its outcome decides what can help.
                ? status.running && !status.looking
                      ? null
                      : _RepairActions(
                          main: repair.main,
                          others: repair.others,
                          enabled:
                              !_busy && !(status.looking && status.requested),
                        )
                // Another device writes a newer format: offer the update.
                : issue == SyncIssue.newerFormat && canCheckForUpdates
                ? FilledButton.icon(
                    key: const ValueKey('sync_check_updates'),
                    onPressed: () => runUpdateCheck(context, ref),
                    icon: const Icon(Icons.system_update_alt_outlined),
                    label: Text(l10n.updatesCheckNow),
                  )
                : isWiFi && (!isHost || issue != null)
                ? FilledButton.icon(
                    onPressed: status.running || _busy
                        ? null
                        : controller.syncNow,
                    icon: const Icon(Icons.sync),
                    label: Text(issue == null ? l10n.syncNow : l10n.retry),
                  )
                : null,
          ),
          if (!isWiFi)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton.icon(
                    onPressed: status.running || _busy
                        ? null
                        : controller.syncNow,
                    icon: const Icon(Icons.sync),
                    label: Text(l10n.syncNow),
                  ),
                  if (relocatable)
                    OutlinedButton.icon(
                      onPressed: _busy ? null : _chooseAgain,
                      icon: const Icon(Icons.folder_open_outlined),
                      label: Text(l10n.syncChooseFolderAgain),
                    ),
                ],
              ),
            ),
          if (_error case final error?)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                error,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ),
          for (final request in _requests)
            Card(
              margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: ListTile(
                dense: isDesktop,
                minTileHeight: isDesktop ? 40 : null,
                leading: const Icon(Icons.devices_other_outlined),
                title: Text(l10n.syncRequestTitle(request.deviceName)),
                trailing: FilledButton.tonal(
                  onPressed: () => _review(request),
                  child: Text(l10n.syncRequestReview),
                ),
              ),
            ),
          if (isHost)
            LanSyncPeerList(
              revision: (_peerRevision, status.lastSuccess),
              enabled: !_busy,
              onRemove: _removePeer,
              onAdd: _pairDevice,
            )
          else
            SettingsGroup(
              label: l10n.syncDevices,
              children: [
                FutureBuilder<List<SyncDeviceView>>(
                  future: isClient && (status.running || issue != null)
                      ? _devices
                      : _loadDevices(),
                  builder: (context, snapshot) => Column(
                    children: [
                      for (final device in snapshot.data ?? const [])
                        SettingsRow(
                          icon: _platformIcon(device.record.platform),
                          title: device.record.name,
                          subtitle: device.isThisDevice
                              ? l10n.syncThisDevice
                              : l10n.syncLastSeen(
                                  _when(context, l10n, device.record.lastSeen),
                                ),
                          chevron: false,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          SettingsGroup(
            children: [
              SettingsRow(
                icon: Icons.edit_outlined,
                title: l10n.syncDeviceNameLabel,
                trailingText: membership.deviceName,
                onTap: _busy ? null : _rename,
              ),
              if (location is FolderLocation) ...[
                SettingsRow(
                  icon: Icons.folder_outlined,
                  title: l10n.syncFolderLabel,
                  trailingText: location.label,
                  chevron: false,
                ),
                SettingsRow(
                  icon: Icons.key_outlined,
                  title: l10n.syncShowKey,
                  onTap: _busy ? null : _showKey,
                ),
              ] else
                SettingsRow(
                  icon: Icons.wifi,
                  title: l10n.syncLanTitle,
                  subtitle: !isHost
                      ? null
                      : isPhonePlatform
                      ? l10n.syncLanPhoneHostStatus
                      : isLinuxLanHost
                      ? l10n.syncLanLinuxHostStatus
                      : l10n.syncLanHostStatus,
                  chevron: false,
                ),
              if (isHost && canHostLanBluetooth)
                FutureBuilder<bool>(
                  future: _bluetoothHosting ??= ref
                      .read(lanSyncProvider)
                      .bluetoothHosting(),
                  builder: (context, snapshot) => SwitchListTile(
                    dense: isDesktop,
                    secondary: const Icon(Icons.bluetooth),
                    title: Text(l10n.syncBluetoothFallback),
                    subtitle: Text(l10n.syncBluetoothHostHelp),
                    value: snapshot.data ?? false,
                    onChanged: _busy || !snapshot.hasData
                        ? null
                        : _setBluetoothHosting,
                  ),
                ),
              SettingsRow(
                icon: Icons.link_off,
                title: l10n.syncLeave,
                onTap: _busy ? null : _leave,
                chevron: false,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Asks for a new name for this device; pops the name as typed, never blank.
class _RenameDialog extends StatefulWidget {
  const _RenameDialog({required this.current});
  final String current;

  @override
  State<_RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<_RenameDialog> {
  late final _text = TextEditingController(text: widget.current);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _save() {
    if (cleanDeviceName(_text.text) != null) Navigator.pop(context, _text.text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.syncRenameTitle),
      content: TextField(
        controller: _text,
        autofocus: true,
        maxLength: syncDeviceNameMaxLength,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(
          labelText: l10n.syncDeviceNameLabel,
          counterText: '',
        ),
        onChanged: (_) => setState(() {}),
        onSubmitted: (_) => _save(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: cleanDeviceName(_text.text) == null ? null : _save,
          child: Text(l10n.save),
        ),
      ],
    );
  }
}

IconData _platformIcon(String platform) => switch (platform) {
  'macOS' || 'windows' || 'linux' => Icons.computer_outlined,
  _ => Icons.smartphone_outlined,
};

typedef _RepairAction = ({String label, VoidCallback onPressed});

class _RepairActions extends StatelessWidget {
  const _RepairActions({
    required this.main,
    required this.others,
    required this.enabled,
  });

  final _RepairAction main;
  final List<_RepairAction> others;
  final bool enabled;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      FilledButton(
        onPressed: enabled ? main.onPressed : null,
        child: Text(main.label, textAlign: TextAlign.center),
      ),
      for (final other in others) ...[
        const SizedBox(height: 4),
        TextButton(
          onPressed: enabled ? other.onPressed : null,
          child: Text(other.label, textAlign: TextAlign.center),
        ),
      ],
    ],
  );
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.status, this.action});
  final SyncStatus status;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    // While it looks for the host, what the last sync said still stands.
    final looking = status.looking;
    final running = status.running && !looking;
    final issue = status.issue;
    final lastSuccess = status.lastSuccess;
    final location = status.membership?.location;
    final isHost = location is LanHostLocation;
    final phoneHost = switch (location) {
      LanHostLocation(:final hostId) ||
      LanClientLocation(:final hostId) => isPhoneLanHost(hostId),
      _ => false,
    };
    final hostName = location is LanClientLocation
        ? location.hostName ??
              (phoneHost
                  ? l10n.syncLanOtherPhone
                  : isMacLanHost(location.hostId)
                  ? l10n.syncDeviceNameMac
                  : l10n.syncDeviceNameLinux)
        : null;
    // What only this device or a moment can put right is no error.
    final waiting = switch (issue) {
      SyncIssue.lanPermission ||
      SyncIssue.lanPermissionBlocked ||
      SyncIssue.lanNoWifi => true,
      SyncIssue.lanUnavailable ||
      SyncIssue.lanBluetoothPermission ||
      SyncIssue.lanBluetoothOff ||
      SyncIssue.lanWrongCode => hostName != null,
      _ => false,
    };
    final hasError = issue != null && !waiting;
    final lanIssue = hostName != null || isHost
        ? _lanIssueText(context, l10n, issue, hostName)
        : null;
    final headline = looking && hostName != null
        ? l10n.syncLanLookingFor(hostName)
        : running
        ? (status.usingBluetooth ? l10n.syncBluetoothRunning : l10n.syncSyncing)
        : lanIssue != null
        ? lanIssue.title
        : isHost && issue == null
        ? l10n.syncLanReady
        : issue != null && (isHost || hostName != null)
        ? l10n.syncNeedsAttention
        : hostName != null && lastSuccess != null
        ? (status.usingBluetooth
              ? l10n.syncBluetoothSynced
              : l10n.syncLanSyncedWith(hostName))
        : lastSuccess != null
        ? l10n.syncLastSynced(_when(context, l10n, lastSuccess))
        : l10n.syncNotYet;
    // An attempt every few seconds must not be read out each time, nor its
    // failure, so for a screen reader the headline doesn't change.
    final announced = looking && !status.requested && lanIssue != null
        ? lanIssue.title
        : headline;
    final issueText = switch (issue) {
      null => null,
      // The running sync is about to say whether it still holds.
      _ when running && (hostName != null || isHost) => null,
      _ when lanIssue != null => lanIssue.body,
      SyncIssue.locationUnavailable => l10n.syncIssueLocation,
      SyncIssue.missingKey => l10n.syncIssueMissingKey,
      SyncIssue.differentSpace => l10n.syncIssueDifferentSpace,
      SyncIssue.newerFormat => l10n.syncNewerFormat,
      SyncIssue.damagedFile => l10n.syncIssueDamaged,
      SyncIssue.lanUnavailable =>
        phoneHost
            ? l10n.syncLanPhoneHostUnavailable
            : lanComputerHostUnavailable(l10n),
      SyncIssue.lanIdentityMismatch =>
        location is LanClientLocation && isMacLanHost(location.hostId)
            ? l10n.syncBluetoothIdentityMismatch
            : l10n.syncLanNearbyReconnectFailed,
      _ => l10n.syncIssueFailed,
    };
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: hasError
          ? theme.colorScheme.errorContainer
          : waiting
          ? theme.colorScheme.secondaryContainer
          : null,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  looking
                      ? Icons.search
                      : lanIssue != null && !running
                      ? lanIssue.icon
                      : hasError
                      ? Icons.sync_problem_outlined
                      : hostName != null && lastSuccess != null && !running
                      ? Icons.check_circle_outline
                      : Icons.sync,
                  color: !hasError
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onErrorContainer,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Semantics(
                    liveRegion: true,
                    label: announced,
                    excludeSemantics: true,
                    child: Text(headline, style: theme.textTheme.titleMedium),
                  ),
                ),
              ],
            ),
            if (issueText != null) ...[
              const SizedBox(height: 8),
              Text(
                issueText,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: hasError
                      ? theme.colorScheme.onErrorContainer
                      : theme.colorScheme.onSecondaryContainer,
                ),
              ),
            ],
            if (waiting && !running && status.pendingLocalChanges) ...[
              const SizedBox(height: 8),
              Text(l10n.syncLanChangesSaved),
            ],
            if (hostName != null && lastSuccess != null) ...[
              const SizedBox(height: 8),
              Text(l10n.syncLastSynced(_when(context, l10n, lastSuccess))),
            ],
            if (action != null) ...[const SizedBox(height: 12), action!],
            if (status.reidentified) ...[
              const SizedBox(height: 8),
              Text(l10n.syncReidentified, style: theme.textTheme.bodyMedium),
            ],
          ],
        ),
      ),
    );
  }
}

/// What a nearby sync issue says on the card; null for those that keep the
/// general wording. [hostName] is null on the device that hosts.
({String title, String body, IconData icon})? _lanIssueText(
  BuildContext context,
  AppLocalizations l10n,
  SyncIssue? issue,
  String? hostName,
) {
  switch (issue) {
    case SyncIssue.lanPermission:
      return (
        title: hostName == null
            ? l10n.syncLanAccessTitleAny
            : l10n.syncLanAccessTitle(hostName),
        body: hostName == null
            ? l10n.syncLanAccessHostHelp
            : l10n.syncLanAccessHelp(hostName),
        icon: Icons.lock_outline,
      );
    case SyncIssue.lanPermissionBlocked:
      return (
        title: hostName == null
            ? l10n.syncLanAccessTitleAny
            : l10n.syncLanAccessTitle(hostName),
        body: l10n.syncLanAccessBlockedHelp,
        icon: Icons.lock_outline,
      );
    case SyncIssue.lanNoWifi:
      return (
        title: l10n.syncLanNoWifiTitle,
        body: hostName == null
            ? l10n.syncLanNoWifiHostHelp
            : l10n.syncLanNoWifiHelp(hostName),
        icon: Icons.wifi_off,
      );
    case SyncIssue.lanUnavailable ||
            SyncIssue.lanBluetoothPermission ||
            SyncIssue.lanBluetoothOff
        when hostName != null:
      return (
        title: l10n.syncLanNotFound(hostName),
        body: [
          l10n.syncLanNotFoundHelp,
          if (issue == SyncIssue.lanBluetoothPermission)
            l10n.syncLanBluetoothAllowHelp,
          if (issue == SyncIssue.lanBluetoothOff) l10n.syncLanBluetoothOffHelp,
        ].join('\n\n'),
        icon: Icons.search_off,
      );
    case SyncIssue.lanAccessRevoked when hostName != null:
      final kind =
          isPhonePlatform && MediaQuery.sizeOf(context).shortestSide < 600
          ? 'phone'
          : 'device';
      return (
        title: l10n.syncLanRemovedTitle(kind),
        body: l10n.syncLanRemovedHelp(hostName, kind),
        icon: Icons.link_off,
      );
    case SyncIssue.lanWrongCode when hostName != null:
      return (
        title: l10n.syncLanWrongCodeTitle,
        body: l10n.syncLanWrongCodeHelp(hostName),
        icon: Icons.qr_code_scanner,
      );
    default:
      return null;
  }
}
