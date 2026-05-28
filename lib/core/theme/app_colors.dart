import 'package:flutter/material.dart';

/// Semantic color tokens that adapt to the current brightness.
/// Access via `AppColors.of(context)` anywhere in the widget tree.
class AppColors extends ThemeExtension<AppColors> {
  final Color background;
  final Color surface;
  final Color surfaceAlt;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color shimmer;
  final Color shadow;

  const AppColors({
    required this.background,
    required this.surface,
    required this.surfaceAlt,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.shimmer,
    required this.shadow,
  });

  // ---------------------------------------------------------------------------
  // Convenience accessor
  // ---------------------------------------------------------------------------

  static AppColors of(BuildContext context) =>
      Theme.of(context).extension<AppColors>()!;

  // ---------------------------------------------------------------------------
  // Light theme preset
  // ---------------------------------------------------------------------------

  static const light = AppColors(
    background: Color(0xFFF5F6FA),
    surface: Colors.white,
    surfaceAlt: Colors.white,
    border: Color(0xFFE2E8F0),
    textPrimary: Color(0xFF1A1D26),
    textSecondary: Color(0xFF6B7280),
    textMuted: Color(0xFF9CA3AF),
    shimmer: Color(0xFFE2E8F0),
    shadow: Color(0x1A000000),
  );

  // ---------------------------------------------------------------------------
  // Dark theme preset (existing navy/gold aviation look)
  // ---------------------------------------------------------------------------

  static const dark = AppColors(
    background: Color(0xFF0A0E1A),
    surface: Color(0xFF1A2235),
    surfaceAlt: Color(0xFF111827),
    border: Color(0xFF243047),
    textPrimary: Color(0xFFF1F5F9),
    textSecondary: Color(0xFF94A3B8),
    textMuted: Color(0xFF64748B),
    shimmer: Color(0xFF243047),
    shadow: Color(0x00000000),
  );

  // ---------------------------------------------------------------------------
  // ThemeExtension overrides
  // ---------------------------------------------------------------------------

  @override
  AppColors copyWith({
    Color? background,
    Color? surface,
    Color? surfaceAlt,
    Color? border,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? shimmer,
    Color? shadow,
  }) {
    return AppColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceAlt: surfaceAlt ?? this.surfaceAlt,
      border: border ?? this.border,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      shimmer: shimmer ?? this.shimmer,
      shadow: shadow ?? this.shadow,
    );
  }

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceAlt: Color.lerp(surfaceAlt, other.surfaceAlt, t)!,
      border: Color.lerp(border, other.border, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      shimmer: Color.lerp(shimmer, other.shimmer, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
    );
  }
}
