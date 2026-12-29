import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../application/providers.dart';
import '../../core/platform_capabilities.dart';
import '../../domain/entities/entities.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/pick_attachment_photo.dart';
import '../common/thumbnail_file_image.dart';

class AddProjectReferenceDialog extends ConsumerStatefulWidget {
  const AddProjectReferenceDialog({required this.project, super.key});

  final Project project;

  @override
  ConsumerState<AddProjectReferenceDialog> createState() =>
      _AddProjectReferenceDialogState();
}

class _AddProjectReferenceDialogState
    extends ConsumerState<AddProjectReferenceDialog> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _notes = TextEditingController();
  XFile? _photo;
  bool _saving = false;
  bool _pickingPhoto = false;
  bool _failed = false;

  bool get _busy => _saving || _pickingPhoto;

  @override
  void dispose() {
    _title.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto(ImageSource source) async {
    if (_busy) return;
    setState(() {
      _pickingPhoto = true;
      _failed = false;
    });
    try {
      final photo = await pickAttachmentPhoto(source);
      if (mounted && photo != null) setState(() => _photo = photo);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _pickingPhoto = false);
    }
  }

  Future<void> _save() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _failed = false;
    });
    try {
      final photo = _photo;
      await ref.read(addProjectReferenceProvider)(
        projectId: widget.project.id,
        title: _title.text,
        notes: _notes.text,
        photo: photo == null ? null : File(photo.path),
        photoName: photo?.name,
      );
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final photo = _photo;
    return PopScope(
      canPop: !_busy,
      child: AlertDialog(
        scrollable: true,
        title: Text(l10n.projectAddReference),
        content: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(widget.project.title),
              const SizedBox(height: 16),
              TextFormField(
                enabled: !_busy,
                controller: _title,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(labelText: l10n.titleLabel),
                validator: (value) =>
                    (value ?? '').trim().isEmpty ? l10n.titleRequired : null,
              ),
              const SizedBox(height: 12),
              TextField(
                enabled: !_busy,
                controller: _notes,
                textCapitalization: TextCapitalization.sentences,
                minLines: 2,
                maxLines: 4,
                decoration: InputDecoration(labelText: l10n.notesLabel),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  ActionChip(
                    avatar: const Icon(Icons.image_outlined, size: 18),
                    label: Text(l10n.attachmentPhoto),
                    onPressed: _busy
                        ? null
                        : () => _pickPhoto(ImageSource.gallery),
                  ),
                  if (!isDesktop)
                    ActionChip(
                      avatar: const Icon(Icons.camera_alt_outlined, size: 18),
                      label: Text(l10n.attachmentCamera),
                      onPressed: _busy
                          ? null
                          : () => _pickPhoto(ImageSource.camera),
                    ),
                ],
              ),
              if (photo != null)
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: Image(
                        image: ThumbnailFileImage(
                          File(photo.path),
                          pixelSize:
                              (48 * MediaQuery.devicePixelRatioOf(context))
                                  .ceil(),
                        ),
                        width: 48,
                        height: 48,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) =>
                            const Icon(Icons.broken_image_outlined, size: 48),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(photo.name)),
                    IconButton(
                      tooltip: l10n.remove,
                      onPressed: _busy
                          ? null
                          : () => setState(() => _photo = null),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              if (_failed)
                Semantics(
                  liveRegion: true,
                  child: Text(
                    l10n.saveError,
                    style: TextStyle(color: scheme.error),
                  ),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: _busy ? null : () => Navigator.of(context).pop(),
            child: Text(l10n.cancel),
          ),
          FilledButton(onPressed: _busy ? null : _save, child: Text(l10n.save)),
        ],
      ),
    );
  }
}
