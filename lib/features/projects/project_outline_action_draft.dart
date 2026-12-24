import 'package:flutter/widgets.dart';

/// An unfinished desktop outline action. The project screen owns it so
/// switching to the card layout preserves the title and any pending save.
class ProjectOutlineActionDraft extends ChangeNotifier {
  final title = TextEditingController();
  String? _sectionId;
  bool _open = false;
  bool _saving = false;
  bool _failed = false;
  bool _disposed = false;

  String? get sectionId => _sectionId;
  bool get isOpen => _open;
  bool get isSaving => _saving;
  bool get failed => _failed;

  /// Returns whether the requested destination could be opened.
  bool open(String? sectionId) {
    if (_saving) return false;
    if (_open && _sectionId == sectionId) return true;
    if (_open && title.text.trim().isNotEmpty) return false;
    _sectionId = sectionId;
    _open = true;
    _failed = false;
    notifyListeners();
    return true;
  }

  void close() {
    if (!_open) return;
    _open = false;
    _sectionId = null;
    _failed = false;
    title.clear();
    notifyListeners();
  }

  void clearError() {
    if (!_failed) return;
    _failed = false;
    notifyListeners();
  }

  /// Runs [save] for the open destination, once at a time. Returns whether
  /// the draft was saved and closed.
  Future<bool> submit(Future<void> Function(String? sectionId) save) async {
    if (!_open || _saving) return false;
    final sectionId = _sectionId;
    _saving = true;
    _failed = false;
    notifyListeners();

    bool saved;
    try {
      await save(sectionId);
      saved = true;
    } catch (_) {
      saved = false;
    }
    if (_disposed) return false;
    _saving = false;
    _failed = !saved && _open;
    if (saved && _open) {
      close();
      return true;
    }
    notifyListeners();
    return false;
  }

  @override
  void dispose() {
    _disposed = true;
    title.dispose();
    super.dispose();
  }
}
