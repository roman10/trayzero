import 'dart:async';

import 'package:flutter/widgets.dart';

/// Keeps a button that grants or changes something from being pressed by
/// accident. The question it answers comes from another app, at any moment:
/// the person may be mid-click or typing when it appears, or when the window
/// comes to the front. [builder] gets false for [delay] after the button
/// appears, after [content] (what the button would accept) changes, and after
/// the app becomes active; the button is disabled meanwhile.
class PressGuard extends StatefulWidget {
  const PressGuard({required this.builder, this.content, super.key});

  static const delay = Duration(seconds: 1);

  final Object? content;
  final Widget Function(BuildContext context, bool ready) builder;

  @override
  State<PressGuard> createState() => _PressGuardState();
}

class _PressGuardState extends State<PressGuard> {
  late final AppLifecycleListener _lifecycle;
  Timer? _timer;

  bool get _ready => _timer == null;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: () => setState(_restart));
    _restart();
  }

  @override
  void didUpdateWidget(PressGuard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.content != oldWidget.content) _restart();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  void _restart() {
    _timer?.cancel();
    _timer = Timer(PressGuard.delay, () => setState(() => _timer = null));
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _ready);
}
