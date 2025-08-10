// lib/core/utils/currency_formatter.dart
import 'package:intl/intl.dart';

class CurrencyFormatter {
  static final NumberFormat _xofFormatter = NumberFormat.currency(
    locale: 'fr_FR',
    symbol: 'XOF',
    decimalDigits: 0,
  );

  static String formatXOF(double amount) {
    return _xofFormatter.format(amount);
  }

  static String formatXOFCompact(double amount) {
    if (amount >= 1000000) {
      return '${(amount / 1000000).toStringAsFixed(1)}M XOF';
    } else if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(0)}k XOF';
    } else {
      return '${amount.toStringAsFixed(0)} XOF';
    }
  }
}