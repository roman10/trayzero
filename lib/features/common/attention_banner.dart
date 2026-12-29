import 'package:material_ui/material_ui.dart';

/// How urgent an [AttentionBanner] is.
enum AttentionTone {
  /// Something is broken and needs fixing (error container).
  problem,

  /// Nothing is wrong yet; an optional next step (secondary container).
  invitation,
}

/// Card for the single most important thing needing the user's attention,
/// with a one-tap action.
class AttentionBanner extends StatelessWidget {
  const AttentionBanner({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    required this.actionLabel,
    required this.onAction,
    this.tone = AttentionTone.problem,
  });

  final IconData icon;
  final String title;
  final String body;
  final String actionLabel;
  final VoidCallback onAction;
  final AttentionTone tone;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (background, foreground) = switch (tone) {
      AttentionTone.problem => (scheme.errorContainer, scheme.onErrorContainer),
      AttentionTone.invitation => (
        scheme.secondaryContainer,
        scheme.onSecondaryContainer,
      ),
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
          child: Row(
            children: [
              Icon(icon, color: foreground),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: foreground,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(body, style: TextStyle(color: foreground)),
                  ],
                ),
              ),
              TextButton(
                onPressed: onAction,
                style: TextButton.styleFrom(
                  foregroundColor: foreground,
                  minimumSize: const Size(48, 48),
                ),
                child: Text(actionLabel),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
