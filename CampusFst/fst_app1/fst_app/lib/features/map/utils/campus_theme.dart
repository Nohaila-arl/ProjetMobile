// ─────────────────────────────────────────────────────────────
// utils/campus_theme.dart
// Couleurs, labels et icônes des catégories
// ─────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import '../models/campus_models.dart';
// Production : remplacer par votre import réel
// import '../../../core/theme/app_theme.dart';

// ── Palette (miroir de AppColors) ─────────────────────────────
abstract class AppColors {
  static const primary       = Color(0xFF2A5298);
  static const secondary     = Color(0xFF4A7FDB);
  static const blue          = Color(0xFF2196F3);
  static const orange        = Color(0xFFFF6B35);
  static const green         = Color(0xFF43A047);
  static const error         = Color(0xFFE53935);
  static const warning       = Color(0xFFF9A825);
  static const background    = Color(0xFFF8F9FC);
  static const surface       = Color(0xFFFFFFFF);
  static const surfaceLight  = Color(0xFFF4F6FA);
  static const surfaceBorder = Color(0xFFE8ECF2);
  static const textPrimary   = Color(0xFF1A1A2E);
  static const textSecondary = Color(0xFF6B7280);
  static const textMuted     = Color(0xFFADB5BD);

  static const brandGradientVertical = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [primary, secondary],
  );
}

// ── Couleur par catégorie ──────────────────────────────────────
Color categoryColor(MarkerCategory cat) {
  switch (cat) {
    case MarkerCategory.tous:      return AppColors.textMuted;
    case MarkerCategory.amphis:    return AppColors.blue;
    case MarkerCategory.blocs:     return AppColors.orange;
    case MarkerCategory.services:  return AppColors.orange;
    case MarkerCategory.batiments: return AppColors.green;
    case MarkerCategory.toilettes: return const Color(0xFF06B6D4);
    case MarkerCategory.papeterie: return const Color(0xFFA78BFA);
  }
}

// ── Couleur d'accent d'un marker ──────────────────────────────
Color markerAccentColor(CampusLocation loc) {
  switch (loc.id) {
    case 'BIB': case 'NB': case 'CED': case 'ADM': case 'MOS': case 'BUV':
      return AppColors.orange;
    case 'SPT':
      return AppColors.blue;
    case 'A4': case 'A5': case 'A3': case 'A6': case 'AC': case 'A2':
      return AppColors.blue;
    default:
      return categoryColor(loc.category);
  }
}

// ── Label lisible ─────────────────────────────────────────────
String categoryLabel(MarkerCategory cat) {
  switch (cat) {
    case MarkerCategory.tous:      return 'Tous';
    case MarkerCategory.amphis:    return 'Amphis';
    case MarkerCategory.services:  return 'Services';
    case MarkerCategory.batiments: return 'Bâtiments';
    case MarkerCategory.blocs:     return 'Blocs';
    case MarkerCategory.toilettes: return 'Toilettes';
    case MarkerCategory.papeterie: return 'Papeterie';
  }
}

// ── Icône ─────────────────────────────────────────────────────
IconData categoryIcon(MarkerCategory cat) {
  switch (cat) {
    case MarkerCategory.tous:      return Icons.grid_view_rounded;
    case MarkerCategory.amphis:    return Icons.account_balance_rounded;
    case MarkerCategory.services:  return Icons.room_service_rounded;
    case MarkerCategory.batiments: return Icons.domain_rounded;
    case MarkerCategory.blocs:     return Icons.apartment_rounded;
    case MarkerCategory.toilettes: return Icons.wc_rounded;
    case MarkerCategory.papeterie: return Icons.print_rounded;
  }
}
