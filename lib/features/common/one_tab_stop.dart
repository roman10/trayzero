import 'package:material_ui/material_ui.dart';

/// Tab order for a set of controls that act as one: Tab enters the group at
/// its first control, the next Tab leaves it, and the arrow keys move
/// between its members (they use geometry, not this order).
///
/// Wrap a list or a sidebar in [OneTabStop] instead of a plain
/// [FocusTraversalGroup], which would still stop at every member.
class OneTabStopPolicy extends ReadingOrderTraversalPolicy {
  @override
  Iterable<FocusNode> sortDescendants(
    Iterable<FocusNode> descendants,
    FocusNode currentNode,
  ) {
    final members = super.sortDescendants(descendants, currentNode).toList();
    if (members.isEmpty) return members;
    // Inside the group, Tab and Shift+Tab step past it; from elsewhere they
    // stop on its first control.
    return members.contains(currentNode) ? [currentNode] : [members.first];
  }
}

/// A [FocusTraversalGroup] that is a single Tab stop (see
/// [OneTabStopPolicy]).
class OneTabStop extends StatefulWidget {
  const OneTabStop({required this.child, super.key});

  final Widget child;

  @override
  State<OneTabStop> createState() => _OneTabStopState();
}

class _OneTabStopState extends State<OneTabStop> {
  final _policy = OneTabStopPolicy();

  @override
  Widget build(BuildContext context) =>
      FocusTraversalGroup(policy: _policy, child: widget.child);
}
