import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What the platform side of the AI assistant connector reports (ADR 0023).
/// This is the `app.trayzero/assistant` method channel; the native side owns
/// the socket's folder, the helper and the menu bar or tray item.
final class AssistantPlatformState {
  const AssistantPlatformState({
    required this.enabled,
    this.backgroundLaunch = false,
    this.socketPath,
    this.helperPath,
    this.available = false,
    this.unavailableReason,
  });

  factory AssistantPlatformState.fromMap(Map<Object?, Object?> map) =>
      AssistantPlatformState(
        enabled: map['enabled'] == true,
        backgroundLaunch: map['backgroundLaunch'] == true,
        socketPath: map['socketPath'] as String?,
        helperPath: map['helperPath'] as String?,
        available: map['available'] == true,
        unavailableReason: map['unavailableReason'] as String?,
      );

  /// The person turned AI assistants on.
  final bool enabled;

  /// This process was started by the helper, with no window (ADR 0023 §2).
  final bool backgroundLaunch;

  /// Where the app listens; null until the platform can provide one.
  final String? socketPath;

  /// The installed `trayzero-mcp` helper, for the setup commands.
  final String? helperPath;

  /// False when this build cannot host the connector, such as an ad-hoc
  /// signed macOS build without the App Group; [unavailableReason] says why,
  /// as a stable code: `helperMissing`, `socketPathTooLong`; on macOS also
  /// `notTeamSigned` and `appTranslocated`; on Linux `unsupportedPackage`; on
  /// Linux and Windows `noPrivateFolder`.
  final bool available;
  final String? unavailableReason;

  /// Whether the app should be listening.
  bool get shouldListen => enabled && available && socketPath != null;
}

/// The platform side of the connector: settings it owns, and the menu bar
/// or tray item it shows. Each call is best effort.
abstract interface class AssistantPlatform {
  /// False on platforms without a connector (phones, and desktops not yet
  /// supported): then nothing else is called.
  bool get supported;

  Future<AssistantPlatformState> getState();
  Future<AssistantPlatformState> setEnabled(bool enabled);

  /// The live connections and the names of the apps using them.
  Future<void> setConnections(int count, List<String> clients);

  /// Brings the app forward, also after a background launch.
  Future<void> showWindow();

  /// Already-localized menu bar text. [inUse] holds `{clients}` where native
  /// puts the app names, e.g. "Trayzero · in use by {clients}".
  Future<void> setStatusLabels({
    required String inUse,
    required String open,
    required String quit,
  });
}

/// For platforms without a connector.
final class UnsupportedAssistantPlatform implements AssistantPlatform {
  const UnsupportedAssistantPlatform();

  static const _off = AssistantPlatformState(enabled: false);

  @override
  bool get supported => false;
  @override
  Future<AssistantPlatformState> getState() async => _off;
  @override
  Future<AssistantPlatformState> setEnabled(bool enabled) async => _off;
  @override
  Future<void> setConnections(int count, List<String> clients) async {}
  @override
  Future<void> showWindow() async {}
  @override
  Future<void> setStatusLabels({
    required String inUse,
    required String open,
    required String quit,
  }) async {}
}

/// One connection from the helper: raw bytes both ways.
abstract interface class AssistantConnection {
  Stream<List<int>> get input;
  StreamSink<List<int>> get output;
}

/// A bound local endpoint accepting helper connections.
abstract interface class AssistantEndpoint {
  Stream<AssistantConnection> get connections;
  Future<void> close();
}

/// Binds the user-only local endpoint the helper connects to: a Unix domain
/// socket on every desktop, Windows included.
abstract interface class AssistantTransport {
  Future<AssistantEndpoint> bind(String address);
}

/// Whether phones list Settings › AI assistants. The phone screen sends
/// people to the desktop app, so this is a kill switch: turn it off if the
/// desktop download goes away, rather than pointing people at an app they
/// can't get.
const bool kAssistantsOnPhones = true;

final assistantPlatformProvider = Provider<AssistantPlatform>(
  (ref) => const UnsupportedAssistantPlatform(),
);

final assistantTransportProvider = Provider<AssistantTransport>(
  (ref) => throw UnimplementedError('Override at bootstrap'),
);
