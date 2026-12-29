import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/app_icon_controller.dart';
import '../../application/appearance_controller.dart';
import '../../core/appearance_preferences.dart';
import '../../core/home_widget_bridge.dart' show WidgetTextSize;
import '../../core/platform_capabilities.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/desktop_readable_width.dart';
import '../shell/desktop_toolbar.dart' show ShellAppBar;
import 'app_color_picker.dart';
import 'app_icon_picker.dart';
import 'dock_icon_picker.dart';
import 'settings_controller.dart';
import 'settings_tiles.dart';
import 'text_size_settings.dart';
import 'widget_color_settings.dart';

/// Theme mode, app color (inline swatches), app icon, haptics and the
/// home-screen widget settings.
class AppearanceScreen extends ConsumerStatefulWidget {
  const AppearanceScreen({super.key});

  @override
  ConsumerState<AppearanceScreen> createState() => _AppearanceScreenState();
}

class _AppearanceScreenState extends ConsumerState<AppearanceScreen> {
  bool _paletteSaveFailed = false;
  int _paletteRevision = 0;

  Future<void> _setMode(AppearanceMode mode) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final saved = await ref.read(appearanceProvider.notifier).setMode(mode);
    if (!saved) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.appearanceSaveFailed)),
      );
    }
  }

  Future<void> _setPalette(AppPalette palette) async {
    if (palette == ref.read(appearanceProvider).palette) return;
    final revision = ++_paletteRevision;
    setState(() => _paletteSaveFailed = false);
    final saved = await ref
        .read(appearanceProvider.notifier)
        .setPalette(palette);
    if (mounted && revision == _paletteRevision) {
      setState(() => _paletteSaveFailed = !saved);
    }
  }

  Future<void> _setWidgetTextSize(WidgetTextSize size) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final saved = await ref.read(widgetTextSizeProvider.notifier).set(size);
    if (!saved) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.appearanceSaveFailed)),
      );
    }
  }

  Future<void> _setWidgetClock(bool enabled) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final saved = await ref.read(widgetClockProvider.notifier).set(enabled);
    if (!saved) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.appearanceSaveFailed)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final appearance = ref.watch(appearanceProvider);
    final iconState = ref.watch(appIconControllerProvider).valueOrNull;
    final haptics = isDesktop ? null : ref.watch(hapticsEnabledProvider);
    final widgetText = hasHomeScreenWidgets
        ? ref.watch(widgetTextSizeProvider)
        : null;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.appearanceSection)).inShell(context),
      body: DesktopReadableWidth(
        child: ListView(
          padding: const EdgeInsets.only(top: 4, bottom: 32),
          children: [
            SettingsGroup(
              label: l10n.themeLabel,
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<AppearanceMode>(
                      showSelectedIcon: false,
                      segments: [
                        ButtonSegment(
                          value: AppearanceMode.system,
                          label: Text(
                            l10n.themeFollowSystem,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        ButtonSegment(
                          value: AppearanceMode.light,
                          label: Text(l10n.themeLight),
                        ),
                        ButtonSegment(
                          value: AppearanceMode.dark,
                          label: Text(l10n.themeDark),
                        ),
                      ],
                      selected: {appearance.mode},
                      onSelectionChanged: (s) => _setMode(s.first),
                    ),
                  ),
                ),
              ],
            ),
            if (isDesktop)
              SettingsGroup(
                label: l10n.textSizeLabel,
                children: const [TextSizeSettings()],
              ),
            SettingsGroup(
              label: l10n.appColor,
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        l10n.appColorDescription,
                        style: TextStyle(color: scheme.onSurfaceVariant),
                      ),
                      const SizedBox(height: 12),
                      PaletteOptions(
                        selected: appearance.palette,
                        onSelect: _setPalette,
                      ),
                      if (_paletteSaveFailed) ...[
                        const SizedBox(height: 12),
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            l10n.appearanceSaveFailed,
                            style: TextStyle(color: scheme.error),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            if (isDesktop && iconState?.supported == true)
              SettingsGroup(
                label: l10n.dockIcon,
                children: const [DockIconPicker()],
              ),
            if (haptics != null)
              SettingsGroup(
                children: [
                  if (iconState?.supported == true)
                    SettingsRow(
                      icon: Icons.app_registration_outlined,
                      title: l10n.appIcon,
                      trailingText: paletteLabel(l10n, iconState!.palette),
                      onTap: () => showAppIconPicker(context),
                    ),
                  SettingsSwitchRow(
                    icon: Icons.vibration_outlined,
                    title: l10n.hapticFeedback,
                    value: haptics,
                    onChanged: (v) =>
                        ref.read(hapticsEnabledProvider.notifier).set(v),
                  ),
                ],
              ),
            if (widgetText != null)
              SettingsGroup(
                label: l10n.homeScreenWidgetsSection,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          l10n.widgetTextLabel,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.widgetTextDescription,
                          style: TextStyle(color: scheme.onSurfaceVariant),
                        ),
                        const SizedBox(height: 12),
                        Semantics(
                          label: l10n.widgetTextLabel,
                          container: true,
                          child: SegmentedButton<WidgetTextSize>(
                            showSelectedIcon: false,
                            segments: [
                              ButtonSegment(
                                value: WidgetTextSize.standard,
                                label: Text(l10n.widgetTextStandard),
                              ),
                              ButtonSegment(
                                value: WidgetTextSize.compact,
                                label: Text(l10n.widgetTextCompact),
                              ),
                            ],
                            selected: {widgetText},
                            onSelectionChanged: (s) =>
                                _setWidgetTextSize(s.first),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (hasAndroidWidgetClock)
                    SettingsSwitchRow(
                      icon: Icons.schedule_outlined,
                      title: l10n.widgetClockLabel,
                      value: ref.watch(widgetClockProvider),
                      onChanged: _setWidgetClock,
                    ),
                  if (hasAndroidWidgetClock) const WidgetColorSettings(),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
