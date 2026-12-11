import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The most recent completed lists sync on this installation.
abstract interface class SyncHistory {
  DateTime? lastSuccess(String spaceId, String deviceId);
  Future<void> record(String spaceId, String deviceId, DateTime time);
  Future<void> clear();
}

final syncHistoryProvider = Provider<SyncHistory?>((ref) => null);
