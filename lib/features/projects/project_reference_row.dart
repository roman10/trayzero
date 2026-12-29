import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../domain/entities/entities.dart';
import '../common/thumbnail_file_image.dart';

class ProjectReferenceRow extends ConsumerWidget {
  const ProjectReferenceRow({
    required this.item,
    required this.onTap,
    super.key,
  });

  final Item item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final image = ref.watch(
      attachmentsForItemProvider(item.id).select(
        (attachments) => attachments.valueOrNull
            ?.where((attachment) => attachment.kind == AttachmentKind.image)
            .firstOrNull,
      ),
    );
    final notes = item.notes?.trim();
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      leading: image == null
          ? const Icon(Icons.bookmark_border)
          : _ReferenceThumbnail(key: ValueKey(image.path), attachment: image),
      title: Text(item.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: notes == null || notes.isEmpty
          ? null
          : Text(
              notes.replaceAll(RegExp(r'\s+'), ' '),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}

class _ReferenceThumbnail extends ConsumerStatefulWidget {
  const _ReferenceThumbnail({required this.attachment, super.key});
  final Attachment attachment;

  @override
  ConsumerState<_ReferenceThumbnail> createState() =>
      _ReferenceThumbnailState();
}

class _ReferenceThumbnailState extends ConsumerState<_ReferenceThumbnail> {
  late final _path = ref
      .read(attachmentRepositoryProvider)
      .absolutePathOf(widget.attachment);

  @override
  Widget build(BuildContext context) {
    const size = 40.0;
    const fallback = Icon(Icons.image_outlined);
    return SizedBox.square(
      dimension: size,
      child: FutureBuilder<String>(
        future: _path,
        builder: (context, snapshot) {
          final path = snapshot.data;
          if (path == null) return fallback;
          return ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: Image(
              image: ThumbnailFileImage(
                File(path),
                pixelSize: (size * MediaQuery.devicePixelRatioOf(context))
                    .ceil(),
              ),
              fit: BoxFit.cover,
              excludeFromSemantics: true,
              errorBuilder: (_, _, _) => fallback,
            ),
          );
        },
      ),
    );
  }
}
