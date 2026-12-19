import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

/// Design tokens (spacing, radii, sizes, motion) exposed through the theme.
///
/// Read them with `context.tokens` or `Theme.of(context).extension<AppTokens>()`.
@immutable
class AppTokens extends ThemeExtension<AppTokens> {
  const AppTokens({
    this.spaceXxs = 2,
    this.spaceXs = 4,
    this.spaceSm = 8,
    this.spaceMd = 12,
    this.spaceLg = 16,
    this.spaceXl = 20,
    this.spaceXxl = 24,
    this.spaceXxxl = 32,
    this.radiusSm = 10,
    this.radiusMd = 14,
    this.radiusLg = 16,
    this.radiusXl = 20,
    this.controlHeight = 56,
    this.iconBoxSize = 48,
    this.animationDuration = const Duration(milliseconds: 200),
  });

  final double spaceXxs;
  final double spaceXs;
  final double spaceSm;
  final double spaceMd;
  final double spaceLg;
  final double spaceXl;
  final double spaceXxl;
  final double spaceXxxl;

  final double radiusSm;
  final double radiusMd;
  final double radiusLg;
  final double radiusXl;

  /// Height of large, full-width controls such as primary buttons.
  final double controlHeight;

  /// Size of square icon containers used as list/card leading widgets.
  final double iconBoxSize;

  final Duration animationDuration;

  /// Standard horizontal padding for page content.
  EdgeInsets get pagePadding => EdgeInsets.symmetric(horizontal: spaceXl);

  @override
  AppTokens copyWith({
    double? spaceXxs,
    double? spaceXs,
    double? spaceSm,
    double? spaceMd,
    double? spaceLg,
    double? spaceXl,
    double? spaceXxl,
    double? spaceXxxl,
    double? radiusSm,
    double? radiusMd,
    double? radiusLg,
    double? radiusXl,
    double? controlHeight,
    double? iconBoxSize,
    Duration? animationDuration,
  }) {
    return AppTokens(
      spaceXxs: spaceXxs ?? this.spaceXxs,
      spaceXs: spaceXs ?? this.spaceXs,
      spaceSm: spaceSm ?? this.spaceSm,
      spaceMd: spaceMd ?? this.spaceMd,
      spaceLg: spaceLg ?? this.spaceLg,
      spaceXl: spaceXl ?? this.spaceXl,
      spaceXxl: spaceXxl ?? this.spaceXxl,
      spaceXxxl: spaceXxxl ?? this.spaceXxxl,
      radiusSm: radiusSm ?? this.radiusSm,
      radiusMd: radiusMd ?? this.radiusMd,
      radiusLg: radiusLg ?? this.radiusLg,
      radiusXl: radiusXl ?? this.radiusXl,
      controlHeight: controlHeight ?? this.controlHeight,
      iconBoxSize: iconBoxSize ?? this.iconBoxSize,
      animationDuration: animationDuration ?? this.animationDuration,
    );
  }

  @override
  AppTokens lerp(covariant AppTokens? other, double t) {
    if (other == null) return this;
    double l(double a, double b) => lerpDouble(a, b, t)!;

    return AppTokens(
      spaceXxs: l(spaceXxs, other.spaceXxs),
      spaceXs: l(spaceXs, other.spaceXs),
      spaceSm: l(spaceSm, other.spaceSm),
      spaceMd: l(spaceMd, other.spaceMd),
      spaceLg: l(spaceLg, other.spaceLg),
      spaceXl: l(spaceXl, other.spaceXl),
      spaceXxl: l(spaceXxl, other.spaceXxl),
      spaceXxxl: l(spaceXxxl, other.spaceXxxl),
      radiusSm: l(radiusSm, other.radiusSm),
      radiusMd: l(radiusMd, other.radiusMd),
      radiusLg: l(radiusLg, other.radiusLg),
      radiusXl: l(radiusXl, other.radiusXl),
      controlHeight: l(controlHeight, other.controlHeight),
      iconBoxSize: l(iconBoxSize, other.iconBoxSize),
      animationDuration: t < 0.5 ? animationDuration : other.animationDuration,
    );
  }
}

extension AppThemeContext on BuildContext {
  ThemeData get theme => Theme.of(this);

  ColorScheme get colors => Theme.of(this).colorScheme;

  TextTheme get textStyles => Theme.of(this).textTheme;

  /// Falls back to default tokens if the app theme wasn't built by `AppTheme`.
  AppTokens get tokens =>
      Theme.of(this).extension<AppTokens>() ?? const AppTokens();
}
