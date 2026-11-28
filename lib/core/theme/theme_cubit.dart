import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Holds the active [ThemeMode] for the app.
/// Designed to persist the user's preference via SharedPreferences
/// when persistence is wired in.
class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit({ThemeMode initialMode = ThemeMode.light}) : super(initialMode);

  bool get isDark => state == ThemeMode.dark;

  void toggleTheme() {
    emit(isDark ? ThemeMode.light : ThemeMode.dark);
  }

  void setThemeMode(ThemeMode mode) {
    emit(mode);
  }
}
