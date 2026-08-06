import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final themeModeProvider =
    NotifierProvider<ThemeModeController, ThemeMode>(ThemeModeController.new);

class ThemeModeController extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.system;

  void setMode(ThemeMode mode) => state = mode;

  void toggleLightDark() {
    state = switch (state) {
      ThemeMode.light => ThemeMode.dark,
      ThemeMode.dark => ThemeMode.light,
      ThemeMode.system => ThemeMode.dark,
    };
  }
}

ThemeData buildMuseSyncTheme({
  required Brightness brightness,
  ColorScheme? dynamicScheme,
}) {
  final baseScheme = dynamicScheme ??
      ColorScheme.fromSeed(
        seedColor: const Color(0xFF3D5A80),
        brightness: brightness,
      );

  return ThemeData(
    useMaterial3: true,
    colorScheme: baseScheme,
    visualDensity: VisualDensity.adaptivePlatformDensity,
    appBarTheme: AppBarTheme(
      centerTitle: false,
      backgroundColor: baseScheme.surface,
      foregroundColor: baseScheme.onSurface,
      elevation: 0,
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: baseScheme.surface,
      indicatorColor: baseScheme.secondaryContainer,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: baseScheme.surface,
      indicatorColor: baseScheme.secondaryContainer,
    ),
  );
}
