import 'package:material_ui/material_ui.dart';
import 'package:flutter_linkify/flutter_linkify.dart';
import 'package:url_launcher/url_launcher.dart';

/// Renders item notes as text with tappable URLs and email addresses.
///
/// Links are highlighted in the app's primary colour and underlined; tapping
/// one opens it externally (browser / mail composer). Non-link text uses
/// [baseStyle], so each card keeps its own font size and colour.
///
/// Link spans carry their own tap recognizers, so a tap on a link opens the
/// link while a tap elsewhere still bubbles to an enclosing card `InkWell`.
class NotesText extends StatelessWidget {
  const NotesText({
    required this.text,
    this.baseStyle,
    this.enableLinks = true,
    this.maxLines,
    this.overflow,
    super.key,
  });

  final String text;
  final TextStyle? baseStyle;
  final bool enableLinks;
  final int? maxLines;
  final TextOverflow? overflow;

  @override
  Widget build(BuildContext context) {
    final style = baseStyle ?? DefaultTextStyle.of(context).style;
    if (!enableLinks) {
      return Text(text, style: style, maxLines: maxLines, overflow: overflow);
    }
    final scheme = Theme.of(context).colorScheme;
    // flutter_linkify's Linkify hardcodes textScaleFactor: 1.0, which would
    // make notes ignore the OS font-size setting (unlike the plain Text it
    // replaced). Derive the linear factor at the card's font size so links
    // scale with accessibility text settings like the rest of the app.
    final fontSize = style.fontSize ?? 14.0;
    final textScaleFactor =
        MediaQuery.textScalerOf(context).scale(fontSize) / fontSize;
    return Linkify(
      text: text,
      maxLines: maxLines,
      overflow: overflow ?? TextOverflow.clip,
      textScaleFactor: textScaleFactor,
      linkifiers: const [UrlLinkifier(), EmailLinkifier()],
      style: style,
      linkStyle: style.copyWith(
        color: scheme.primary,
        decoration: TextDecoration.underline,
        decorationColor: scheme.primary,
      ),
      onOpen: (link) => _openLink(context, link.url),
    );
  }
}

Future<void> _openLink(BuildContext context, String url) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    final ok = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (!ok) {
      messenger.showSnackBar(
        const SnackBar(content: Text("Couldn't open link")),
      );
    }
  } catch (_) {
    messenger.showSnackBar(const SnackBar(content: Text("Couldn't open link")));
  }
}

/// A reference may store a shared website entirely in its title.
class ReferenceTitle extends StatelessWidget {
  const ReferenceTitle(
    this.title, {
    this.style,
    this.enableLinks = true,
    this.maxLines,
    this.overflow,
    super.key,
  });

  final String title;
  final TextStyle? style;
  final bool enableLinks;

  /// Limits the title, as a one-line desktop row does.
  final int? maxLines;
  final TextOverflow? overflow;

  @override
  Widget build(BuildContext context) {
    final value = title.trim();
    final uri = Uri.tryParse(value);
    if (!enableLinks ||
        uri == null ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.host.isEmpty ||
        value.contains(RegExp(r'\s')) ||
        value.endsWith('…')) {
      return Text(title, style: style, maxLines: maxLines, overflow: overflow);
    }

    final color = Theme.of(context).colorScheme.primary;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Semantics(
        link: true,
        child: InkWell(
          onTap: () => _openLink(context, value),
          child: Text(
            title,
            maxLines: maxLines,
            overflow: overflow,
            style: (style ?? const TextStyle()).copyWith(
              color: color,
              decoration: TextDecoration.underline,
              decorationColor: color,
            ),
          ),
        ),
      ),
    );
  }
}
