import 'dart:ui' show AppExitResponse;

import 'package:cleartray/app/app_binding.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

class _Answer with WidgetsBindingObserver {
  _Answer(this.response);
  final AppExitResponse response;
  @override
  Future<AppExitResponse> didRequestAppExit() async => response;
}

void main() {
  test('cleans up before an accepted quit, not a cancelled one', () async {
    final binding = TrayzeroBinding.ensureInitialized();
    var cleanups = 0;
    binding.beforeExit = () async => cleanups++;

    final keepsDraft = _Answer(AppExitResponse.cancel);
    binding.addObserver(_Answer(AppExitResponse.exit));
    binding.addObserver(keepsDraft);
    expect(await binding.handleRequestAppExit(), AppExitResponse.cancel);
    expect(cleanups, 0);

    binding.removeObserver(keepsDraft);
    expect(await binding.handleRequestAppExit(), AppExitResponse.exit);
    expect(cleanups, 1);

    // A failing cleanup never traps the person in the app.
    binding.beforeExit = () async => throw StateError('broken');
    expect(await binding.handleRequestAppExit(), AppExitResponse.exit);
  });
}
