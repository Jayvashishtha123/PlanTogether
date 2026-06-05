import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:plantogether/core/providers/shared_preferences_provider.dart';

class ThemeModeController extends AsyncNotifier<ThemeMode> {
  static const _prefKey = 'theme_mode';

  @override
  Future<ThemeMode> build() async {
    final prefs = await ref.watch(sharedPreferencesProvider.future);
    final raw = prefs.getString(_prefKey);
    return switch (raw) {
      'dark' => ThemeMode.dark,
      'light' => ThemeMode.light,
      _ => ThemeMode.system,
    };
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = AsyncValue.data(mode);
    final prefs = await ref.read(sharedPreferencesProvider.future);
    final raw = switch (mode) {
      ThemeMode.dark => 'dark',
      ThemeMode.light => 'light',
      ThemeMode.system => 'system',
    };
    await prefs.setString(_prefKey, raw);
  }
}

final themeModeControllerProvider =
    AsyncNotifierProvider<ThemeModeController, ThemeMode>(
      ThemeModeController.new,
    );

final themeModeProvider = Provider<ThemeMode>((ref) {
  return ref.watch(themeModeControllerProvider).maybeWhen(
    data: (value) => value,
    orElse: () => ThemeMode.system,
  );
});
