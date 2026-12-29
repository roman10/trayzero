import 'dart:async';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import '../../application/providers.dart';
import '../../core/clock.dart';
import '../../core/platform_capabilities.dart';
import '../../core/system_settings.dart';
import '../../data/repositories/attachment_repository.dart';
import '../../domain/entities/entities.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/image_viewer.dart';
import '../common/pick_attachment_photo.dart';
import '../common/thumbnail_file_image.dart';
import '../common/undo_snack_bar.dart';

/// The name stored for a recorded memo. Kept as is so existing data and
/// synced devices agree; shown through [attachmentDisplayName].
const _voiceMemoName = 'voice memo';

/// What to call [a] in the UI: the stored name, except that a memo still
/// carrying the default name shows the localized "Voice memo".
String attachmentDisplayName(Attachment a, AppLocalizations l10n) =>
    a.kind == AttachmentKind.audio && a.name == _voiceMemoName
    ? l10n.attachmentVoiceMemo
    : a.name ?? a.kind.name;

class AttachmentsSection extends ConsumerStatefulWidget {
  const AttachmentsSection({
    required this.itemId,
    this.denseRow,
    this.extraButton,
    super.key,
  });
  final String itemId;

  /// Another thing to add, after the attachment buttons of the phone form.
  final Widget? extraButton;

  /// The desktop inspector's compact form: [denseRow] wraps the add buttons
  /// in its property row, and the attachments follow as short rows.
  final Widget Function(Widget addButtons)? denseRow;

  @override
  ConsumerState<AttachmentsSection> createState() => _AttachmentsSectionState();
}

class _AttachmentsSectionState extends ConsumerState<AttachmentsSection> {
  final _recorder = isDesktop ? null : AudioRecorder();
  AudioPlayer? _player;
  StreamSubscription<void>? _completeSub;
  bool _recording = false;

  /// Set while a record start/stop is under way, so a second tap cannot
  /// overlap it.
  bool _busy = false;
  Future<void> _inFlight = Future.value();
  late final AttachmentRepository _attachments;
  String? _playingId;

  /// Attachments the user removed whose Undo window is still open. Hidden from
  /// the list but not yet deleted from disk / the database.
  final _pendingRemoval = <String>{};

  @override
  void initState() {
    super.initState();
    // Kept for a recording that outlives this section (see dispose).
    _attachments = ref.read(attachmentRepositoryProvider);
    if (!isDesktop) _player = _createPlayer();
  }

  AudioPlayer _createPlayer() {
    final player = AudioPlayer();
    // Reset the play/pause icon when a memo finishes on its own.
    _completeSub = player.onPlayerComplete.listen(
      (_) {
        if (mounted) setState(() => _playingId = null);
      },
      onError: isDesktop
          ? (Object error) {
              // The desktop backend can fail after play() has returned.
              // Errors while preparing the file also reach play() itself.
              if (_playingId == null || !mounted) return;
              _showDesktopPlaybackError(error);
              unawaited(player.stop().catchError((Object _) {}));
            }
          : null,
    );
    return player;
  }

  @override
  void dispose() {
    _completeSub?.cancel();
    final recorder = _recorder;
    if (recorder != null) {
      // Leaving the editor mid-recording keeps the memo rather than losing it.
      unawaited(
        _finishRecorder(recorder, _attachments, widget.itemId, _inFlight),
      );
    }
    unawaited(
      _player?.dispose().catchError((Object error) {
        if (!isDesktop) throw error;
        debugPrint('[attachment] Audio player dispose failed: $error');
      }),
    );
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final file = await pickAttachmentPhoto(source);
      if (file == null || !mounted) return;
      await ref
          .read(attachmentRepositoryProvider)
          .attach(
            itemId: widget.itemId,
            kind: AttachmentKind.image,
            source: File(file.path),
            originalName: p.basename(file.path),
          );
    } catch (error) {
      if (!isDesktop) rethrow;
      debugPrint('[attachment] Photo import failed: $error');
      if (mounted) _showMediaError(AppLocalizations.of(context).saveError);
    }
  }

  Future<void> _toggleRecord() {
    if (_busy || _recorder == null) return Future.value();
    _busy = true;
    return _inFlight = _toggleRecordNow().whenComplete(() => _busy = false);
  }

  Future<void> _toggleRecordNow() async {
    final recorder = _recorder!;
    if (_recording) {
      final path = await recorder.stop();
      if (mounted) setState(() => _recording = false);
      if (path != null) await _attachMemo(_attachments, widget.itemId, path);
      return;
    }
    if (!await recorder.hasPermission()) {
      if (!mounted) return;
      _showMicrophoneDenied();
      return;
    }
    final tmpDir = await getTemporaryDirectory();
    if (!mounted) return;
    final tmpPath = p.join(
      tmpDir.path,
      'rec_${ref.read(clockProvider).now().millisecondsSinceEpoch}.m4a',
    );
    await recorder.start(const RecordConfig(), path: tmpPath);
    if (mounted) setState(() => _recording = true);
  }

  /// Attaches the recorded file at [path] to [itemId] and drops the temp copy.
  /// Takes what it needs as arguments: it can run after this section is gone.
  static Future<void> _attachMemo(
    AttachmentRepository repo,
    String itemId,
    String path,
  ) async {
    await repo.attach(
      itemId: itemId,
      kind: AttachmentKind.audio,
      source: File(path),
      originalName: _voiceMemoName,
    );
    // Best-effort: temp file cleanup. The repo already copied it.
    final tmp = File(path);
    if (await tmp.exists()) await tmp.delete();
  }

  /// Runs when the section is disposed: waits for a start or stop under way,
  /// attaches what is still being recorded, then releases the recorder.
  static Future<void> _finishRecorder(
    AudioRecorder recorder,
    AttachmentRepository repo,
    String itemId,
    Future<void> inFlight,
  ) async {
    try {
      await inFlight.catchError((Object _) {});
      if (await recorder.isRecording()) {
        final path = await recorder.stop();
        if (path != null) await _attachMemo(repo, itemId, path);
      }
    } catch (error) {
      debugPrint('[attachment] Saving the memo on leave failed: $error');
    } finally {
      await recorder.dispose();
    }
  }

  /// Recording needs the microphone; once it is denied the OS will not ask
  /// again, so say why nothing happened and offer the way out.
  void _showMicrophoneDenied() {
    final l10n = AppLocalizations.of(context);
    final settings = ref.read(systemSettingsProvider);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.microphoneAccessDenied),
          action: SnackBarAction(
            label: l10n.notificationActionOpenSettings,
            onPressed: () => unawaited(settings.openAppSettings()),
          ),
        ),
      );
  }

  Future<void> _play(Attachment a) async {
    try {
      if (_playingId == a.id) {
        await _player?.stop();
        if (mounted) setState(() => _playingId = null);
        return;
      }
      final abs = await ref
          .read(attachmentRepositoryProvider)
          .absolutePathOf(a);
      if (!mounted) return;
      final player = _player ??= _createPlayer();
      await player.stop();
      await player.play(DeviceFileSource(abs));
      if (!mounted) return;
      setState(() => _playingId = a.id);
    } catch (error) {
      if (!isDesktop) rethrow;
      _showDesktopPlaybackError(error);
    }
  }

  void _showDesktopPlaybackError(Object error) {
    debugPrint('[attachment] Playback failed: $error');
    if (!mounted) return;
    setState(() => _playingId = null);
    _showMediaError(AppLocalizations.of(context).errorLoadTitle);
  }

  void _showMediaError(String message) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));

  /// Hides [a] and offers Undo; the file and row are deleted only once the
  /// snackbar closes without Undo, so a mis-tap never destroys a photo.
  void _removeWithUndo(Attachment a) {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    // Resolved now: the snackbar can outlive this section (and its ref).
    final repo = ref.read(attachmentRepositoryProvider);
    if (_playingId == a.id) {
      unawaited(_player?.stop());
      _playingId = null;
    }
    setState(() => _pendingRemoval.add(a.id));
    messenger.hideCurrentSnackBar();
    messenger
        .showSnackBar(
          undoSnackBar(
            context,
            message: l10n.attachmentRemoved,
            onUndo: () {
              if (mounted) setState(() => _pendingRemoval.remove(a.id));
            },
          ),
        )
        .closed
        .then((reason) async {
          if (reason == SnackBarClosedReason.action) return;
          await repo.delete(a);
          if (mounted) setState(() => _pendingRemoval.remove(a.id));
        })
        .catchError((Object _) {});
  }

  Future<void> _openImage(Attachment tapped, List<Attachment> all) async {
    final imgs = all.where((a) => a.kind == AttachmentKind.image).toList();
    // Capture the position now; the list passed in is the current snapshot.
    final initialIndex = imgs.indexOf(tapped);
    if (initialIndex < 0) return;
    final repo = ref.read(attachmentRepositoryProvider);
    final srcs = [
      for (final a in imgs)
        ViewerImage(
          path: await repo.absolutePathOf(a),
          name: a.name,
          heroTag: a.id,
        ),
    ];
    if (!mounted) return;
    await showImageViewer(context, images: srcs, initialIndex: initialIndex);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final attachments = [
      for (final a
          in ref.watch(attachmentsForItemProvider(widget.itemId)).valueOrNull ??
              const <Attachment>[])
        if (!_pendingRemoval.contains(a.id)) a,
    ];
    if (widget.denseRow case final denseRow?) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          denseRow(_denseAddButtons(l10n)),
          for (final a in attachments)
            _DenseAttachmentRow(
              attachment: a,
              isPlaying: _playingId == a.id,
              onPlay: () => _play(a),
              onOpenImage: () => _openImage(a, attachments),
              onDelete: () => _removeWithUndo(a),
            ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Compact icon buttons: adding is occasional, so the row stays small.
        Wrap(
          spacing: 8,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            IconButton.outlined(
              tooltip: l10n.attachmentPhoto,
              icon: const Icon(Icons.image_outlined),
              onPressed: () => _pickImage(ImageSource.gallery),
            ),
            if (_recorder != null) ...[
              IconButton.outlined(
                tooltip: l10n.attachmentCamera,
                icon: const Icon(Icons.camera_alt_outlined),
                onPressed: () => _pickImage(ImageSource.camera),
              ),
              IconButton.outlined(
                tooltip: _recording
                    ? l10n.attachmentStop
                    : l10n.attachmentVoiceMemo,
                icon: Icon(_recording ? Icons.stop : Icons.mic_none),
                onPressed: _toggleRecord,
              ),
            ],
            ?widget.extraButton,
          ],
        ),
        if (attachments.isNotEmpty) ...[
          const SizedBox(height: 12),
          for (final a in attachments)
            _AttachmentTile(
              attachment: a,
              isPlaying: _playingId == a.id,
              onPlay: () => _play(a),
              onOpenImage: () => _openImage(a, attachments),
              onDelete: () => _removeWithUndo(a),
            ),
        ],
      ],
    );
  }

  /// Text buttons sized for a property row: a photo, and on phones the
  /// camera and a voice memo.
  Widget _denseAddButtons(AppLocalizations l10n) {
    final style = TextButton.styleFrom(
      visualDensity: VisualDensity.compact,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      minimumSize: const Size(0, 28),
      // A button's text style replaces the theme's, so start from it.
      textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(fontSize: 13),
    );
    Widget button(IconData icon, String label, VoidCallback onPressed) =>
        TextButton.icon(
          style: style,
          icon: Icon(icon, size: 16),
          label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
          onPressed: onPressed,
        );
    return Wrap(
      spacing: 4,
      children: [
        button(
          Icons.add_photo_alternate_outlined,
          l10n.attachmentPhoto,
          () => _pickImage(ImageSource.gallery),
        ),
        if (_recorder != null) ...[
          button(
            Icons.camera_alt_outlined,
            l10n.attachmentCamera,
            () => _pickImage(ImageSource.camera),
          ),
          button(
            _recording ? Icons.stop : Icons.mic_none,
            _recording ? l10n.attachmentStop : l10n.attachmentVoiceMemo,
            _toggleRecord,
          ),
        ],
      ],
    );
  }
}

/// An attachment as one short row of the inspector: a small thumbnail or
/// icon, its name and size, and Remove.
class _DenseAttachmentRow extends ConsumerWidget {
  const _DenseAttachmentRow({
    required this.attachment,
    required this.isPlaying,
    required this.onPlay,
    required this.onOpenImage,
    required this.onDelete,
  });
  final Attachment attachment;
  final bool isPlaying;
  final VoidCallback onPlay;
  final VoidCallback onOpenImage;
  final VoidCallback onDelete;

  static const _thumb = 28.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final icon = Container(
      width: _thumb,
      height: _thumb,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(5),
      ),
      child: Icon(
        switch (attachment.kind) {
          AttachmentKind.audio => isPlaying ? Icons.pause : Icons.play_arrow,
          AttachmentKind.file => Icons.insert_drive_file_outlined,
          _ => Icons.image_outlined,
        },
        size: 16,
        color: scheme.onSurfaceVariant,
      ),
    );
    return InkWell(
      borderRadius: BorderRadius.circular(6),
      onTap: switch (attachment.kind) {
        AttachmentKind.audio => onPlay,
        AttachmentKind.image => onOpenImage,
        AttachmentKind.file => null,
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        child: Row(
          children: [
            FutureBuilder<String>(
              future: ref
                  .read(attachmentRepositoryProvider)
                  .absolutePathOf(attachment),
              builder: (_, snap) {
                if (attachment.kind != AttachmentKind.image || !snap.hasData) {
                  return icon;
                }
                return ClipRRect(
                  borderRadius: BorderRadius.circular(5),
                  child: Hero(
                    tag: attachment.id,
                    child: Image(
                      image: ThumbnailFileImage(
                        File(snap.data!),
                        pixelSize:
                            (_thumb * MediaQuery.devicePixelRatioOf(context))
                                .ceil(),
                      ),
                      width: _thumb,
                      height: _thumb,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => icon,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                attachmentDisplayName(attachment, l10n),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              _AttachmentTile._humanSize(attachment.sizeBytes),
              style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
            ),
            IconButton(
              tooltip: l10n.remove,
              visualDensity: VisualDensity.compact,
              iconSize: 16,
              icon: const Icon(Icons.close),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}

class _AttachmentTile extends ConsumerWidget {
  const _AttachmentTile({
    required this.attachment,
    required this.isPlaying,
    required this.onPlay,
    required this.onOpenImage,
    required this.onDelete,
  });
  final Attachment attachment;
  final bool isPlaying;
  final VoidCallback onPlay;
  final VoidCallback onOpenImage;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: switch (attachment.kind) {
            AttachmentKind.audio => onPlay,
            AttachmentKind.image => onOpenImage,
            AttachmentKind.file => null,
          },
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                FutureBuilder<String>(
                  future: ref
                      .read(attachmentRepositoryProvider)
                      .absolutePathOf(attachment),
                  builder: (_, snap) {
                    if (attachment.kind == AttachmentKind.image &&
                        snap.hasData) {
                      return ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Hero(
                          tag: attachment.id,
                          child: Image(
                            image: ThumbnailFileImage(
                              File(snap.data!),
                              pixelSize:
                                  (56 * MediaQuery.devicePixelRatioOf(context))
                                      .ceil(),
                            ),
                            width: 56,
                            height: 56,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Container(
                              width: 56,
                              height: 56,
                              color: scheme.surfaceContainerHighest,
                              child: Icon(
                                Icons.broken_image_outlined,
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                      );
                    }
                    return Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(switch (attachment.kind) {
                        AttachmentKind.audio =>
                          isPlaying ? Icons.pause : Icons.play_arrow,
                        AttachmentKind.file => Icons.insert_drive_file,
                        _ => Icons.image_outlined,
                      }, color: scheme.onPrimaryContainer),
                    );
                  },
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        attachmentDisplayName(attachment, l10n),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        _humanSize(attachment.sizeBytes),
                        style: TextStyle(
                          fontSize: 11.5,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: l10n.remove,
                  icon: const Icon(Icons.close, size: 18),
                  onPressed: onDelete,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String _humanSize(int? bytes) {
    if (bytes == null) return '';
    if (bytes < 1024) return '${bytes}B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)}KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)}MB';
  }
}
