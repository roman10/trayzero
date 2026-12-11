import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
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
class SyncScreen extends ConsumerWidget {
  const SyncScreen({super.key, this.invitation});

  final LanPairingCode? invitation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final status = ref.watch(syncControllerProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.syncTitle)).inShell(context),
      body: DesktopReadableWidth(
        child: !status.loaded
            ? const Center(child: CircularProgressIndicator())
            : status.membership == null
            ? SyncSetup(
                invitation: invitation,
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
}

String _when(AppLocalizations l10n, DateTime time) =>
    DateFormat.yMMMd(l10n.dateLocaleName).add_jm().format(time.toLocal());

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
  }) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } on Object catch (error) {
      if (mounted) {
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
      } else if (state == LanBluetoothState.ready) {
        await controller.syncNow();
      } else if (state == LanBluetoothState.off && mounted) {
        setState(() => _error = l10n.syncBluetoothOffHelp);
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
          : l10n.syncLanHostUnavailable,
    );
  }

  Future<void> _retryLocalNetwork() {
    final lan = ref.read(lanSyncProvider);
    final controller = ref.read(syncControllerProvider.notifier);
    final settings = ref.read(systemSettingsProvider);
    return _run(() async {
      try {
        await lan.requestLocalNetwork();
      } on LanHostUnavailable {
        await settings.openAppSettings();
        return;
      }
      await controller.syncNow();
    });
  }

  Future<void> _reconnect(LanSyncScanner scan) {
    final l10n = AppLocalizations.of(context);
    return _run(() async {
      final code = await scan(context);
      if (code == null || !mounted) return;
      await ref.read(lanSyncProvider).reconnect(code);
    }, failureMessage: l10n.syncLanNearbyReconnectFailed);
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
    final revoked = widget.status.issue == SyncIssue.lanAccessRevoked;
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
    final status = widget.status;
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
    final repairWifi =
        isClient &&
        (issue == SyncIssue.lanUnavailable ||
            issue == SyncIssue.lanBluetoothOff ||
            issue == SyncIssue.lanBluetoothPermission ||
            issue == SyncIssue.lanIdentityMismatch);
    final canAct = !status.running && !_busy;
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
            action: repairWifi
                ? Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (scanner != null)
                        FilledButton.icon(
                          onPressed: canAct ? () => _reconnect(scanner) : null,
                          icon: const Icon(Icons.qr_code_scanner),
                          label: Text(l10n.syncLanReconnect),
                        ),
                      OutlinedButton.icon(
                        onPressed: !canAct
                            ? null
                            : defaultTargetPlatform == TargetPlatform.android
                            ? _retryLocalNetwork
                            : controller.syncNow,
                        icon: const Icon(Icons.sync),
                        label: Text(l10n.syncLanRetryWifi),
                      ),
                      if (issue == SyncIssue.lanBluetoothPermission)
                        TextButton(
                          onPressed: canAct ? _allowBluetooth : null,
                          child: Text(l10n.syncBluetoothAllow),
                        ),
                    ],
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
                        : issue == SyncIssue.lanAccessRevoked
                        ? _leave
                        : issue == SyncIssue.lanBluetoothPermission
                        ? _allowBluetooth
                        : issue == SyncIssue.lanUnavailable &&
                              defaultTargetPlatform == TargetPlatform.android
                        ? _retryLocalNetwork
                        : controller.syncNow,
                    icon: const Icon(Icons.sync),
                    label: Text(switch (issue) {
                      SyncIssue.lanAccessRevoked => l10n.syncLanPairAgain,
                      SyncIssue.lanBluetoothPermission =>
                        l10n.syncBluetoothAllow,
                      null => l10n.syncNow,
                      _ => l10n.retry,
                    }),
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
                                  _when(l10n, device.record.lastSeen),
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

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.status, this.action});
  final SyncStatus status;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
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
              (phoneHost ? l10n.syncLanOtherPhone : l10n.syncDeviceNameMac)
        : null;
    final waiting =
        hostName != null &&
        (issue == SyncIssue.lanUnavailable ||
            issue == SyncIssue.lanBluetoothPermission ||
            issue == SyncIssue.lanBluetoothOff);
    final hasError = issue != null && !waiting;
    final headline = status.running
        ? (status.usingBluetooth ? l10n.syncBluetoothRunning : l10n.syncSyncing)
        : waiting
        ? l10n.syncLanWaitingForMac(hostName)
        : issue == SyncIssue.lanAccessRevoked
        ? l10n.syncLanNearbyDisconnected
        : isHost && issue == null
        ? l10n.syncLanReady
        : issue != null && (isHost || hostName != null)
        ? l10n.syncNeedsAttention
        : hostName != null && lastSuccess != null
        ? (status.usingBluetooth
              ? l10n.syncBluetoothSynced
              : l10n.syncLanSyncedWith(hostName))
        : lastSuccess != null
        ? l10n.syncLastSynced(_when(l10n, lastSuccess))
        : l10n.syncNotYet;
    final issueText = switch (issue) {
      null => null,
      SyncIssue.locationUnavailable => l10n.syncIssueLocation,
      SyncIssue.missingKey => l10n.syncIssueMissingKey,
      SyncIssue.differentSpace => l10n.syncIssueDifferentSpace,
      SyncIssue.newerFormat => l10n.syncNewerFormat,
      SyncIssue.damagedFile => l10n.syncIssueDamaged,
      SyncIssue.lanUnavailable =>
        phoneHost
            ? isHost
                  ? l10n.syncLanPhoneHostUnavailable
                  : l10n.syncLanPhoneWaitingHelp(
                      hostName ?? l10n.syncLanOtherPhone,
                    )
            : isHost
            ? l10n.syncLanHostUnavailable
            : l10n.syncLanUnavailable,
      SyncIssue.lanAccessRevoked => l10n.syncLanNearbyAccessRevoked,
      SyncIssue.lanBluetoothPermission => l10n.syncLanUnavailable,
      SyncIssue.lanBluetoothOff => l10n.syncBluetoothOffHelp,
      SyncIssue.lanIdentityMismatch =>
        phoneHost
            ? l10n.syncLanNearbyReconnectFailed
            : l10n.syncBluetoothIdentityMismatch,
      SyncIssue.failed => l10n.syncIssueFailed,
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
                  waiting
                      ? Icons.schedule
                      : hasError
                      ? Icons.sync_problem_outlined
                      : hostName != null &&
                            lastSuccess != null &&
                            !status.running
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
            if (waiting && status.pendingLocalChanges) ...[
              const SizedBox(height: 8),
              Text(l10n.syncLanChangesSaved),
            ],
            if (hostName != null && lastSuccess != null) ...[
              const SizedBox(height: 8),
              Text(l10n.syncLastSynced(_when(l10n, lastSuccess))),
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
