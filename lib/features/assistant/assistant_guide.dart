import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../settings/feedback_links.dart' show externalLinkLauncherProvider;

/// The website guide to AI assistants: setup per app and troubleshooting.
final Uri assistantsGuideUrl = Uri.parse('https://trayzero.app/assistants');

/// Opens [assistantsGuideUrl] in the browser. Best effort.
Future<void> openAssistantsGuide(WidgetRef ref) async {
  try {
    await ref.read(externalLinkLauncherProvider)(assistantsGuideUrl);
  } catch (_) {
    // No browser to open it in.
  }
}
