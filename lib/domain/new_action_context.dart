/// Which context a next action added to a Project gets (ADR 0027).
///
/// What the person chose or typed wins, including a choice of no context.
/// Otherwise the Project's default context applies. Every place that adds a
/// next action to a Project passes one of these to `AddProjectNextAction`,
/// so the rule lives here only.
final class NewActionContext {
  /// Nothing was chosen: the Project's default context, or [fallback] when
  /// the Project has none.
  const NewActionContext.byDefault({this.fallback})
    : isChosen = false,
      _chosen = null;

  /// The person chose [contextId], or no context at all (null).
  const NewActionContext.chosen(String? contextId)
    : isChosen = true,
      _chosen = contextId,
      fallback = null;

  final bool isChosen;
  final String? _chosen;
  final String? fallback;

  /// This choice, unless an `@context` was typed ([typedContextId]), which
  /// beats it.
  NewActionContext orTyped(String? typedContextId) => typedContextId == null
      ? this
      : NewActionContext.chosen(typedContextId);

  /// The context id to file the action under in a Project whose default is
  /// [projectDefault].
  String? resolve(String? projectDefault) =>
      isChosen ? _chosen : projectDefault ?? fallback;
}
