import 'package:flutter/foundation.dart';

enum _AddedByKind { anyone, me, assistants, app }

/// The "Added by" choice on Next actions, Inbox and Projects: everyone's
/// rows, the person's own, every AI assistant's, or one assistant's
/// (ADR 0023 §7). `addedBy` on an Item or Project is null for the person.
///
/// Each page keeps its own choice, for the session only, and offers it only
/// while it lists something an assistant added ([assistantsIn]).
@immutable
class AddedByFilter {
  const AddedByFilter._(this._kind, [this.app]);

  /// The assistant recorded as [name] ("Claude Code").
  const AddedByFilter.app(String name) : this._(_AddedByKind.app, name);

  /// Everything: the filter is off.
  static const anyone = AddedByFilter._(_AddedByKind.anyone);

  /// Only what the person added.
  static const me = AddedByFilter._(_AddedByKind.me);

  /// Only what any assistant added.
  static const assistants = AddedByFilter._(_AddedByKind.assistants);

  final _AddedByKind _kind;

  /// The one assistant chosen, or null for the other choices.
  final String? app;

  bool get isAnyone => _kind == _AddedByKind.anyone;
  bool get isMe => _kind == _AddedByKind.me;

  /// Only assistants' rows show: all of theirs, or one assistant's.
  bool get isAssistants =>
      _kind == _AddedByKind.assistants || _kind == _AddedByKind.app;

  bool matches(String? addedBy) => switch (_kind) {
    _AddedByKind.anyone => true,
    _AddedByKind.me => addedBy == null,
    _AddedByKind.assistants => addedBy != null,
    _AddedByKind.app => addedBy == app,
  };

  /// This choice while the page's rows come from [assistants], or [anyone]
  /// once it has nothing left to tell apart: no assistant's rows remain, or
  /// none of the chosen assistant's.
  AddedByFilter within(List<String> assistants) =>
      assistants.isEmpty ||
          (_kind == _AddedByKind.app && !assistants.contains(app))
      ? anyone
      : this;

  @override
  bool operator ==(Object other) =>
      other is AddedByFilter && other._kind == _kind && other.app == app;

  @override
  int get hashCode => Object.hash(_kind, app);
}

/// The assistants named in [addedBy], each once, by name.
List<String> assistantsIn(Iterable<String?> addedBy) =>
    addedBy.nonNulls.toSet().toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
