import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/platform_capabilities.dart';
import '../../l10n/gen/app_localizations.dart';
import 'play_haptic.dart';

/// The round "mark done" control on an item card.
///
/// The visible ring is [diameter] wide, but the widget is a [targetSize]
/// square that captures taps across all of it, meeting the 48dp minimum touch
/// target. Tapping plays the completion haptic, fills the ring, shows a check,
/// then calls [onComplete] after [feedbackDuration] so the confirmation is
/// seen before the item leaves the list.
class CompleteCircle extends ConsumerStatefulWidget {
  const CompleteCircle({
    required this.title,
    required this.onComplete,
    this.ringDiameter = diameter,
    this.tapTarget = targetSize,
    this.color,
    super.key,
  });

  static const double diameter = 24;
  static const double targetSize = 48;
  static const Duration feedbackDuration = Duration(milliseconds: 180);

  /// Title of the item being completed, for the accessibility label.
  final String title;
  final VoidCallback onComplete;

  /// The ring and its tap target. Dense desktop rows use a smaller pair.
  final double ringDiameter;
  final double tapTarget;

  /// The ring's colour before it is tapped; the theme's outline when null
  /// (a Calendar item's ring is the Calendar colour).
  final Color? color;

  @override
  ConsumerState<CompleteCircle> createState() => _CompleteCircleState();
}

class _CompleteCircleState extends ConsumerState<CompleteCircle> {
  bool _completing = false;

  Future<void> _complete() async {
    if (_completing) return;
    // Captured before the delay: the card may be rebuilt away meanwhile, but
    // the completion the user asked for must still happen.
    final onComplete = widget.onComplete;
    playCompletionHaptic(ref);
    setState(() => _completing = true);
    await Future<void>.delayed(CompleteCircle.feedbackDuration);
    completeAfterHaptic(onComplete);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ringColor = _completing
        ? scheme.primary
        : widget.color ?? scheme.outline;
    final ring = SizedBox.square(
      dimension: widget.tapTarget,
      child: Center(
        child: AnimatedContainer(
          duration: CompleteCircle.feedbackDuration,
          width: widget.ringDiameter,
          height: widget.ringDiameter,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _completing ? scheme.primary : Colors.transparent,
            border: Border.all(color: ringColor, width: 1.5),
          ),
          child: _completing
              ? Icon(
                  Icons.check,
                  size: widget.ringDiameter * 2 / 3,
                  color: scheme.onPrimary,
                )
              : null,
        ),
      ),
    );
    return Semantics(
      label: AppLocalizations.of(context).markItemDone(widget.title),
      button: true,
      child: isDesktop
          ? InkWell(
              customBorder: const CircleBorder(),
              onTap: _complete,
              child: ring,
            )
          : GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _complete,
              child: ring,
            ),
    );
  }
}
