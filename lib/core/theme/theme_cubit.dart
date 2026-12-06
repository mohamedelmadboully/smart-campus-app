import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Holds the active [ThemeMode] for the app.
/// Designed to persist the user's preference via SharedPreferences
/// when persistence is wired in.
class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit({ThemeMode initialMode = ThemeMode.light}) : super(initialMode);

  bool get isDark => state == ThemeMode.dark;

  Future<void> toggleTheme() async {
    final mode = isDark ? ThemeMode.light : ThemeMode.dark;
    await setThemeMode(mode);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    emit(mode);
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      'theme_mode',
      mode == ThemeMode.dark ? 'dark' : 'light',
    );
  }
}
