import 'package:flutter/material.dart';

class AppColors {
  // Primaire
  static const Color primary = Color(0xFF1565C0);      // Bleu profond
  static const Color primaryLight = Color(0xFF1E88E5);
  static const Color primaryDark = Color(0xFF0D47A1);

  // Secondaire
  static const Color secondary = Color(0xFF00ACC1);    // Cyan
  static const Color accent = Color(0xFFFF7043);       // Orange urgence

  // Statuts
  static const Color statusCreee = Color(0xFF90A4AE);
  static const Color statusNotifiee = Color(0xFF42A5F5);
  static const Color statusAcceptee = Color(0xFF66BB6A);
  static const Color statusEnCours = Color(0xFFFFCA28);
  static const Color statusRealisee = Color(0xFF26A69A);
  static const Color statusConfirmee = Color(0xFF42A5F5);
  static const Color statusEvaluee = Color(0xFFAB47BC);
  static const Color statusCloturee = Color(0xFF78909C);

  // Utilitaires
  static const Color success = Color(0xFF43A047);
  static const Color warning = Color(0xFFFB8C00);
  static const Color error = Color(0xFFE53935);
  static const Color background = Color(0xFFF5F7FA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);
  static const Color divider = Color(0xFFE0E0E0);

  static Color statutColor(String statut) {
    switch (statut) {
      case 'CREEE': return statusCreee;
      case 'NOTIFIEE': return statusNotifiee;
      case 'ACCEPTEE': return statusAcceptee;
      case 'EN_COURS': return statusEnCours;
      case 'REALISEE': return statusRealisee;
      case 'CONFIRMEE': return statusConfirmee;
      case 'EVALUEE': return statusEvaluee;
      case 'CLOTUREE': return statusCloturee;
      default: return statusCreee;
    }
  }
}
