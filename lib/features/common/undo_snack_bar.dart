import 'dart:collection';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/platform_capabilities.dart';
import '../../l10n/gen/app_localizations.dart';
import 'adaptive_fab.dart';
import 'keyboard_shortcut_actions.dart';

/// A dismissible snackbar with an "Undo" action and the standard 5 s window.
/// A null [onUndo] gives a plain message with no action.
///
/// `persist: false` because Flutter otherwise keeps any snackbar with an
/// action on screen until dismissed. The overflow threshold is divided by the
/// text scale: SnackBar measures the action label at 1x, so at large text (or
/// a long translation such as German "Rückgängig") the action would overflow
/// its row instead of wrapping below the message.
///
/// At large text the stock layout can still run off both the side and the top
/// of a phone's screen, so [_LargeTextUndoContent] replaces it there.
///
/// While the snackbar is on screen its Undo can also be triggered with ⌘Z /
/// Ctrl+Z on desktop (see [AppUndoShortcuts]).
SnackBar undoSnackBar(
  BuildContext context, {
  required String message,
  VoidCallback? onUndo,
}) {
  final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
  final offer = onUndo == null ? null : _UndoOffer(onUndo);
  if (scale > adaptiveFabMaxTextScale) {
    final content = _LargeTextUndoContent(message: message, offer: offer);
    return SnackBar(
      content: offer == null
          ? content
          : _UndoOfferScope(offer: offer, child: content),
      padding: _LargeTextUndoContent.padding,
      persist: false,
      duration: const Duration(seconds: 5),
    );
  }
  return SnackBar(
    content: offer == null
        ? Text(message)
        : _UndoOfferScope(offer: offer, child: Text(message)),
    showCloseIcon: true,
    persist: false,
    duration: const Duration(seconds: 5),
    actionOverflowThreshold: (0.25 / (scale < 1 ? 1 : scale)).clamp(0.0, 1.0),
    action: offer == null
        ? null
        : SnackBarAction(
            label: AppLocalizations.of(context).undo,
            onPressed: offer.trigger,
          ),
  );
}

/// The message with its Undo and close buttons, for large text: the buttons sit
/// below the message, or beside it where the snackbar is wide for the text size.
///
/// The Undo label wraps rather than pushing the close button off the side. The
/// height is capped so the snackbar fits above the Capture button and the
/// navigation bar; a message too long for that scrolls, and the buttons stay
/// in place.
class _LargeTextUndoContent extends StatelessWidget {
  const _LargeTextUndoContent({required this.message, required this.offer});

  final String message;
  final _UndoOffer? offer;

  static const _verticalPadding = 14.0;

  /// The message adds its own end padding, so the buttons can use that width.
  static const padding = EdgeInsetsDirectional.only(
    start: 16,
    end: 4,
    top: _verticalPadding,
    bottom: _verticalPadding,
  );

  /// Width, per unit of text scale, from which the buttons fit beside the
  /// message.
  static const _inlineWidth = 300.0;

  /// Height of the Capture button with its margin, the navigation bar, and the
  /// snackbar's own margins and padding.
  static const _reservedHeight = 72 + 80 + 15 + 2 * _verticalPadding;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final available =
        media.size.height -
        media.viewPadding.top -
        math.max(media.viewPadding.bottom, media.viewInsets.bottom) -
        _reservedHeight;
    // Never less than a two-line Undo label with its button padding.
    final minHeight = 2 * media.textScaler.scale(20) + 8;
    final maxHeight = math.max(available, minHeight);
    final inlineWidth = _inlineWidth * media.textScaler.scale(14) / 14;
    final offer = this.offer;
    final text = ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: SingleChildScrollView(
        padding: const EdgeInsetsDirectional.only(end: 12),
        child: Text(message),
      ),
    );
    final undo = offer == null
        ? null
        : SnackBarAction(
            label: AppLocalizations.of(context).undo,
            onPressed: offer.trigger,
          );
    final close = IconButton(
      icon: const Icon(Icons.close),
      color: Theme.of(context).colorScheme.onInverseSurface,
      tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
      onPressed: () => ScaffoldMessenger.of(
        context,
      ).hideCurrentSnackBar(reason: SnackBarClosedReason.dismiss),
    );
    return LayoutBuilder(
      builder: (context, constraints) => constraints.maxWidth >= inlineWidth
          ? Row(
              children: [
                Expanded(child: text),
                ?undo,
                close,
              ],
            )
          : ConstrainedBox(
              constraints: BoxConstraints(maxHeight: maxHeight),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Flexible(child: text),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (undo != null) Flexible(child: undo),
                      close,
                    ],
                  ),
                ],
              ),
            ),
    );
  }
}

/// One Undo, run at most once whether from its button or the shortcut.
class _UndoOffer {
  _UndoOffer(this._onUndo);

  final VoidCallback _onUndo;
  bool _done = false;

  void trigger() {
    if (_done) return;
    _done = true;
    _visibleUndoOffers.remove(this);
    _onUndo();
  }
}

/// Undo offers whose snackbar is on screen, oldest first, each with the
/// snackbar states showing it (one per Scaffold the messenger shows it in).
final _visibleUndoOffers =
    LinkedHashMap<_UndoOffer, Set<_UndoOfferScopeState>>.identity();

/// Whether an Undo snackbar is on screen whose action has not run yet.
bool get hasVisibleUndo => _visibleUndoOffers.isNotEmpty;

/// Runs the most recent on-screen Undo and dismisses its snackbar the way its
/// button would. Returns false when nothing can be undone.
bool undoMostRecent() {
  if (_visibleUndoOffers.isEmpty) return false;
  final MapEntry(key: offer, value: scopes) = _visibleUndoOffers.entries.last;
  final scope = scopes.firstOrNull;
  // Closing with `action` is what tells callers (e.g. delete) that Undo ran.
  if (scope != null && scope.mounted) {
    ScaffoldMessenger.maybeOf(
      scope.context,
    )?.hideCurrentSnackBar(reason: SnackBarClosedReason.action);
  }
  offer.trigger();
  return true;
}

class _UndoOfferScope extends StatefulWidget {
  const _UndoOfferScope({required this.offer, required this.child});

  final _UndoOffer offer;
  final Widget child;

  @override
  State<_UndoOfferScope> createState() => _UndoOfferScopeState();
}

class _UndoOfferScopeState extends State<_UndoOfferScope> {
  @override
  void initState() {
    super.initState();
    if (!widget.offer._done) {
      _visibleUndoOffers.putIfAbsent(widget.offer, () => {}).add(this);
    }
  }

  @override
  void dispose() {
    final scopes = _visibleUndoOffers[widget.offer];
    if (scopes != null && scopes.remove(this) && scopes.isEmpty) {
      _visibleUndoOffers.remove(widget.offer);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Undo the most recent app action that still shows an Undo snackbar.
class UndoAppActionIntent extends Intent {
  const UndoAppActionIntent();
}

/// Binds ⌘Z / Ctrl+Z to [UndoAppActionIntent] on desktop. Text fields keep
/// their own undo: the shortcut is ignored while one has focus. Mount once
/// above the app's pages; on phones and tablets it adds nothing.
class AppUndoShortcuts extends StatelessWidget {
  const AppUndoShortcuts({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!isDesktop) return child;
    return Shortcuts(
      shortcuts: {
        undoShortcut(Theme.of(context).platform): const UndoAppActionIntent(),
      },
      child: Actions(
        actions: {UndoAppActionIntent: _UndoAppAction()},
        child: child,
      ),
    );
  }
}

class _UndoAppAction extends Action<UndoAppActionIntent> {
  @override
  bool isEnabled(UndoAppActionIntent intent) =>
      hasVisibleUndo && !_editingText();

  @override
  Object? invoke(UndoAppActionIntent intent) => undoMostRecent();

  static bool _editingText() {
    final context = FocusManager.instance.primaryFocus?.context;
    return context != null &&
        (context.widget is EditableText ||
            context.findAncestorStateOfType<EditableTextState>() != null);
  }
}
