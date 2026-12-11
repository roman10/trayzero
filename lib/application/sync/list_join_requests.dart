import '../../core/clock.dart';
import '../../data/sync/space_pairing.dart';
import '../../domain/sync/pairing.dart';
import 'joined_space.dart';

/// Devices asking to join this device's sync space (ADR 0020 §7), oldest
/// first. Empty when sync is off.
final class ListJoinRequests {
  const ListJoinRequests({required JoinedSpaces spaces, required Clock clock})
    : _spaces = spaces,
      _clock = clock;

  final JoinedSpaces _spaces;
  final Clock _clock;

  Future<List<PairingRequest>> call() async {
    final joined = await _spaces.open();
    if (joined == null) return const [];
    return SpacePairing(
      joined.storage,
      spaceId: joined.spaceId,
    ).openRequests(_clock.now());
  }
}
