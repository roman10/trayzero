import 'dart:convert';
import 'dart:io';

import 'package:cleartray/core/secret_store.dart';

/// What Trayzero 1.0.12 saved and showed: a host with two paired devices.
/// Devices in use hold data in exactly this form.
final class ReleasedLan {
  ReleasedLan._(this._json);

  factory ReleasedLan.load() => ReleasedLan._(
    jsonDecode(
          File('test/fixtures/lan/released_1.0.12.json').readAsStringSync(),
        )
        as Map<String, Object?>,
  );

  final Map<String, Object?> _json;

  String _text(String name) => _json[name]! as String;
  Map<String, Object?> _peer(String name) =>
      _json[name]! as Map<String, Object?>;

  String get hostId => _text('hostId');
  String get fingerprint => _text('fingerprint');
  String get syncKey => _text('syncKey');
  String get code => _text('code');
  String get appLink => _text('appLink');
  String get bluetoothOnlyCode => _text('bluetoothOnlyCode');
  String get bluetoothService => _text('bluetoothService');
  String get hostLocation => _text('hostLocation');
  String get clientLocation => _text('clientLocation');

  /// The device that had finished a sync.
  String get peerId => _peer('synced')['peerId']! as String;
  String get credential => _peer('synced')['credential']! as String;

  /// The device that had only paired.
  String get otherPeerId => _peer('neverSynced')['peerId']! as String;
  String get otherCredential => _peer('neverSynced')['credential']! as String;

  /// The host's keystore entries by name.
  Map<String, String> get savedSecrets =>
      (_json['secrets']! as Map<String, Object?>).cast<String, String>();

  MemorySecretStore secrets() =>
      MemorySecretStore()..values.addAll(savedSecrets);
}
