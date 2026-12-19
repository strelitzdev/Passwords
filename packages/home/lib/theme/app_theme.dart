import 'package:material_ui/material_ui.dart';

import 'app_theme_config.dart';

/// Builds Material 3 light/dark themes from an [AppThemeConfig].
///
/// ```dart
/// MaterialApp(
///   theme: AppTheme.light(),
///   darkTheme: AppTheme.dark(),
/// );
/// ```
class AppTheme {
  const AppTheme._();

  static ThemeData light([AppThemeConfig config = const AppThemeConfig()]) =>
      build(Brightness.light, config);

  static ThemeData dark([AppThemeConfig config = const AppThemeConfig()]) =>
      build(Brightness.dark, config);

  static ThemeData build(
    Brightness brightness, [
    AppThemeConfig config = const AppThemeConfig(),
  ]) {
    final tokens = config.tokens;
    final seeded = ColorScheme.fromSeed(
      seedColor: config.seedColor,
      brightness: brightness,
    );
    final scheme = seeded.copyWith(
      primary: config.primary(brightness),
      surface: config.surface(brightness),
      surfaceContainerLow: config.surfaceContainerLow(brightness),
    );
    final base = ThemeData(
      colorScheme: scheme,
      brightness: brightness,
      fontFamily: config.fontFamily,
      useMaterial3: true,
    );

    return base.copyWith(
      extensions: [tokens],
      scaffoldBackgroundColor: scheme.surface,
      textTheme: base.textTheme.copyWith(
        headlineSmall: base.textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
        ),
        titleLarge: base.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
        titleMedium: base.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainerLow,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.radiusXl),
        ),
        clipBehavior: Clip.antiAlias,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLow,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(tokens.radiusLg),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(tokens.radiusLg),
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        indicatorColor: scheme.primaryContainer,
        surfaceTintColor: Colors.transparent,
      ),
    );
  }
}
