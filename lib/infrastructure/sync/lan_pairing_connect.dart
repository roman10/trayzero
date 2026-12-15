import 'dart:io';

/// iOS can reject the first socket while Local Network access is pending.
/// Only retry opening the connection, before sending the one-use invitation.
Future<T> openIosPairingConnection<T>(Future<T> Function() open) async {
  const hostUnreachable = 65; // Darwin EHOSTUNREACH
  const delays = [
    Duration(milliseconds: 500),
    Duration(seconds: 1),
    Duration(seconds: 2),
  ];
  for (var attempt = 0; ; attempt++) {
    try {
      return await open();
    } on SocketException catch (error) {
      if (error.osError?.errorCode != hostUnreachable ||
          attempt >= delays.length) {
        rethrow;
      }
      await Future<void>.delayed(delays[attempt]);
    }
  }
}
