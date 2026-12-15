import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/sync/lan_sync.dart';
import '../../application/sync/sync_controller.dart';
import '../../application/sync/sync_folders.dart';
import '../../application/sync/sync_providers.dart';
import '../../core/platform_capabilities.dart';
import '../../core/sync_location.dart';
import '../../core/system_settings.dart';
import '../../domain/sync/device_name.dart';
import '../../domain/sync/lan_pairing_code.dart';
import '../../domain/sync/sync_problem.dart';
import '../../l10n/gen/app_localizations.dart';
import '../settings/settings_tiles.dart';
import 'lan_sync_widgets.dart';
import 'sync_join_screen.dart';
import 'sync_key_sheet.dart';

class SyncSetup extends ConsumerStatefulWidget {
  const SyncSetup({super.key, required this.showPairingCode, this.invitation});

  final LanPairingCode? invitation;

  /// Supplied by the screen that outlives this widget when hosting starts.
  final Future<void> Function(LanSync lan, String code) showPairingCode;

  @override
  ConsumerState<SyncSetup> createState() => _SyncSetupState();
}

class _SyncSetupState extends ConsumerState<SyncSetup> {
  final _name = TextEditingController();
  bool _busy = false;
  bool _bluetooth = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final invitation = widget.invitation;
    if (invitation == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _busy || ModalRoute.of(context)?.isCurrent != true) {
        return;
      }
      final scanner = ref.read(lanSyncScannerProvider);
      if (scanner != null) {
        unawaited(_scanAndJoin(scanner, invitation: invitation.encode()));
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_name.text.isEmpty) {
      _name.text = _defaultDeviceName(AppLocalizations.of(context));
    }
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  String get _deviceName =>
      cleanDeviceName(_name.text) ??
      _defaultDeviceName(AppLocalizations.of(context));

  Future<void> _chooseFolder() async {
    final l10n = AppLocalizations.of(context);
    final folders = ref.read(syncFoldersProvider);
    final controller = ref.read(syncControllerProvider.notifier);
    setState(() {
      _busy = true;
      _error = null;
    });
    FolderLocation? location;
    try {
      location = await folders.choose();
      if (location == null || !mounted) return;
      switch (await folders.inspect(location)) {
        case EmptySyncFolder():
          try {
            await _create(location);
          } on SyncSpaceExists {
            // Another device set it up meanwhile: join it instead.
            if (mounted) await _join(location);
          }
        case SyncFolderInUse():
          await _join(location);
      }
    } on NewerSyncFormat {
      if (mounted) setState(() => _error = l10n.syncNewerFormat);
    } on Object {
      if (mounted) setState(() => _error = l10n.syncActionFailed);
    } finally {
      // Kept when sync now uses it.
      if (location != null) unawaited(folders.discard(location));
      // Whatever happened, show what the device now is.
      unawaited(controller.syncNow());
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _create(FolderLocation location) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.syncCreateTitle),
        content: Text(l10n.syncCreateBody(location.label)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.syncCreateAction),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final key = await ref.read(createSyncSpaceProvider)(
      location,
      deviceName: _deviceName,
    );
    if (mounted) {
      await showSyncKeySheet(context, key, prompt: l10n.syncKeySavePrompt);
    }
  }

  Future<void> _join(FolderLocation location) =>
      Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) =>
              SyncJoinScreen(location: location, deviceName: _deviceName),
        ),
      );

  Future<void> _startHosting() async {
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(syncControllerProvider.notifier);
    final showPairingCode = widget.showPairingCode;
    final deviceName = _deviceName;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final lan = ref.read(lanSyncProvider);
      final code = await lan.startHost(
        deviceName,
        bluetooth: _bluetooth,
        phone: isPhonePlatform,
      );
      await showPairingCode(lan, code);
      await controller.syncNow();
    } on LanBluetoothOff {
      if (mounted) setState(() => _error = l10n.syncBluetoothHostFailed);
    } on Object {
      if (mounted) {
        setState(
          () => _error = isPhonePlatform
              ? l10n.syncLanPhoneHostUnavailable
              : l10n.syncLanHostUnavailable,
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _scanAndJoin(LanSyncScanner scan, {String? invitation}) async {
    final l10n = AppLocalizations.of(context);
    final deviceName = _deviceName;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final pageContext = context;
      while (true) {
        if (!pageContext.mounted) return;
        final code = invitation ?? await scan(pageContext);
        invitation = null;
        if (code == null || !pageContext.mounted) return;
        // Joining replaces SyncSetup with the overview while the dialog
        // still needs progress and the final sync status.
        final providers = ProviderScope.containerOf(pageContext, listen: false);
        final scanAgain = await showLanJoin(
          pageContext,
          invitation: code,
          allowBluetooth: () =>
              providers.read(lanSyncProvider).bluetoothState(request: true),
          openBluetoothSettings: () {
            unawaited(providers.read(systemSettingsProvider).openAppSettings());
          },
          join: (onPaired) async {
            await providers
                .read(lanSyncProvider)
                .join(code, deviceName: deviceName, onPaired: onPaired);
            // A device still waiting for a snapshot has not finished.
            final status = providers.read(syncControllerProvider);
            return status.issue == null && status.lastSuccess != null;
          },
          traffic: () => providers.read(lanSyncProvider).joinTraffic,
        );
        if (!scanAgain) return;
      }
    } on NewerSyncFormat {
      if (mounted) setState(() => _error = l10n.syncNewerFormat);
    } on Exception {
      if (mounted) setState(() => _error = l10n.syncLanNearbyJoinFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _folderRow(AppLocalizations l10n) => SettingsRow(
    icon: Icons.folder_open_outlined,
    title: l10n.syncChooseFolder,
    subtitle: l10n.syncChooseFolderHelp,
    onTap: _busy ? null : _chooseFolder,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scanner = ref.watch(lanSyncScannerProvider);
    final phone = isPhonePlatform;
    final canUseLan = canHostLanSync || scanner != null;
    final nameField = TextField(
      controller: _name,
      enabled: !_busy,
      maxLength: syncDeviceNameMaxLength,
      textCapitalization: TextCapitalization.words,
      decoration: InputDecoration(
        labelText: l10n.syncDeviceNameLabel,
        counterText: '',
        border: const OutlineInputBorder(),
      ),
    );
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (_error case final error?)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Semantics(
              liveRegion: true,
              child: Text(
                error,
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ),
          ),
        if (_busy) const LinearProgressIndicator(),
        if (!canUseLan) ...[
          Text(l10n.syncIntro, style: theme.textTheme.bodyLarge),
          const SizedBox(height: 24),
          nameField,
        ] else
          Card(
            margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SettingsIconBadge(icon: Icons.wifi),
                  const SizedBox(height: 12),
                  Text(
                    phone ? l10n.syncLanNearby : l10n.syncLanDevicesHeading,
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    phone ? l10n.syncLanNearbyHelp : l10n.syncLanRequirements,
                  ),
                  if (canHostLanBluetooth)
                    SwitchListTile(
                      dense: isDesktop,
                      contentPadding: EdgeInsets.zero,
                      title: Text(l10n.syncBluetoothFallback),
                      subtitle: Text(l10n.syncBluetoothHostHelp),
                      value: _bluetooth,
                      onChanged: _busy
                          ? null
                          : (value) => setState(() => _bluetooth = value),
                    ),
                  const SizedBox(height: 12),
                  if (canHostLanSync)
                    FilledButton.icon(
                      onPressed: _busy ? null : _startHosting,
                      icon: const Icon(Icons.qr_code),
                      label: Text(
                        phone ? l10n.syncLanShowQr : l10n.syncLanPairDevice,
                      ),
                    ),
                  if (phone) ...[
                    const SizedBox(height: 6),
                    Text(
                      l10n.syncLanShowQrHelp,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                  if (scanner != null) ...[
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: _busy ? null : () => _scanAndJoin(scanner),
                      icon: const Icon(Icons.qr_code_scanner),
                      label: Text(l10n.syncLanScanQr),
                    ),
                  ],
                ],
              ),
            ),
          ),
        const SizedBox(height: 8),
        if (phone)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ExpansionTile(
              leading: const Icon(Icons.folder_open_outlined),
              title: Text(l10n.syncLanUseSharedFolder),
              children: [_folderRow(l10n)],
            ),
          )
        else
          SettingsGroup(
            label: canUseLan ? l10n.syncSharedFolder : null,
            children: [_folderRow(l10n)],
          ),
        if (canUseLan)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ExpansionTile(
              title: Text(l10n.syncDeviceNameLabel),
              childrenPadding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              children: [nameField],
            ),
          ),
      ],
    );
  }
}

/// The name a device offers by default.
String _defaultDeviceName(AppLocalizations l10n) =>
    switch (defaultTargetPlatform) {
      TargetPlatform.iOS => l10n.syncDeviceNameIos,
      TargetPlatform.macOS => l10n.syncDeviceNameMac,
      TargetPlatform.windows => l10n.syncDeviceNameWindows,
      TargetPlatform.linux => l10n.syncDeviceNameLinux,
      _ => l10n.syncDeviceNameAndroid,
    };
