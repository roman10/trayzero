import 'dart:convert';
import 'dart:io' show ZLibEncoder;
import 'dart:typed_data';

import 'raw_inflate.dart';

/// "Open in Trayzero" links that carry a shared list (ADR 0018, share link).
///
/// Shape: `https://trayzero.app/s#v1.<payload>`, where the payload is
/// base64url (no padding) of raw-DEFLATE-compressed UTF-8 TaskPaper text.
/// The list lives only in the `#fragment`, which browsers never send to a
/// server. The app's own form is `cleartray://share#v1.<payload>`.
///
/// Encoding uses `dart:io`'s zlib, available on every platform the app
/// builds for (Android, iOS, macOS, Windows, Linux; there is no web build).
/// Decoding uses the strict pure-Dart [rawInflate], which, unlike zlib's
/// binding, rejects a truncated link.

/// Web page that renders a shared list and hands it to the app.
final Uri shareLinkBase = Uri.parse('https://trayzero.app/s');

/// Hosts whose `/s` page is accepted as a share link.
const shareLinkHosts = {'trayzero.app', 'www.trayzero.app'};

/// The app's custom-scheme form: `cleartray://share#v1.<payload>`.
const shareLinkScheme = 'cleartray';
const shareLinkAppHost = 'share';

/// Current link version; the prefix of every fragment.
const shareLinkVersion = 'v1';

/// Longest link [buildShareLink] returns, in characters.
///
/// Browsers accept far longer URLs, but a share link has to survive the
/// trip through messengers, mail clients, SMS and notes apps, several of
/// which truncate or stop linkifying past a few thousand characters (some
/// cap at 4096). 4000 keeps the whole link under those limits and still
/// holds a project of roughly a hundred actions, since TaskPaper compresses
/// well. Longer lists are shared as text instead.
const maxShareLinkLength = 4000;

/// Largest decompressed list accepted, in bytes. Guards against a tiny
/// link that inflates to a huge string (a "zip bomb").
const maxSharedTextBytes = 256 * 1024;

final _base64Url = RegExp(r'^[A-Za-z0-9_-]+$');

/// Builds the https share link for [taskPaper], or null when the link
/// would exceed [maxShareLinkLength] (or the text is empty).
Uri? buildShareLink(String taskPaper) {
  final payload = encodeSharePayload(taskPaper);
  if (payload == null) return null;
  final link = shareLinkBase.replace(fragment: '$shareLinkVersion.$payload');
  return link.toString().length > maxShareLinkLength ? null : link;
}

/// The app's custom-scheme link for the same [payload] fragment.
Uri appShareLink(String fragment) =>
    Uri(scheme: shareLinkScheme, host: shareLinkAppHost, fragment: fragment);

/// base64url (no padding) of raw DEFLATE of [taskPaper] as UTF-8, or null
/// for empty text or text over [maxSharedTextBytes].
String? encodeSharePayload(String taskPaper) {
  final bytes = utf8.encode(taskPaper);
  if (bytes.isEmpty || bytes.length > maxSharedTextBytes) return null;
  final compressed = ZLibEncoder(raw: true, level: 9).convert(bytes);
  return base64Url.encode(compressed).replaceAll('=', '');
}

/// Whether [uri] is shaped like a share link (https `/s` page or
/// `cleartray://share`), valid or not. Lets callers tell a broken share
/// link from an unrelated link.
bool isShareLink(Uri uri) {
  final scheme = uri.scheme.toLowerCase();
  if (scheme == shareLinkScheme) {
    final name = uri.host.isNotEmpty ? uri.host : uri.path.replaceAll('/', '');
    return name.toLowerCase() == shareLinkAppHost;
  }
  return scheme == 'https' &&
      shareLinkHosts.contains(uri.host.toLowerCase()) &&
      (uri.path == '/s' || uri.path == '/s/');
}

/// The TaskPaper text carried by a share link, or null when [uri] is not a
/// share link or its payload is unknown, malformed, oversized or not UTF-8.
String? decodeShareLink(Uri uri) {
  if (!isShareLink(uri) || !uri.hasFragment) return null;
  return decodeShareFragment(uri.fragment);
}

/// Decodes a `v1.<payload>` fragment; see [decodeShareLink].
String? decodeShareFragment(String fragment) {
  final dot = fragment.indexOf('.');
  if (dot < 0 || fragment.substring(0, dot) != shareLinkVersion) return null;
  final payload = fragment.substring(dot + 1);
  // A base64 length of 1 mod 4 cannot encode whole bytes.
  if (!_base64Url.hasMatch(payload) || payload.length % 4 == 1) return null;
  final Uint8List compressed;
  try {
    compressed = base64Url.decode(base64Url.normalize(payload));
  } on FormatException {
    return null;
  }
  final bytes = rawInflate(compressed, maxOutput: maxSharedTextBytes);
  if (bytes == null || bytes.isEmpty) return null;
  try {
    return utf8.decode(bytes);
  } on FormatException {
    return null;
  }
}
