import 'package:intl/intl.dart';

/// Central formatting helpers (currency, dates, numbers).
abstract final class Formatters {
  static final NumberFormat _amount = NumberFormat('#,##0', 'en_US');
  static final NumberFormat _amountDecimal = NumberFormat('#,##0.##', 'en_US');
  static final DateFormat date = DateFormat('dd MMM yyyy');
  static final DateFormat dateLong = DateFormat('EEEE, MMMM d, yyyy');
  static final DateFormat dateTime = DateFormat('dd MMM yyyy, hh:mm a');
  static final DateFormat monthShort = DateFormat('MMM yy');

  /// e.g. `96,000`
  static String amount(num value) => _amount.format(value);

  /// e.g. `1,234.56`
  static String amountDecimal(num value) => _amountDecimal.format(value);

  /// e.g. `Rs 96,000` (currency symbol from settings). Rounds to the
  /// nearest whole number by design.
  static String money(num value, {String symbol = 'Rs'}) =>
      '$symbol ${_amount.format(value)}';
}
