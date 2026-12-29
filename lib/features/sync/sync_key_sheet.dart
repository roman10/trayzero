import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../domain/sync/sync_key.dart';
import '../../l10n/gen/app_localizations.dart';
import 'sync_key_qr.dart';

/// Shows the sync key as a QR code and as text to copy, with why it matters.
/// [prompt] leads when the person should save it now.
Future<void> showSyncKeySheet(
  BuildContext context,
  SyncKey key, {
  String? prompt,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final text = key.text;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (prompt != null) ...[
              Text(prompt, style: theme.textTheme.titleMedium),
              const SizedBox(height: 16),
            ],
            _KeyAndCode(
              code: SyncKeyQr(key),
              details: [
                Text(l10n.syncKeyFieldLabel, style: theme.textTheme.labelLarge),
                const SizedBox(height: 8),
                SelectableText(
                  text,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontFamily: 'monospace',
                    fontFamilyFallback: const ['Menlo', 'Courier'],
                  ),
                ),
                const SizedBox(height: 8),
                Text(l10n.syncKeyQrHint, style: theme.textTheme.bodySmall),
              ],
            ),
            const SizedBox(height: 16),
            Text(l10n.syncKeyExplain, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 16),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              runSpacing: 8,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(l10n.done),
                ),
                FilledButton.icon(
                  onPressed: () => _copySyncKey(context, text),
                  icon: const Icon(Icons.copy),
                  label: Text(l10n.syncCopyKey),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  },
);

/// The QR code above the key's text on a phone, beside it where there is
/// room.
class _KeyAndCode extends StatelessWidget {
  const _KeyAndCode({required this.code, required this.details});
  final Widget code;
  final List<Widget> details;

  static const _sideBySideFrom = 520.0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final column = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: details,
      );
      if (box.maxWidth >= _sideBySideFrom) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            code,
            const SizedBox(width: 24),
            Expanded(child: column),
          ],
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(child: code),
          const SizedBox(height: 16),
          column,
        ],
      );
    },
  );
}

/// How long a copied key stays on the clipboard.
const _keyOnClipboard = Duration(minutes: 1);

/// Copies [text] and confirms it. The key opens every list in the space,
/// so it leaves the clipboard after a minute unless something else
/// replaced it.
Future<void> _copySyncKey(BuildContext context, String text) async {
  await Clipboard.setData(ClipboardData(text: text));
  Timer(_keyOnClipboard, () async {
    try {
      final now = await Clipboard.getData(Clipboard.kTextPlain);
      if (now?.text == text) {
        await Clipboard.setData(const ClipboardData(text: ''));
      }
    } on Object {
      // Reading the clipboard may be refused; the key then stays.
    }
  });
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(AppLocalizations.of(context).syncKeyCopied)),
  );
}
