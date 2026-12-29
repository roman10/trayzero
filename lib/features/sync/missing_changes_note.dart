import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/router.dart' show openShellDestination;
import '../../app/theme.dart';
import '../../application/sync/stale_devices.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/compact_close_button.dart';
import '../common/localized_dates.dart';
import '../settings/settings_controller.dart' show sharedPreferencesProvider;

const _kDismissedSilences = 'missing_changes_dismissed_v1';

/// The silences the user closed the note about: a device and when it last
/// synced. Once it syncs, its next silence is another one.
class DismissedSilences extends StateNotifier<Set<String>> {
  DismissedSilences(this._prefs)
    : super({...?_prefs.getStringList(_kDismissedSilences)});

  final SharedPreferences _prefs;

  bool covers(DeviceContact device) => state.contains(_silence(device));

  /// Closes the note about every device in [stale]. Earlier silences are
  /// over, so they are forgotten.
  Future<void> dismiss(List<DeviceContact> stale) async {
    state = {for (final device in stale) _silence(device)};
    await _prefs.setStringList(_kDismissedSilences, [...state]);
  }

  static String _silence(DeviceContact device) =>
      '${device.id}@${device.lastSynced.millisecondsSinceEpoch}';
}

final dismissedSilencesProvider =
    StateNotifierProvider<DismissedSilences, Set<String>>(
      (ref) => DismissedSilences(ref.watch(sharedPreferencesProvider)),
    );

/// One quiet line above a desktop list while another device has not synced
/// for days, so that its late items are not taken for a fault. Links to Sync
/// devices; its ✕ closes it until the device has synced and gone silent
/// again. Nothing while there is nothing to say.
class MissingChangesNote extends ConsumerWidget {
  const MissingChangesNote({required this.padding, super.key});

  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stale = ref.watch(staleSyncDevicesProvider);
    ref.watch(dismissedSilencesProvider);
    final dismissed = ref.read(dismissedSilencesProvider.notifier);
    final devices = [
      for (final device in stale)
        if (!dismissed.covers(device)) device,
    ];
    if (devices.isEmpty) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: padding,
      child: Row(
        children: [
          const Icon(
            Icons.sync_problem_outlined,
            size: 16,
            color: AppColors.seed,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              switch (devices) {
                [final device] => l.syncMissingChanges(
                  device.name,
                  DateFormat.MMMd(
                    l.dateLocaleName,
                  ).format(device.lastSynced.toLocal()),
                ),
                _ => l.syncMissingChangesDevices(devices.length),
              },
              style: TextStyle(fontSize: 12.5, color: scheme.onSurfaceVariant),
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            style: TextButton.styleFrom(
              visualDensity: VisualDensity.compact,
              minimumSize: const Size(0, 28),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              textStyle: theme.textTheme.labelLarge?.copyWith(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            onPressed: () =>
                openShellDestination(GoRouter.of(context), '/settings/sync'),
            child: Text(l.syncTitle),
          ),
          CompactCloseButton(
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            onPressed: () => dismissed.dismiss(stale),
          ),
        ],
      ),
    );
  }
}
