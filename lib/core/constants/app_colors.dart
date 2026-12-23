import 'package:flutter/material.dart';

/// Design system color tokens for the Lean BMI Airy Blue & Glassmorphism UI.
abstract final class AppColors {
  // Canvas & Whitespace
  static const Color bgPrimary = Color(0xFFF7F9FC);
  static const Color surfacePure = Color(0xFFFFFFFF);
  static const Color inputBorder = Color(0xFFE2E8F0);
  static const Color dividerSoft = Color(0xFFEFF3F8);

  // Ambient Blue Gradient (Header Wash)
  static const Color skyGlowTop = Color(0xFFCFE2FF);
  static const Color skyGlowMid = Color(0xFFE6F0FF);
  static const Color skyBlueSoft = Color(0xFFF0F6FF);

  // Charcoal Natural Black & Neutral Text
  static const Color charcoal = Color(0xFF16181D);
  static const Color charcoalSoft = Color(0xFF262932);
  static const Color textSecondary = Color(0xFF68707E);
  static const Color textMuted = Color(0xFF9BA3B0);

  // Glassmorphism & Shadows
  static final Color glassFill = Colors.white.withValues(alpha: 0.72);
  static final Color glassBorder = Colors.white.withValues(alpha: 0.90);
  static final Color cardShadow = const Color(0xFF1E293B).withValues(alpha: 0.05);

  // Periwinkle Glowing Accent
  static const Color periwinkleStart = Color(0xFF6B9EFF);
  static const Color periwinkleEnd = Color(0xFF9EC0FF);

  // Semantic BMI Category Soft Pill Colors
  static const Color underweightText = Color(0xFF0284C7);
  static const Color underweightFill = Color(0xFFE0F2FE);

  static const Color normalText = Color(0xFF15803D);
  static const Color normalFill = Color(0xFFDCFCE7);

  static const Color overweightText = Color(0xFFB45309);
  static const Color overweightFill = Color(0xFFFEF3C7);

  static const Color obeseText = Color(0xFFB91C1C);
  static const Color obeseFill = Color(0xFFFEE2E2);

  // Destructive Action
  static const Color danger = Color(0xFFDC2626);
}
