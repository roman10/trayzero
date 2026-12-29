import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/updates/update_controller.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/update_notice.dart';
import 'settings_tiles.dart';

/// Desktop update settings: the automatic-check switch and "Check for
/// updates" with the running version. On macOS both drive Sparkle. Nothing
/// on phones, where the stores update the app.
class UpdateSettingsRows extends ConsumerStatefulWidget {
  const UpdateSettingsRows({super.key});

  @override
  ConsumerState<UpdateSettingsRows> createState() => _UpdateSettingsRowsState();
}

class _UpdateSettingsRowsState extends ConsumerState<UpdateSettingsRows> {
  @override
  void initState() {
    super.initState();
    // Loads the saved switch if the shell has not started checks yet.
    unawaited(ref.read(updateControllerProvider.notifier).start());
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final updates = ref.watch(updateControllerProvider);
    if (updates.mode == UpdateMode.none) return const SizedBox.shrink();
    final info = ref.watch(packageInfoProvider).valueOrNull;
    final controller = ref.read(updateControllerProvider.notifier);
    return Column(
      children: [
        SettingsSwitchRow(
          icon: Icons.update,
          title: l.updatesAutomaticTitle,
          subtitle: l.updatesAutomaticSubtitle,
          value: updates.automatic,
          onChanged: updates.loaded ? controller.setAutomatic : null,
        ),
        SettingsRow(
          key: const ValueKey('settings_check_updates'),
          icon: Icons.system_update_alt_outlined,
          title: l.updatesCheckNow,
          subtitle: updates.checking
              ? l.updatesChecking
              : info == null
              ? null
              : l.moreVersionBuild(info.version, info.buildNumber),
          chevron: false,
          trailing: updates.checking
              ? const SizedBox.square(
                  dimension: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : null,
          onTap: updates.checking ? null : () => runUpdateCheck(context, ref),
        ),
      ],
    );
  }
}
