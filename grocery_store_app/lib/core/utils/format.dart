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

  /// "Just now" / "5m ago" / "3h ago" / "2d ago", falling back to a date once
  /// it's older than a week. Used by the notifications feed, where "when"
  /// matters more than the exact timestamp.
  static String relativeTime(String? iso) {
    if (iso == null) return '';
    final dt = DateTime.tryParse(iso);
    if (dt == null) return iso;
    final diff = DateTime.now().difference(dt.toLocal());
    if (diff.isNegative || diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return shortDate(iso);
  }
}
