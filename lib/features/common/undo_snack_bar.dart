import 'dart:collection';

import 'package:flutter/material.dart';

import '../../core/platform_capabilities.dart';
import '../../l10n/gen/app_localizations.dart';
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
/// While the snackbar is on screen its Undo can also be triggered with ⌘Z /
/// Ctrl+Z on desktop (see [AppUndoShortcuts]).
SnackBar undoSnackBar(
  BuildContext context, {
  required String message,
  VoidCallback? onUndo,
}) {
  final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
  final offer = onUndo == null ? null : _UndoOffer(onUndo);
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
