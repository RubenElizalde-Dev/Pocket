import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

@immutable
class PocketColors extends ThemeExtension<PocketColors> {
  const PocketColors({
    required this.background,
    required this.surface,
    required this.tile,
    required this.tileAlt,
    required this.textPrimary,
    required this.textSecondary,
    required this.accent,
    required this.accentAlt,
    required this.button,
    required this.onButton,
    required this.hero,
    required this.onHero,
    required this.systemOverlay,
  });

  static const light = PocketColors(
    background: AppColors.cream,
    surface: Color(0xFFFFFFFF),
    tile: Color(0xFFFFE7D4),
    tileAlt: Color(0xFFD8EDFF),
    textPrimary: Color(0xFF1D2A3A),
    textSecondary: Color(0xFF5E6B7A),
    accent: Color(0xFFD9621A),
    accentAlt: AppColors.skyDeep,
    button: AppColors.orange,
    onButton: Color(0xFF1D2A3A),
    hero: AppColors.orange,
    onHero: AppColors.ink,
    systemOverlay: SystemUiOverlayStyle.dark,
  );

  static const dark = PocketColors(
    background: AppColors.ink,
    surface: Color(0xFF1A2B3D),
    tile: Color(0xFF26405A),
    tileAlt: Color(0xFF1F4A6E),
    textPrimary: Color(0xFFF4F7FB),
    textSecondary: Color(0xFFA9B6C6),
    accent: AppColors.orangeLight,
    accentAlt: Color(0xFF6CBEFF),
    button: AppColors.orange,
    onButton: AppColors.ink,
    hero: Color(0xFF213650),
    onHero: Color(0xFFF4F7FB),
    systemOverlay: SystemUiOverlayStyle.light,
  );

  final Color background;
  final Color surface;
  final Color tile;
  final Color tileAlt;
  final Color textPrimary;
  final Color textSecondary;
  final Color accent;
  final Color accentAlt;
  final Color button;
  final Color onButton;
  final Color hero;
  final Color onHero;
  final SystemUiOverlayStyle systemOverlay;

  @override
  PocketColors copyWith({
    Color? background,
    Color? surface,
    Color? tile,
    Color? tileAlt,
    Color? textPrimary,
    Color? textSecondary,
    Color? accent,
    Color? accentAlt,
    Color? button,
    Color? onButton,
    Color? hero,
    Color? onHero,
    SystemUiOverlayStyle? systemOverlay,
  }) {
    return PocketColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      tile: tile ?? this.tile,
      tileAlt: tileAlt ?? this.tileAlt,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      accent: accent ?? this.accent,
      accentAlt: accentAlt ?? this.accentAlt,
      button: button ?? this.button,
      onButton: onButton ?? this.onButton,
      hero: hero ?? this.hero,
      onHero: onHero ?? this.onHero,
      systemOverlay: systemOverlay ?? this.systemOverlay,
    );
  }

  @override
  PocketColors lerp(covariant PocketColors? other, double t) {
    if (other == null) return this;
    return PocketColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      tile: Color.lerp(tile, other.tile, t)!,
      tileAlt: Color.lerp(tileAlt, other.tileAlt, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentAlt: Color.lerp(accentAlt, other.accentAlt, t)!,
      button: Color.lerp(button, other.button, t)!,
      onButton: Color.lerp(onButton, other.onButton, t)!,
      hero: Color.lerp(hero, other.hero, t)!,
      onHero: Color.lerp(onHero, other.onHero, t)!,
      systemOverlay: t < 0.5 ? systemOverlay : other.systemOverlay,
    );
  }
}

extension PocketColorsContext on BuildContext {
  PocketColors get colors => Theme.of(this).extension<PocketColors>()!;
}
