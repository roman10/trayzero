import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/appearance_controller.dart';
import '../features/assistant/assistant_approval.dart';
import '../features/capture/menu_bar_capture.dart';
import '../features/capture/share_intent_listener.dart';
import '../features/common/desktop_text_size.dart';
import '../features/common/notification_permission_refresher.dart';
import '../features/common/time_sensitive_items_refresher.dart';
import '../features/common/review_prompt_host.dart';
import '../features/common/undo_snack_bar.dart';
import '../features/common/window_title_bar.dart';
import '../features/settings/settings_controller.dart';
import '../l10n/gen/app_localizations.dart';
import 'android_system_bars.dart';
import 'app_keyboard_shortcuts.dart';
import 'locale_resolution.dart';
import 'router.dart';
import 'theme.dart';

class TrayzeroApp extends ConsumerWidget {
  const TrayzeroApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final appearance = ref.watch(appearanceProvider);
    final localeOverride = ref.watch(localeOverrideProvider);
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appName,
      debugShowCheckedModeBanner: false,
      themeMode: appearance.mode.themeMode,
      theme: AppTheme.light(palette: appearance.palette),
      darkTheme: AppTheme.dark(palette: appearance.palette),
      routerConfig: router,
      // Non-null forces that language; null falls through to the device-locale
      // resolution in localeListResolutionCallback below.
      locale: localeOverride,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: appSupportedLocales,
      localeListResolutionCallback: (deviceLocales, supportedLocales) =>
          resolveAppLocale(deviceLocales ?? const <Locale>[]),
      builder: (context, child) {
        final app = TimeSensitiveItemsRefresher(
          child: NotificationPermissionRefresher(
            child: ShareIntentListener(
              onSharedProject: (shared) =>
                  router.push('/import/shared', extra: shared),
              child: AppKeyboardShortcuts(
                router: router,
                child: AppUndoShortcuts(
                  child: ReviewPromptHost(
                    router: router,
                    child: AssistantApprovalHost(
                      router: router,
                      child: MenuBarCaptureBridge(
                        child: child ?? const SizedBox.shrink(),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        return AndroidSystemBars(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          child: DesktopTextSize(child: TitleBarScope(child: app)),
        );
      },
    );
  }
}
