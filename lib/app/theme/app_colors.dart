import 'package:material_ui/material_ui.dart';

/// Brand and semantic color tokens for VIBORA.
///
/// Designed for a warm, editorial, minimalist cafe discovery aesthetic.
abstract final class AppColors {
  // Brand Palette
  static const Color warmIvory = Color(0xFFFAF8F3);
  static const Color softCream = Color(0xFFF1EDE4);
  static const Color white = Color(0xFFFFFFFF);
  static const Color warmBeige = Color(0xFFE8E1D6);
  static const Color coffeeBrown = Color(0xFF795548);
  static const Color sageGreen = Color(0xFFA8B5A0);
  static const Color deepCharcoal = Color(0xFF292824);

  // Semantic Surface & Border Tokens
  static const Color background = warmIvory;
  static const Color surface = white;
  static const Color surfaceSubtle = softCream;
  static const Color border = warmBeige;

  // Semantic Content Tokens
  static const Color textPrimary = deepCharcoal;
  static const Color textSecondary = Color(0xFF5D5A52);
  static const Color textMuted = Color(0xFF8A857B);

  // Semantic Accent & Feedback Tokens
  static const Color primary = coffeeBrown;
  static const Color secondary = sageGreen;
  static const Color error = Color(0xFFB3261E);
}
