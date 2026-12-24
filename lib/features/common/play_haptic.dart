import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/haptic_feedback.dart';
import '../settings/settings_controller.dart';

bool _completionHapticPlayed = false;

/// Plays the completion haptic, unless the gesture that started this
/// completion already did (see [completeAfterHaptic]).
void playCompletionHaptic(WidgetRef ref) {
  if (!_completionHapticPlayed) playHaptic(ref, HapticCue.taskCompleted);
}

/// Runs [complete] for a control that played the completion haptic itself
/// when it was tapped, so the completion does not play it again.
void completeAfterHaptic(VoidCallback complete) {
  _completionHapticPlayed = true;
  try {
    // The completion decides about its haptic before its first await.
    complete();
  } finally {
    _completionHapticPlayed = false;
  }
}

void playHaptic(WidgetRef ref, HapticCue cue) {
  if (ref.read(hapticsEnabledProvider)) {
    unawaited(ref.read(playHapticCueProvider)(cue));
  }
}
