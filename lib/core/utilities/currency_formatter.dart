import 'package:intl/intl.dart';

class CurrencyFormatter {
  CurrencyFormatter._();

  static final NumberFormat _wholeFormat = NumberFormat('#,##0', 'en_US');
  static final NumberFormat _decimalFormat = NumberFormat('#,##0.##', 'en_US');

  static String formatPkr(double amount) {
    final absVal = amount.abs();
    final isWhole = (absVal - absVal.truncateToDouble()).abs() < 0.005;
    final formatted =
        isWhole ? _wholeFormat.format(absVal) : _decimalFormat.format(absVal);
    final sign = amount < 0 ? '-' : '';
    return '${sign}Rs. $formatted';
  }

  static String maskedPkr() => 'Rs. •••••';
}
