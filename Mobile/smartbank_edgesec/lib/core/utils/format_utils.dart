import 'package:intl/intl.dart';

/// Utilitaires de formatage pour les montants (BIF) et les dates
abstract class FormatUtils {
  static final NumberFormat _bifFormat = NumberFormat.currency(
    locale: 'fr_BI',
    symbol: 'BIF',
    decimalDigits: 0, // BIF n'a pas de sous-unité
  );

  static final NumberFormat _bifCompact = NumberFormat.compactCurrency(
    locale: 'fr_FR',
    symbol: 'BIF',
    decimalDigits: 0,
  );

  static final DateFormat _dateTime = DateFormat('dd/MM/yyyy HH:mm', 'fr');
  static final DateFormat _dateOnly = DateFormat('dd/MM/yyyy', 'fr');
  static final DateFormat _timeOnly = DateFormat('HH:mm', 'fr');
  static final DateFormat _dateVerbose =
      DateFormat('EEEE dd MMMM yyyy', 'fr');

  /// Formate un montant en BIF : "50 000 BIF"
  static String formatBif(double amount) {
    try {
      return _bifFormat.format(amount);
    } catch (_) {
      return '${amount.toStringAsFixed(0)} BIF';
    }
  }

  /// Formate un montant compact : "50k BIF"
  static String formatBifCompact(double amount) {
    try {
      return _bifCompact.format(amount);
    } catch (_) {
      return '${amount.toStringAsFixed(0)} BIF';
    }
  }

  /// Formate une date avec heure : "30/10/2026 10:00"
  static String formatDateTime(DateTime dt) {
    try {
      return _dateTime.format(dt.toLocal());
    } catch (_) {
      final d = dt.toLocal();
      final day = d.day.toString().padLeft(2, '0');
      final month = d.month.toString().padLeft(2, '0');
      final year = d.year.toString();
      final hour = d.hour.toString().padLeft(2, '0');
      final minute = d.minute.toString().padLeft(2, '0');
      return '$day/$month/$year $hour:$minute';
    }
  }

  /// Formate une date seule : "30/10/2026"
  static String formatDate(DateTime dt) {
    try {
      return _dateOnly.format(dt.toLocal());
    } catch (_) {
      final d = dt.toLocal();
      final day = d.day.toString().padLeft(2, '0');
      final month = d.month.toString().padLeft(2, '0');
      final year = d.year.toString();
      return '$day/$month/$year';
    }
  }

  /// Formate l'heure seule : "10:00"
  static String formatTime(DateTime dt) {
    try {
      return _timeOnly.format(dt.toLocal());
    } catch (_) {
      final d = dt.toLocal();
      final hour = d.hour.toString().padLeft(2, '0');
      final minute = d.minute.toString().padLeft(2, '0');
      return '$hour:$minute';
    }
  }

  /// Formate une date verbeuse : "jeudi 30 octobre 2026"
  static String formatDateVerbose(DateTime dt) {
    try {
      return _dateVerbose.format(dt.toLocal());
    } catch (_) {
      return formatDate(dt);
    }
  }

  /// Formate une durée relative : "il y a 5 min", "hier"
  static String formatRelative(DateTime dt) {
    try {
      final now = DateTime.now();
      final diff = now.difference(dt.toLocal());

      if (diff.inSeconds < 60) return 'À l\'instant';
      if (diff.inMinutes < 60) return 'Il y a ${diff.inMinutes} min';
      if (diff.inHours < 24) return 'Il y a ${diff.inHours} h';
      if (diff.inDays == 1) return 'Hier';
      if (diff.inDays < 7) return 'Il y a ${diff.inDays} jours';
      return formatDate(dt);
    } catch (_) {
      return formatDate(dt);
    }
  }

  /// Signe d'opération pour l'affichage (+/-)
  static String operationSign(String type) {
    switch (type.toUpperCase()) {
      case 'DEPOT':
      case 'AUTORISATION_CREDIT':
        return '+';
      case 'RETRAIT':
      case 'VIREMENT':
        return '-';
      default:
        return '';
    }
  }

  /// Libellé lisible du type d'opération
  static String operationLabel(String type) {
    switch (type.toUpperCase()) {
      case 'DEPOT':
        return 'Dépôt';
      case 'RETRAIT':
        return 'Retrait';
      case 'VIREMENT':
        return 'Virement';
      case 'AUTORISATION_CREDIT':
        return 'Autorisation de crédit';
      default:
        return type;
    }
  }
}
