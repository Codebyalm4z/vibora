import 'package:material_ui/material_ui.dart';

/// "Mumbai Royalty" rich brand and semantic color tokens for VIBORA.
///
/// Combines deep oxblood, royal burgundy, burnt terracotta, forest green, and
/// antique gold accents over rich warm ivory, warm sand, and soft champagne
/// editorial surfaces.
abstract final class AppColors {
  // 1. Backgrounds
  static const Color richWarmIvory = Color(0xFFEDE3D3);
  static const Color warmSand = Color(0xFFDCCBB5);
  static const Color softChampagne = Color(0xFFCDB99D);

  // Clean light editorial card surfaces preserving readability
  static const Color warmIvory = richWarmIvory;
  static const Color warmParchment = warmSand;
  static const Color softCream = Color(0xFFF4ECE0);
  static const Color lightCard = Color(0xFFFAF6EE);
  static const Color champagneBeige = softChampagne;
  static const Color warmBeige = softChampagne;
  static const Color white = Color(0xFFFFFFFF);

  // 2. Primary Brand Colours
  static const Color deepOxblood = Color(0xFF571D2A);
  static const Color royalBurgundy = Color(0xFF702638);
  static const Color richCherry = Color(0xFFA52D45);
  static const Color burntTerracotta = Color(0xFFA64F35);

  // Semantic aliases retained for existing architecture compatibility
  static const Color burgundy = royalBurgundy;
  static const Color mutedCherry = richCherry;
  static const Color coffeeBrown = burntTerracotta;

  // 3. Secondary Colours
  static const Color deepForestGreen = Color(0xFF344C3B);
  static const Color oliveGreen = Color(0xFF596443);
  static const Color mutedPistachio = Color(0xFFB6C49B);

  static const Color olive = oliveGreen;
  static const Color pistachio = mutedPistachio;
  static const Color sageGreen = mutedPistachio;

  // 4. Luxury Accents
  static const Color antiqueGold = Color(0xFFA77B39);
  static const Color burnishedBrass = Color(0xFF89632F);

  // 5. Typography
  static const Color deepEspresso = Color(0xFF211713);
  static const Color warmCharcoal = Color(0xFF342923);
  static const Color mutedBrown = Color(0xFF756052);

  static const Color deepCharcoal = deepEspresso;

  // Semantic Surface & Border Tokens
  static const Color background = richWarmIvory;
  static const Color surface = lightCard;
  static const Color surfaceSubtle = warmSand;
  static const Color surfaceParchment = warmSand;
  static const Color border = softChampagne;
  static const Color borderStrong = Color(0xFFB59D7D);

  // Semantic Content Tokens
  static const Color textPrimary = deepEspresso;
  static const Color textSecondary = warmCharcoal;
  static const Color textMuted = mutedBrown;

  // Semantic Action & Feedback Tokens
  static const Color primary = royalBurgundy;
  static const Color primaryDeep = deepOxblood;
  static const Color secondary = deepForestGreen;
  static const Color error = Color(0xFF9E1F28);
}
