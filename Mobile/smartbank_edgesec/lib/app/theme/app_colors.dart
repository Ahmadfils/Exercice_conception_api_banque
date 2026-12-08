import 'package:flutter/material.dart';

/// Palette de couleurs — UNIQUEMENT les 6 couleurs autorisées.
/// Aucune autre couleur ne doit être utilisée dans l'application.
abstract final class AppColors {
  /// Blanc — Fonds, cartes, textes sur fond sombre
  static const Color white = Color(0xFFFFFFFF);

  /// Vert — Boutons principaux, succès, confirmations
  static const Color green = Color(0xFF008000);

  /// Rouge — Erreurs, alertes, transactions refusées
  static const Color red = Color(0xFFFF0000);

  /// Noir — Textes principaux, mode sombre
  static const Color black = Color(0xFF000000);

  /// Bleu — Navigation, liens, informations
  static const Color blue = Color(0xFF0000FF);

  /// Gris — Textes secondaires, bordures, états neutres
  static const Color grey = Color(0xFF808080);

  // ─── Variantes avec transparence (palette autorisée + opacité) ───

  /// Gris clair — surfaces secondaires (grey avec 12 % opacité)
  static const Color greyLight = Color(0x1F808080);

  /// Vert foncé — états pressés (green avec 80 % opacité)
  static const Color greenDark = Color(0xCC008000);

  /// Noir 87 % — textes principaux sur fond blanc
  static const Color blackText = Color(0xDE000000);

  /// Noir 54 % — textes secondaires
  static const Color blackSecondary = Color(0x8A000000);

  /// Blanc 70 % — textes sur fond sombre
  static const Color whiteMuted = Color(0xB3FFFFFF);

  /// Vert 10 % — fond de succès léger
  static const Color greenBackground = Color(0x1A008000);

  /// Rouge 10 % — fond d'erreur léger
  static const Color redBackground = Color(0x1AFF0000);

  /// Bleu 10 % — fond informatif léger
  static const Color blueBackground = Color(0x1A0000FF);

  /// Noir surface — fond mode sombre
  static const Color darkSurface = Color(0xFF0A0A0A);

  /// Noir légèrement élevé — cartes mode sombre
  static const Color darkCard = Color(0xFF1A1A1A);

  /// Noir intermédiaire — séparateurs mode sombre
  static const Color darkDivider = Color(0xFF2A2A2A);
}
