import 'package:intl/intl.dart';

class AppFormatters {
  static const String currencySymbol = 'Bs.';

  /// Convierte un valor double a un formato de moneda local con 2 decimales y el símbolo.
  static String formatCurrency(double amount) {
    return '${amount.toStringAsFixed(2)} $currencySymbol';
  }

  /// Formatea la fecha y hora de manera relativa:
  /// - Hoy a las HH:mm
  /// - Ayer a las HH:mm
  /// - dd/MM/yyyy HH:mm
  static String formatDateTimeRelative(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final dateToCheck = DateTime(date.year, date.month, date.day);

    final timeFormat = DateFormat('HH:mm');

    if (dateToCheck == today) {
      return 'Hoy a las ${timeFormat.format(date)}';
    } else if (dateToCheck == yesterday) {
      return 'Ayer a las ${timeFormat.format(date)}';
    } else {
      return DateFormat('dd/MM/yyyy HH:mm').format(date);
    }
  }

  /// Formato de fecha genérico dd/MM/yyyy
  static String formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }
}
