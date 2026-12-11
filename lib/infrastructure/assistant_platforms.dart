import 'dart:async';
import 'dart:ffi';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/assistant_platform.dart';

/// Whether AI assistants are offered on Windows (ADR 0023). Off until a
/// Windows CI run and a check by hand on a Windows computer have passed: that
/// code was written without either. To try it, build with
/// `--dart-define=TRAYZERO_WINDOWS_ASSISTANTS=true`. To release it, replace
/// this with `true`. Nothing native has a switch of its own: without this the
/// setting cannot be turned on, and the helper then says it is off.
const assistantsReadyOnWindows = bool.fromEnvironment(
  'TRAYZERO_WINDOWS_ASSISTANTS',
);

/// The native side owns the setting, the socket path, the helper and the menu
/// bar or tray item (ADR 0023 §2), over `app.trayzero/assistant`.
final class MethodChannelAssistantPlatform implements AssistantPlatform {
  const MethodChannelAssistantPlatform([
    this._channel = const MethodChannel('app.trayzero/assistant'),
  ]);

  final MethodChannel _channel;

  @override
  bool get supported => true;

  Future<AssistantPlatformState> _state(String method, [Object? args]) async {
    final map = await _channel.invokeMapMethod<Object?, Object?>(method, args);
    if (map == null) throw StateError('$method returned nothing');
    return AssistantPlatformState.fromMap(map);
  }

  @override
  Future<AssistantPlatformState> getState() => _state('getState');

  @override
  Future<AssistantPlatformState> setEnabled(bool enabled) =>
      _state('setEnabled', enabled);

  @override
  Future<void> setConnections(int count, List<String> clients) =>
      _channel.invokeMethod<void>('setConnections', {
        'count': count,
        'clients': clients,
      });

  @override
  Future<void> showWindow() => _channel.invokeMethod<void>('showWindow');

  @override
  Future<void> setStatusLabels({
    required String inUse,
    required String open,
    required String quit,
  }) => _channel.invokeMethod<void>('setStatusLabels', {
    'inUse': inUse,
    'open': open,
    'quit': quit,
  });
}

/// A Unix domain socket, reachable by the current user only, because its
/// folder is: the App Group container on macOS, a folder native makes private
/// on Linux and Windows. Linux also checks who connects.
final class UnixSocketAssistantTransport implements AssistantTransport {
  const UnixSocketAssistantTransport();

  @override
  Future<AssistantEndpoint> bind(String address) async {
    // A socket file left by a previous run refuses the bind.
    if (FileSystemEntity.typeSync(address, followLinks: false) !=
        FileSystemEntityType.notFound) {
      await File(address).delete();
    }
    final server = await ServerSocket.bind(
      InternetAddress(address, type: InternetAddressType.unix),
      0,
    );
    return _UnixEndpoint(server, address);
  }
}

final class _UnixEndpoint implements AssistantEndpoint {
  _UnixEndpoint(this._server, this._address);

  final ServerSocket _server;
  final String _address;

  @override
  Stream<AssistantConnection> get connections => _server
      .where((socket) {
        if (!Platform.isLinux || _isFromCurrentUser(socket)) return true;
        socket.destroy();
        return false;
      })
      .map(_SocketConnection.new);

  @override
  Future<void> close() async {
    await _server.close();
    try {
      await File(_address).delete();
    } on FileSystemException {
      // Already gone.
    }
  }
}

final int _currentUser = DynamicLibrary.process()
    .lookupFunction<Uint32 Function(), int Function()>('geteuid')();

/// Linux: whether the process at the other end of a Unix [socket] runs as
/// this user, from the kernel's `SO_PEERCRED`.
bool _isFromCurrentUser(Socket socket) {
  // struct ucred { pid_t pid; uid_t uid; gid_t gid; }
  final credentials = Uint8List(12);
  const solSocket = 1, soPeerCred = 17;
  try {
    final read = socket.getRawOption(
      RawSocketOption(solSocket, soPeerCred, credentials),
    );
    return ByteData.sublistView(read).getUint32(4, Endian.host) ==
        _currentUser;
  } on SocketException {
    // Gone already, or unknown: not let in.
    return false;
  }
}

/// The connector's platform and transport (ADR 0023).
List<Override> assistantOverrides() => [
  if (Platform.isMacOS ||
      Platform.isLinux ||
      (Platform.isWindows && assistantsReadyOnWindows)) ...[
    assistantPlatformProvider.overrideWithValue(
      const MethodChannelAssistantPlatform(),
    ),
    assistantTransportProvider.overrideWithValue(
      const UnixSocketAssistantTransport(),
    ),
  ],
];

final class _SocketConnection implements AssistantConnection {
  _SocketConnection(this._socket) {
    // A client that vanishes mid-reply fails the write; the session ends
    // through [input].
    _socket.done.ignore();
  }
  final Socket _socket;

  @override
  Stream<List<int>> get input => _socket;

  @override
  StreamSink<List<int>> get output => _socket;
}
