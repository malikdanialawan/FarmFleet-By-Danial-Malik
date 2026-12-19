import 'package:intl/intl.dart';

abstract final class AppFormatters {
  static final NumberFormat _pkrNumberFormat = NumberFormat('#,##0', 'en_US');
  static final DateFormat _dateFormat = DateFormat('d MMM yyyy', 'en_US');

  /// Formats PKR amounts as "Rs. 4,500" (AGENTS.md Rule 9).
  static String formatPkr(num amount) {
    final rounded = amount.round();
    if (rounded < 0) {
      return '-Rs. ${_pkrNumberFormat.format(rounded.abs())}';
    }
    return 'Rs. ${_pkrNumberFormat.format(rounded)}';
  }

  /// Formats dates as "12 Jan 2025" (AGENTS.md Rule 9).
  static String formatDate(DateTime date) {
    return _dateFormat.format(date);
  }
}
