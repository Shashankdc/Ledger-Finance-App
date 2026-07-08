/// Result of successfully parsing one transactional SMS.
class ParsedSms {
  const ParsedSms({
    required this.amountMinor,
    required this.isIncome,
    required this.merchant,
    required this.smsRef,
    required this.date,
  });

  /// Positive amount in paise.
  final int amountMinor;
  final bool isIncome;

  /// Best-effort counterparty: UPI payee name, merchant, or the bank itself.
  final String merchant;

  /// Stable dedup key derived from sender + body + timestamp.
  final String smsRef;
  final DateTime date;
}
