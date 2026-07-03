import 'package:intl/intl.dart';

class StringUtils {
  static String formatCurrency(double amount) {
    if (amount >= 1000000) {
      return '${(amount / 1000000).toStringAsFixed(1)}M';
    } else if (amount >= 1000) {
      // 14000 -> 14k
      return '${(amount / 1000).toStringAsFixed(0)}k';
    } else {
      return NumberFormat.currency(
        symbol: '\$',
        decimalDigits: 2,
      ).format(amount);
    }
  }

  static String formatPrice(double amount) {
    if (amount >= 1000000) {
      return '${(amount / 1000000).toStringAsFixed(1)}M';
    } else if (amount >= 1000) {
      double kValue = amount / 1000;
      return '${kValue.toStringAsFixed(kValue == kValue.toInt() ? 0 : 1)}k';
    }
    return '${amount.toStringAsFixed(2)}\$';
  }

  static String formatFullPrice(double amount) {
    final formatter = NumberFormat('#,##0.00', 'en_US');
    return '${formatter.format(amount)}\$';
  }
}
