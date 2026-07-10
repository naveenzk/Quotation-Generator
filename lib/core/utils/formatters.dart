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

  /// Combines a product's description/warranty/dimensions into the single
  /// newline-separated block shown on the quotation — shared by the
  /// quotation builder and the image-framing preview so both agree with
  /// what actually ends up on the PDF.
  static String combineDescription({
    required String description,
    required String warranty,
    required String dimensions,
  }) {
    // The warranty field only needs "5 Years" typed in — this prefixes it so
    // the printed line always reads "Warranty 5 Years" (and still gets
    // picked up by the "starts with warranty" red styling in the PDF/Excel
    // output), without double-prefixing if someone still types it in full.
    final warrantyLine = warranty.isEmpty
        ? ''
        : warranty.toLowerCase().startsWith('warranty')
            ? warranty
            : 'Warranty $warranty';
    final parts = [
      description,
      if (warrantyLine.isNotEmpty && !description.contains(warrantyLine))
        warrantyLine,
      if (dimensions.isNotEmpty && !description.contains(dimensions))
        'Size: $dimensions',
    ].where((s) => s.trim().isNotEmpty);
    return parts.join('\n');
  }
}
