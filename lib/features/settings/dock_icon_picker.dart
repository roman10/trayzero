import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/app_icon_controller.dart';
import '../../core/app_icon.dart';
import '../../core/appearance_preferences.dart';
import '../../l10n/gen/app_localizations.dart';
import 'app_color_picker.dart';

class DockIconPicker extends ConsumerStatefulWidget {
  const DockIconPicker({super.key});

  @override
  ConsumerState<DockIconPicker> createState() => _DockIconPickerState();
}

class _DockIconPickerState extends ConsumerState<DockIconPicker> {
  bool _selectionFailed = false;
  bool _copyFailed = false;
  bool _copying = false;

  Future<void> _select(AppPalette? palette) async {
    final controller = ref.read(appIconControllerProvider.notifier);
    final ok = await (palette == null
        ? controller.followSystem()
        : controller.select(palette));
    if (mounted) {
      setState(() {
        _selectionFailed = !ok;
        _copyFailed = false;
      });
    }
  }

  Future<void> _copy(DockIconGateway gateway) async {
    if (_copying || ref.read(appIconControllerProvider).isLoading) return;
    setState(() {
      _copying = true;
      _copyFailed = false;
      _selectionFailed = false;
    });
    var ok = false;
    try {
      ok = await gateway.copyIconAndOpenFinder();
    } catch (_) {
      // Leave the selection intact and allow an immediate retry.
    }
    if (mounted) {
      setState(() {
        _copyFailed = !ok;
        _copying = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final state = ref.watch(appIconControllerProvider);
    final gateway = ref.watch(appIconGatewayProvider);
    final icon = state.valueOrNull;
    if (icon == null) return const SizedBox.shrink();
    final selected = icon.followsSystem ? null : icon.palette;
    final busy = state.isLoading || _copying;
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.dockIconDescription,
            style: TextStyle(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final minWidth = 64 + MediaQuery.textScalerOf(context).scale(24);
              final columns = [
                8,
                4,
                2,
                1,
              ].firstWhere((n) => n == 1 || (width + 8) / n >= minWidth + 8);
              final choices = [
                for (final option in <AppPalette?>[null, ...AppPalette.values])
                  _DockChoice(
                    option: option,
                    selected: option == selected,
                    onPressed: busy ? null : () => _select(option),
                  ),
              ];
              return Column(
                spacing: 8,
                children: [
                  for (var i = 0; i < choices.length; i += columns)
                    IntrinsicHeight(
                      child: Row(
                        spacing: 8,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final choice in choices.skip(i).take(columns))
                            Expanded(child: choice),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
          if (busy) const LinearProgressIndicator(),
          if (selected != null && gateway is DockIconGateway)
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              shape: const Border(),
              title: Text(l10n.finderIcon, style: theme.textTheme.labelLarge),
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.finderIconInstructions),
                const SizedBox(height: 8),
                FilledButton.tonalIcon(
                  onPressed: busy ? null : () => _copy(gateway),
                  icon: const Icon(Icons.copy_outlined, size: 16),
                  label: Text(l10n.copyIconAndOpenFinder),
                ),
                if (_copyFailed)
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      l10n.finderIconCopyFailed,
                      style: TextStyle(color: scheme.error),
                    ),
                  ),
              ],
            ),
          if (_selectionFailed)
            Semantics(
              liveRegion: true,
              child: Text(
                l10n.appIconChangeFailed,
                style: TextStyle(color: scheme.error),
              ),
            ),
        ],
      ),
    );
  }
}

class _DockChoice extends StatelessWidget {
  const _DockChoice({
    required this.option,
    required this.selected,
    required this.onPressed,
  });

  final AppPalette? option;
  final bool selected;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final palette = option;
    return Semantics(
      selected: selected,
      child: OutlinedButton(
        key: ValueKey('dock_icon_${palette?.id ?? 'system'}'),
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          alignment: Alignment.topCenter,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
          foregroundColor: scheme.onSurface,
          backgroundColor: selected ? scheme.secondaryContainer : null,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          side: BorderSide(
            color: selected ? scheme.primary : scheme.outlineVariant,
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox.square(
                  dimension: 56,
                  child: palette == null
                      ? const Icon(Icons.desktop_mac_outlined, size: 32)
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.asset(
                            'assets/icon/app-icons/${palette.id}.png',
                            excludeFromSemantics: true,
                          ),
                        ),
                ),
                if (selected)
                  PositionedDirectional(
                    end: 0,
                    bottom: 0,
                    child: CircleAvatar(
                      radius: 10,
                      backgroundColor: scheme.primary,
                      child: Icon(
                        Icons.check,
                        size: 15,
                        color: scheme.onPrimary,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              switch (palette) {
                null => l10n.dockIconSystem,
                AppPalette.amber => l10n.dockIconAmber,
                _ => paletteLabel(l10n, palette),
              },
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ],
        ),
      ),
    );
  }
}
