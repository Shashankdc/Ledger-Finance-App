import '../../../data/models/category.dart';

/// Best-effort keyword mapping from merchant/SMS text to a category.
/// Anything unrecognized lands in [TxCategory.other]; the user can
/// recategorize via long-press → Edit on the transaction.
abstract final class SmsCategorizer {
  static const Map<TxCategory, List<String>> _keywords = {
    TxCategory.food: [
      'zomato', 'swiggy', 'dominos', 'domino\'s', 'mcdonald', 'kfc',
      'pizza', 'cafe', 'restaurant', 'eatsure', 'faasos', 'biryani',
      'dunkin', 'starbucks', 'barbeque', 'haldiram', 'blinkit', 'zepto',
      'bigbasket', 'instamart', 'grofers', 'milk', 'bakery',
    ],
    TxCategory.transport: [
      'uber', 'ola', 'rapido', 'irctc', 'redbus', 'metro', 'petrol',
      'diesel', 'fuel', 'hpcl', 'iocl', 'bpcl', 'indian oil', 'fastag',
      'parking', 'makemytrip', 'goibibo', 'indigo', 'air india', 'spicejet',
    ],
    TxCategory.bills: [
      'jio', 'airtel', 'vi ', 'vodafone', 'bsnl', 'electricity', 'bescom',
      'mseb', 'tneb', 'recharge', 'dth', 'tata sky', 'broadband', 'wifi',
      'gas', 'lpg', 'water bill', 'postpaid', 'billdesk', 'insurance',
      'lic ', 'premium',
    ],
    TxCategory.shopping: [
      'amazon', 'flipkart', 'myntra', 'ajio', 'meesho', 'nykaa', 'ikea',
      'croma', 'reliance digital', 'decathlon', 'tata cliq', 'snapdeal',
      'shoppers stop', 'lifestyle', 'zara', 'uniqlo', 'mall',
    ],
    TxCategory.entertainment: [
      'netflix', 'spotify', 'hotstar', 'prime video', 'bookmyshow', 'pvr',
      'inox', 'youtube', 'sony liv', 'zee5', 'gaana', 'steam', 'playstation',
      'game',
    ],
    TxCategory.health: [
      'pharmacy', 'apollo', 'practo', 'pharmeasy', '1mg', 'netmeds',
      'hospital', 'clinic', 'diagnostic', 'lab ', 'medplus', 'gym',
      'cult.fit', 'cultfit', 'dental',
    ],
    TxCategory.salary: [
      'salary', 'payroll', 'sal credit', 'wages', 'stipend',
    ],
  };

  /// [isIncome] steers defaults: unrecognized credits are "other" income,
  /// and salary keywords only apply to credits.
  static TxCategory categorize(String merchant, String body,
      {required bool isIncome}) {
    final haystack = '${merchant.toLowerCase()} ${body.toLowerCase()}';

    for (final entry in _keywords.entries) {
      if (entry.key == TxCategory.salary && !isIncome) continue;
      for (final keyword in entry.value) {
        if (haystack.contains(keyword)) return entry.key;
      }
    }
    return TxCategory.other;
  }
}
