import 'package:flutter_appauth/flutter_appauth.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../core/microsoft_todo_gateway.dart';

/// Native AppAuth handles the browser, redirect state and PKCE exchange.
/// The short-lived access token stays in memory for this import only.
class MicrosoftTodoAuth {
  /// Public application identifier; this is not a credential. An explicit empty
  /// build override disables the importer for distributions that omit it.
  static const configuredClientId = String.fromEnvironment(
    'MICROSOFT_TODO_CLIENT_ID',
    defaultValue: 'a17f0981-ccba-4ff6-9445-2e09297f88c8',
  );

  MicrosoftTodoAuth({required this.clientId, FlutterAppAuth? appAuth})
    : _appAuth = appAuth ?? const FlutterAppAuth();

  final String clientId;
  final FlutterAppAuth _appAuth;

  /// Dev and QA builds coexist with the store app under their own IDs. A
  /// distinct scheme keeps one install from intercepting the other's login;
  /// it matches `appAuthRedirectScheme` in android/app/build.gradle.kts.
  static String redirectUriFor(String packageName) =>
      packageName == 'app.cleartray'
      ? 'app.cleartray.microsoft://oauth/callback'
      : 'app.cleartray.microsoft.debug://oauth/callback';
  static const scope = 'https://graph.microsoft.com/Tasks.Read';

  Future<String?> authorize() async {
    if (clientId.trim().isEmpty) {
      throw const MicrosoftTodoException(MicrosoftTodoFailure.unavailable);
    }
    try {
      final app = await PackageInfo.fromPlatform();
      final response = await _appAuth.authorizeAndExchangeCode(
        AuthorizationTokenRequest(
          clientId,
          redirectUriFor(app.packageName),
          serviceConfiguration: const AuthorizationServiceConfiguration(
            authorizationEndpoint:
                'https://login.microsoftonline.com/common/oauth2/v2.0/authorize',
            tokenEndpoint:
                'https://login.microsoftonline.com/common/oauth2/v2.0/token',
          ),
          scopes: const [scope],
          promptValues: const ['select_account'],
          externalUserAgent:
              ExternalUserAgent.ephemeralAsWebAuthenticationSession,
        ),
      );
      return response.accessToken;
    } on FlutterAppAuthUserCancelledException {
      throw const MicrosoftTodoException(MicrosoftTodoFailure.cancelled);
    } catch (_) {
      // Never propagate platform error details, which can include tokens/URLs.
      throw const MicrosoftTodoException(MicrosoftTodoFailure.signIn);
    }
  }
}
