import 'package:intl/intl.dart';

/// Currency + date formatting helpers.
///
/// All monetary values in Ledger are stored as integer minor units (cents)
/// to avoid floating-point drift; these helpers are the single place where
/// they become display strings.
abstract final class Formatters {
  // en_IN gives Indian digit grouping: ₹1,23,456.78.
  static final NumberFormat _currency =
      NumberFormat.currency(locale: 'en_IN', symbol: '₹');
  static final NumberFormat _currencyCompact =
      NumberFormat.compactCurrency(locale: 'en_IN', symbol: '₹');

  static final DateFormat _dayHeader = DateFormat('EEEE, MMM d');
  static final DateFormat _shortDate = DateFormat('MMM d, yyyy');
  static final DateFormat _time = DateFormat('h:mm a');
  static final DateFormat _monthShort = DateFormat('MMM');
  static final DateFormat _monthYear = DateFormat('MMMM yyyy');

  /// `123456` (minor units) -> `$1,234.56`
  static String money(int minorUnits) => _currency.format(minorUnits / 100);

  /// Signed variant used for transaction amounts: `+$52.00` / `-$8.75`.
  static String signedMoney(int minorUnits, {required bool isIncome}) =>
      '${isIncome ? '+' : '-'}${money(minorUnits.abs())}';

  /// Compact form for chart axes: `$1.2K`.
  static String moneyCompact(int minorUnits) =>
      _currencyCompact.format(minorUnits / 100);

  /// "Today" / "Yesterday" / "Friday, Jun 27" — used for list group headers.
  static String dayHeader(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(date.year, date.month, date.day);
    final diff = today.difference(day).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    return _dayHeader.format(date);
  }

  static String shortDate(DateTime date) => _shortDate.format(date);
  static String time(DateTime date) => _time.format(date);
  static String monthShort(DateTime date) => _monthShort.format(date);
  static String monthYear(DateTime date) => _monthYear.format(date);
}
