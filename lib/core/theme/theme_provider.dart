import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yuk_ngaji/features/super_admin/providers/settings_provider.dart';
import 'package:yuk_ngaji/core/constants/app_colors.dart';

final themeColorProvider = StateNotifierProvider<ThemeColorNotifier, Color>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return ThemeColorNotifier(prefs);
});

class ThemeColorNotifier extends StateNotifier<Color> {
  final SharedPreferences _prefs;
  static const _themeColorKey = 'theme_primary_color';

  ThemeColorNotifier(this._prefs) : super(_loadColor(_prefs));

  static Color _loadColor(SharedPreferences prefs) {
    final colorValue = prefs.getInt(_themeColorKey);
    if (colorValue != null) {
      return Color(colorValue);
    }
    return AppColors.primary;
  }

  Future<void> updateColor(Color color) async {
    state = color;
    await _prefs.setInt(_themeColorKey, color.value);
  }
}
