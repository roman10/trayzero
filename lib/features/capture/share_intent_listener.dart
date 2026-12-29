import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

import '../../application/providers.dart';
import '../../core/clock.dart';
import '../../core/platform_capabilities.dart';
import '../../domain/import/shared_project_text.dart';
import '../../l10n/gen/app_localizations.dart';

/// Wraps a child and listens to inbound share intents. Incoming text is
/// silently added to the Inbox and a snackbar is shown, except a Project
/// shared as Trayzero text (ADR 0017): that opens the import preview through
/// [onSharedProject], which offers the Inbox as an alternative.
class ShareIntentListener extends ConsumerStatefulWidget {
  const ShareIntentListener({
    required this.child,
    this.onSharedProject,
    super.key,
  });
  final Widget child;

  /// Opens the import preview for a recognized Project. Null keeps every
  /// share as an Inbox item.
  final void Function(SharedProjectImport shared)? onSharedProject;

  @override
  ConsumerState<ShareIntentListener> createState() =>
      _ShareIntentListenerState();
}

class _ShareIntentListenerState extends ConsumerState<ShareIntentListener> {
  static const _channel = MethodChannel('app.cleartray/launch_link');
  static const _queue = 'shared_text_captures';

  StreamSubscription<List<SharedMediaFile>>? _sub;
  AppLifecycleListener? _lifecycle;
  bool _draining = false;
  bool _drainAgain = false;

  @override
  void initState() {
    super.initState();
    if (!isDesktop) _init();
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
      _lifecycle = AppLifecycleListener(onResume: _drainIOSQueue);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _drainIOSQueue();
      });
    }
  }

  Future<void> _init() async {
    // Subscribe before awaiting cold-start media: warm shares can arrive while
    // that platform call or the initial database write is still in flight.
    _sub = ReceiveSharingIntent.instance.getMediaStream().listen(_handle);
    final initial = await ReceiveSharingIntent.instance.getInitialMedia();
    if (!mounted) return;
    if (initial.isNotEmpty) {
      await _handle(initial);
      unawaited(ReceiveSharingIntent.instance.reset());
    }
  }

  Future<void> _handle(List<SharedMediaFile> shared) async {
    if (shared.length == 1 && _openProject(shared.single.path)) return;
    final capture = ref.read(captureSharedTextProvider);
    for (final m in shared) {
      await capture(m.path);
    }
    _showCaptured(shared.length);
  }

  bool _openProject(String original) {
    final openProject = widget.onSharedProject;
    if (openProject == null) return false;
    final text = sharedProjectText(
      original,
      now: ref.read(clockProvider).now(),
    );
    if (text == null) return false;
    openProject((original: original, text: text));
    return true;
  }

  Future<void> _drainIOSQueue() async {
    if (_draining) {
      _drainAgain = true;
      return;
    }
    _draining = true;
    try {
      do {
        _drainAgain = false;
        await _importQueuedShares();
      } while (mounted && _drainAgain);
    } on MissingPluginException {
      // Widget tests do not have the iOS plugin.
    } catch (e) {
      debugPrint('[share] Could not import pending iOS shares: $e');
    } finally {
      _draining = false;
    }
  }

  Future<void> _importQueuedShares() async {
    final raw = await _channel.invokeMethod<String>(
      'readExternalQueue',
      _queue,
    );
    if (!mounted || raw == null) return;
    final entries = jsonDecode(raw) as List<dynamic>;
    var captured = 0;
    for (final entry in entries) {
      if (!mounted) break;
      if (entry case {
        'receipt': final String receipt,
        'text': final String text,
      }) {
        if (!_openProject(text)) {
          final saved = await ref.read(captureSharedTextProvider)(
            text,
            receipt: receipt,
          );
          if (saved) captured++;
        }
        await _channel.invokeMethod<void>('acknowledgeExternalQueue', {
          'key': _queue,
          'receipts': [receipt],
        });
      }
    }
    _showCaptured(captured);
  }

  void _showCaptured(int count) {
    if (!mounted || count == 0) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context).sharedAddedToInbox(count)),
      ),
    );
  }

  @override
  void dispose() {
    _lifecycle?.dispose();
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
