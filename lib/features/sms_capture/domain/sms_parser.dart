import 'parsed_sms.dart';

/// Parses Indian bank / UPI transactional SMS into [ParsedSms].
///
/// Pure Dart and side-effect free so the whole thing is unit-testable
/// without a device. Returns null for anything that isn't clearly a
/// completed debit or credit (OTPs, promos, payment reminders,
/// balance updates, failed/declined transactions).
abstract final class SmsParser {
  // -- Amount: "Rs. 1,234.56" / "INR 500" / "Rs.75" -------------------------
  static final RegExp _amount = RegExp(
    r'(?:INR|Rs\.?|₹)\s*([\d,]+(?:\.\d{1,2})?)',
    caseSensitive: false,
  );

  // SBI-style messages omit the currency marker: "debited by 155.0 on".
  static final RegExp _amountBare = RegExp(
    r'(?:debited|credited)\s+(?:by|for|with)\s*([\d,]+(?:\.\d{1,2})?)',
    caseSensitive: false,
  );

  // -- Direction --------------------------------------------------------------
  static final RegExp _debit = RegExp(
    r'\b(?:debited|debit(?:ed)?\s+(?:from|by)|spent|paid|sent|withdrawn|purchase(?:\s+of)?|txn)\b',
    caseSensitive: false,
  );
  static final RegExp _credit = RegExp(
    r'\b(?:credited|received|deposited|refund(?:ed)?|cashback)\b',
    caseSensitive: false,
  );

  // -- Noise filters -----------------------------------------------------------
  // Messages that mention money but are not completed transactions.
  static final RegExp _noise = RegExp(
    r'\b(?:otp|one\s*time\s*password|will\s+be\s+debited|due\s+(?:on|by)|'
    r'is\s+due|autopay|e-?mandate|requested|payment\s+request|has\s+requested|'
    r'declined|failed|reversed|insufficient|avl\s*bal(?:ance)?\s+(?:is|:)|'
    r'offer|discount|loan\s+(?:approved|offer)|apply|earn|win|reward\s+points)\b',
    caseSensitive: false,
  );

  // -- Merchant extraction, tried in order ----------------------------------
  // Each pattern's group(1) is the merchant/payee text.
  static final List<RegExp> _merchantPatterns = [
    // "to Merchant Name on" / "to name@upi via"  (UPI transfers)
    RegExp(r'\bto\s+([A-Za-z0-9 .&@_\-]+?)\s+(?:on|via|using|ref)\b',
        caseSensitive: false),
    // "trf to MERCHANT Refno" (SBI)
    RegExp(r'\btrf\s+to\s+([A-Za-z0-9 .&_\-]+?)\s+Refno\b',
        caseSensitive: false),
    // "at MERCHANT on" (card swipes)
    RegExp(r'\bat\s+([A-Za-z0-9 .&*_\-]+?)\s+on\s+\d',
        caseSensitive: false),
    // "Info: UPI/P2M/123456/MERCHANT" (ICICI style)
    RegExp(r'UPI/(?:P2[MA]/)?\d+/([A-Za-z0-9 &_\-]+)', caseSensitive: false),
    // "from Sender Name" for credits
    RegExp(r'\bfrom\s+([A-Za-z0-9 .&@_\-]+?)\s+(?:on|via|ref|\()',
        caseSensitive: false),
    // "by NAME on/ref/(" (credited by)
    RegExp(r'\bby\s+([A-Za-z][A-Za-z0-9 .&@_\-]{2,}?)\s*(?:\bon\b|\bref\b|\()',
        caseSensitive: false),
  ];

  /// [sender] is the SMS address (e.g. "VM-HDFCBK"); [date] the received
  /// time. Returns null when the message isn't a completed transaction.
  static ParsedSms? parse(String sender, String body, DateTime date) {
    if (_noise.hasMatch(body)) return null;

    final amountMatch = _amount.firstMatch(body) ?? _amountBare.firstMatch(body);
    if (amountMatch == null) return null;

    final isDebit = _debit.hasMatch(body);
    final isCredit = _credit.hasMatch(body);
    // Ambiguous or direction-less money mention (e.g. balance info) → skip.
    if (isDebit == isCredit) return null;

    final rupees = double.tryParse(amountMatch.group(1)!.replaceAll(',', ''));
    if (rupees == null || rupees <= 0) return null;

    return ParsedSms(
      amountMinor: (rupees * 100).round(),
      isIncome: isCredit,
      merchant: _merchant(body, sender),
      smsRef: buildRef(sender, body, date),
      date: date,
    );
  }

  /// Stable dedup key. Two 32-bit FNV-1a passes with different seeds —
  /// cheap, no crypto dependency, collision-safe enough for a personal
  /// inbox, and web-compilable (no 64-bit literals).
  static String buildRef(String sender, String body, DateTime date) {
    final input = '$sender|$body|${date.millisecondsSinceEpoch ~/ 60000}';
    final a = _fnv32(input, 0x811c9dc5);
    final b = _fnv32(input, 0x811c9dc5 ^ 0x5bd1e995);
    return 'sms-${a.toRadixString(16)}${b.toRadixString(16)}';
  }

  static int _fnv32(String input, int seed) {
    var hash = seed;
    for (final unit in input.codeUnits) {
      hash ^= unit;
      // hash *= 16777619 (FNV prime) via shift-adds, masked to 32 bits so
      // it stays exact on every platform. Refs are generated and compared
      // only on the same device, so cross-platform equality doesn't matter.
      hash = (hash +
              (hash << 1) +
              (hash << 4) +
              (hash << 7) +
              (hash << 8) +
              (hash << 24)) &
          0xFFFFFFFF;
    }
    return hash;
  }

  static String _merchant(String body, String sender) {
    for (final pattern in _merchantPatterns) {
      final match = pattern.firstMatch(body);
      if (match != null) {
        final raw = match.group(1)!.trim();
        final cleaned = _cleanMerchant(raw);
        if (cleaned.isNotEmpty) return cleaned;
      }
    }
    return _bankFromSender(sender);
  }

  static String _cleanMerchant(String raw) {
    var name = raw;
    // "name@okhdfcbank" → "name"
    if (name.contains('@')) name = name.split('@').first;
    // Collapse whitespace, strip trailing punctuation/reference junk.
    name = name.replaceAll(RegExp(r'\s+'), ' ').trim();
    name = name.replaceAll(RegExp(r'[.\-_*]+$'), '').trim();
    if (name.length < 2) return '';
    // Title-case ALL-CAPS names for a nicer list.
    if (name == name.toUpperCase()) {
      name = name
          .toLowerCase()
          .split(' ')
          .map((w) => w.isEmpty ? w : w[0].toUpperCase() + w.substring(1))
          .join(' ');
    }
    return name;
  }

  /// "VM-HDFCBK" / "AD-SBIINB" → "HDFC Bank" etc.; last resort label.
  static String _bankFromSender(String sender) {
    final s = sender.toUpperCase();
    if (s.contains('HDFC')) return 'HDFC Bank';
    if (s.contains('SBI')) return 'SBI';
    if (s.contains('ICICI')) return 'ICICI Bank';
    if (s.contains('AXIS')) return 'Axis Bank';
    if (s.contains('KOTAK')) return 'Kotak Bank';
    if (s.contains('PAYTM')) return 'Paytm';
    if (s.contains('IDFC')) return 'IDFC First';
    if (s.contains('PNB')) return 'PNB';
    if (s.contains('BOB')) return 'Bank of Baroda';
    return 'Bank transaction';
  }
}
