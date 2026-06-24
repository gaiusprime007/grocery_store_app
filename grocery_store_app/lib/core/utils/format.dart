import 'package:intl/intl.dart';

/// Formatting helpers (currency, dates). Ghana defaults — the app targets GHS.
class Format {
  Format._();

  static final NumberFormat _currency = NumberFormat.currency(
    locale: 'en_GH',
    symbol: 'GH₵ ',
    decimalDigits: 2,
  );

  static String money(num? amount) => _currency.format(amount ?? 0);

  static String date(String? iso) {
    if (iso == null) return '';
    final dt = DateTime.tryParse(iso);
    if (dt == null) return iso;
    return DateFormat('MMM d, y · h:mm a').format(dt.toLocal());
  }

  static String shortDate(String? iso) {
    if (iso == null) return '';
    final dt = DateTime.tryParse(iso);
    if (dt == null) return iso;
    return DateFormat('MMM d, y').format(dt.toLocal());
  }
}
