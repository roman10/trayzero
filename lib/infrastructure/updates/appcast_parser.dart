import 'package:xml/xml.dart';

import '../../core/app_updates.dart';

const sparkleNamespace = 'http://www.andymatuschak.org/xml-namespaces/sparkle';

/// The releases for [os] in a Sparkle appcast (RSS 2.0). Items for other
/// systems, and items that lack a version, build or https download, are
/// skipped. Throws [FormatException] when [source] is not an RSS document.
///
/// An enclosure without `sparkle:os` is for macOS, as Sparkle reads it.
List<AppRelease> parseAppcast(String source, UpdateOs os) {
  final XmlDocument document;
  try {
    document = XmlDocument.parse(source);
  } on XmlException catch (error) {
    throw FormatException('Unreadable appcast: ${error.message}');
  }
  final channel = document.rootElement.name.local == 'rss'
      ? document.rootElement.findElements('channel').firstOrNull
      : null;
  if (channel == null) throw const FormatException('Not an RSS appcast');
  return [for (final item in channel.findElements('item')) ?_release(item, os)];
}

AppRelease? _release(XmlElement item, UpdateOs os) {
  final enclosure = item.findElements('enclosure').firstOrNull;
  if (enclosure == null) return null;
  final itemOs =
      enclosure.getAttribute('os', namespace: sparkleNamespace)?.trim() ??
      UpdateOs.macos.name;
  if (itemOs != os.name) return null;

  // Sparkle also accepts the version on the enclosure (older feeds).
  final build = int.tryParse(
    (_sparkleText(item, 'version') ??
            enclosure.getAttribute('version', namespace: sparkleNamespace) ??
            '')
        .trim(),
  );
  final version =
      (_sparkleText(item, 'shortVersionString') ??
              enclosure.getAttribute(
                'shortVersionString',
                namespace: sparkleNamespace,
              ))
          ?.trim();
  final url = Uri.tryParse(enclosure.getAttribute('url')?.trim() ?? '');
  if (build == null ||
      build <= 0 ||
      version == null ||
      version.isEmpty ||
      url == null ||
      url.scheme != 'https' ||
      url.host.isEmpty) {
    return null;
  }
  final notes = Uri.tryParse(_sparkleText(item, 'releaseNotesLink') ?? '');
  return AppRelease(
    version: version,
    build: build,
    downloadUrl: url,
    releaseNotesUrl:
        notes != null && notes.scheme == 'https' && notes.host.isNotEmpty
        ? notes
        : null,
    critical: item
        .findElements('criticalUpdate', namespace: sparkleNamespace)
        .isNotEmpty,
  );
}

String? _sparkleText(XmlElement item, String name) {
  final text = item
      .findElements(name, namespace: sparkleNamespace)
      .firstOrNull
      ?.innerText
      .trim();
  return text == null || text.isEmpty ? null : text;
}
