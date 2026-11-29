# Keep only the integration_test JVM result bridge for release instrumentation.
# Applied exclusively when -PnativeTestBuildType=release; notification/calendar
# plugins retain the production shrinking rules exercised by the regression.
-keep class dev.flutter.plugins.integration_test.** { *; }
# Instrumentation is loaded by name, and FlutterTestRunner reflects @Rule
# fields. Preserve the test harness in both APKs, without changing app adapters.
-keep class androidx.test.** { *; }
-keep class org.junit.** { *; }
-keep class app.cleartray.NativeReleaseTest { *; }

# Native icon tests call this public adapter directly in the minified APK.
-keep class app.cleartray.AppIconManager { *; }
-keep class app.cleartray.AppIconManagerTest { *; }
-keep class app.cleartray.MicrosoftTodoAuthTest { *; }

# Widget layout tests inflate the provider’s RemoteViews in the minified APK.
-keep class app.cleartray.TodayWidgetProvider { *; }
-keep class app.cleartray.TodayWidgetProvider$* { *; }
-keep class app.cleartray.TodayWidgetProviderTest { *; }
-keep class app.cleartray.TodayWidgetActions { *; }
-keep class app.cleartray.TodayWidgetActions$* { *; }
-keep class app.cleartray.R$id { *; }
-keep class app.cleartray.R$layout { *; }
-keep class app.cleartray.R$string { *; }

# Native tests exercise the Inbox widget's durable acknowledgment and Undo.
-keep class app.cleartray.InboxListActions { *; }
-keep class app.cleartray.InboxListActions$* { *; }
-keep class app.cleartray.InboxListActionsTest { *; }

# Compact Inbox layout tests exercise the provider's rendered RemoteViews.
-keep class app.cleartray.InboxListWidgetProvider { *; }
-keep class app.cleartray.InboxListWidgetProvider$* { *; }
-keep class app.cleartray.InboxListWidgetLayoutTest { *; }
-keep class app.cleartray.CleartrayInboxWidgetProvider { *; }
-keep class app.cleartray.InboxFontScaleJob { *; }
-keep class app.cleartray.InboxFontScaleJob$* { *; }
