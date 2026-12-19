import 'package:material_ui/material_ui.dart';

import 'app_tokens.dart';

/// Inputs used by `AppTheme` to build light and dark themes.
///
/// The default constructor reproduces the original TV Tracker look. Use
/// [AppThemeConfig.fromSeed] to derive everything from a single brand color.
@immutable
class AppThemeConfig {
  const AppThemeConfig({
    this.seedColor = const Color(0xFFD19A3B),
    this.lightPrimary = const Color(0xFF805600),
    this.darkPrimary = const Color(0xFFF2C46D),
    this.lightSurface = const Color(0xFFFAF8F3),
    this.darkSurface = const Color(0xFF171715),
    this.lightSurfaceContainerLow = const Color(0xFFFFFFFF),
    this.darkSurfaceContainerLow = const Color(0xFF24231F),
    this.fontFamily,
    this.tokens = const AppTokens(),
  });

  /// Generates every color from [seedColor] unless explicitly overridden.
  const AppThemeConfig.fromSeed(
    this.seedColor, {
    this.lightPrimary,
    this.darkPrimary,
    this.lightSurface,
    this.darkSurface,
    this.lightSurfaceContainerLow,
    this.darkSurfaceContainerLow,
    this.fontFamily,
    this.tokens = const AppTokens(),
  });

  final Color seedColor;
  final Color? lightPrimary;
  final Color? darkPrimary;
  final Color? lightSurface;
  final Color? darkSurface;
  final Color? lightSurfaceContainerLow;
  final Color? darkSurfaceContainerLow;
  final String? fontFamily;
  final AppTokens tokens;

  Color? primary(Brightness brightness) =>
      brightness == Brightness.dark ? darkPrimary : lightPrimary;

  Color? surface(Brightness brightness) =>
      brightness == Brightness.dark ? darkSurface : lightSurface;

  Color? surfaceContainerLow(Brightness brightness) =>
      brightness == Brightness.dark
      ? darkSurfaceContainerLow
      : lightSurfaceContainerLow;
}
