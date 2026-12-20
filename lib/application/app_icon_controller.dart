import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/app_icon.dart';
import '../core/appearance_preferences.dart';

class AppIconController extends StateNotifier<AsyncValue<AppIconState>> {
  AppIconController(this._gateway) : super(const AsyncLoading()) {
    unawaited(reload());
  }
  final AppIconGateway _gateway;

  Future<void> reload() async {
    if (state.isLoading && state.hasValue) return;
    final loaded = await AsyncValue.guard(_gateway.load);
    if (mounted) state = loaded;
  }

  Future<bool> select(AppPalette palette) => _change(palette);

  Future<bool> followSystem() => _change(null);

  Future<bool> _change(AppPalette? palette) async {
    final gateway = _gateway;
    if (palette == null && gateway is! DockIconGateway) return false;
    final previous = state.valueOrNull;
    if (state.isLoading || previous == null || !previous.supported) {
      return false;
    }
    bool matches(AppIconState icon) => palette == null
        ? icon.followsSystem
        : !icon.followsSystem && icon.palette == palette;
    if (matches(previous)) return true;
    state = const AsyncLoading<AppIconState>().copyWithPrevious(state);
    try {
      final actual = palette == null
          ? await (gateway as DockIconGateway).resetDockIcon()
          : await _gateway.setIcon(palette);
      if (mounted) state = AsyncData(actual);
      return actual.supported && matches(actual);
    } catch (_) {
      if (mounted) state = AsyncData(previous);
      return false;
    }
  }
}

final appIconControllerProvider =
    StateNotifierProvider<AppIconController, AsyncValue<AppIconState>>(
      (ref) => AppIconController(ref.watch(appIconGatewayProvider)),
    );
