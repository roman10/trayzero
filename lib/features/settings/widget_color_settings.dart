import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/home_widget_bridge.dart';
import '../../l10n/gen/app_localizations.dart';
import 'settings_controller.dart';

class WidgetColorSettings extends ConsumerStatefulWidget {
  const WidgetColorSettings({super.key});

  @override
  ConsumerState<WidgetColorSettings> createState() =>
      _WidgetColorSettingsState();
}

class _WidgetColorSettingsState extends ConsumerState<WidgetColorSettings> {
  int? _dragOpacity;

  Future<void> _save({
    WidgetTone? background,
    WidgetTone? foreground,
    int? opacity,
  }) async {
    final saved = await ref
        .read(widgetColorsProvider.notifier)
        .update(
          background: background,
          foreground: foreground,
          opacity: opacity,
        );
    if (!mounted) return;
    if (!saved) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).appearanceSaveFailed),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = ref.watch(widgetColorsProvider);
    final opacity = _dragOpacity ?? colors.opacity;
    final theme = Theme.of(context);
    final dark = switch (colors.background) {
      WidgetTone.auto =>
        MediaQuery.platformBrightnessOf(context) == Brightness.dark,
      WidgetTone.light => false,
      WidgetTone.dark => true,
    };
    final requestedLight = switch (colors.foreground) {
      WidgetTone.auto => dark,
      WidgetTone.light => true,
      WidgetTone.dark => false,
    };
    // Keep the wallpaper preference for when the user lowers opacity again.
    final lightText = opacity >= 75 ? dark : requestedLight;
    final text = lightText
        ? (opacity >= 75 || colors.foreground == WidgetTone.auto
              ? const Color(0xfff3f4f6)
              : Colors.white)
        : const Color(0xff1f2937);
    final surface = dark ? const Color(0xff1e1e1e) : Colors.white;
    final accent = opacity < 100 || colors.foreground != WidgetTone.auto
        ? text
        : dark
        ? const Color(0xfff08a4b)
        : const Color(0xffc2531b);
    final compact = ref.watch(widgetTextSizeProvider) == WidgetTextSize.compact;
    final clock = ref.watch(widgetClockProvider);

    Widget tones(
      String label,
      WidgetTone value,
      ValueChanged<WidgetTone> change,
    ) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        Semantics(
          label: label,
          container: true,
          child: SegmentedButton<WidgetTone>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: WidgetTone.auto,
                label: Text(l10n.widgetAuto),
              ),
              ButtonSegment(
                value: WidgetTone.light,
                label: Text(l10n.themeLight),
              ),
              ButtonSegment(
                value: WidgetTone.dark,
                label: Text(l10n.themeDark),
              ),
            ],
            selected: {value},
            onSelectionChanged: (values) => change(values.single),
          ),
        ),
      ],
    );

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xff374964), Color(0xffa97876)],
              ),
            ),
            child: Container(
              margin: const EdgeInsets.all(12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: surface.withValues(alpha: opacity / 100),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.doViewToday,
                          style: TextStyle(
                            color: accent,
                            fontWeight: FontWeight.bold,
                            fontSize: compact ? 15 : 16,
                          ),
                        ),
                      ),
                      if (clock)
                        Text(
                          MaterialLocalizations.of(context).formatTimeOfDay(
                            TimeOfDay.now(),
                            alwaysUse24HourFormat:
                                MediaQuery.alwaysUse24HourFormatOf(context),
                          ),
                          style: TextStyle(color: text, fontSize: 12),
                        ),
                    ],
                  ),
                  SizedBox(height: compact ? 8 : 14),
                  Row(
                    children: [
                      Icon(Icons.circle_outlined, color: accent, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l10n.reviewStep3Title,
                          style: TextStyle(
                            color: text,
                            fontSize: compact ? 13.5 : 15,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          tones(
            l10n.widgetBackground,
            colors.background,
            (tone) => _save(background: tone),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.widgetOpacity,
                  style: theme.textTheme.titleMedium,
                ),
              ),
              Text('$opacity%'),
            ],
          ),
          Semantics(
            label: l10n.widgetOpacity,
            child: Slider(
              value: opacity.toDouble(),
              max: 100,
              divisions: 100,
              semanticFormatterCallback: (v) => '${v.round()}%',
              onChanged: (value) =>
                  setState(() => _dragOpacity = value.round()),
              onChangeEnd: (value) async {
                await _save(opacity: value.round());
                if (mounted && _dragOpacity == value.round()) {
                  setState(() => _dragOpacity = null);
                }
              },
            ),
          ),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            children: [Text(l10n.widgetTransparent), Text(l10n.widgetSolid)],
          ),
          const SizedBox(height: 16),
          tones(
            l10n.widgetForeground,
            colors.foreground,
            (tone) => _save(foreground: tone),
          ),
          if (opacity < 75 || colors.foreground != WidgetTone.auto)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                opacity >= 75
                    ? l10n.widgetContrastOverride
                    : l10n.widgetContrastHint,
                style: theme.textTheme.bodySmall,
              ),
            ),
          TextButton(
            onPressed: () => _save(
              background: WidgetTone.auto,
              foreground: WidgetTone.auto,
              opacity: 100,
            ),
            child: Text(l10n.widgetResetColors),
          ),
        ],
      ),
    );
  }
}
