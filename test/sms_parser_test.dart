import 'package:flutter_test/flutter_test.dart';
import 'package:ledger/data/models/category.dart';
import 'package:ledger/features/sms_capture/domain/sms_categorizer.dart';
import 'package:ledger/features/sms_capture/domain/sms_parser.dart';

void main() {
  final when = DateTime(2026, 7, 9, 14, 30);

  group('SmsParser — debits', () {
    test('HDFC UPI debit', () {
      final parsed = SmsParser.parse(
        'VM-HDFCBK',
        'Rs.249.00 debited from a/c **1234 on 09-07-26 to swiggy@icici via UPI. Ref 519876543210.',
        when,
      );
      expect(parsed, isNotNull);
      expect(parsed!.amountMinor, 24900);
      expect(parsed.isIncome, isFalse);
      expect(parsed.merchant.toLowerCase(), contains('swiggy'));
    });

    test('SBI trf debit', () {
      final parsed = SmsParser.parse(
        'BP-SBIINB',
        'Dear UPI user A/C X4321 debited by 155.0 on date 09Jul26 trf to RAPIDO Refno 519812345678. If not u? call 1800111109. -SBI',
        when,
      );
      expect(parsed, isNotNull);
      expect(parsed!.amountMinor, 15500);
      expect(parsed.isIncome, isFalse);
      expect(parsed.merchant.toLowerCase(), contains('rapido'));
    });

    test('ICICI UPI info debit', () {
      final parsed = SmsParser.parse(
        'AD-ICICIB',
        'ICICI Bank Acct XX987 debited for Rs 1,250.00 on 09-Jul-26; Info: UPI/P2M/519811112222/AMAZON PAY. Call 18002662 for dispute.',
        when,
      );
      expect(parsed, isNotNull);
      expect(parsed!.amountMinor, 125000);
      expect(parsed.isIncome, isFalse);
      expect(parsed.merchant.toLowerCase(), contains('amazon'));
    });

    test('Axis card swipe', () {
      final parsed = SmsParser.parse(
        'VK-AXISBK',
        'INR 3,499.00 spent on Axis Bank Card XX0987 at DECATHLON on 09-07-2026 18:44. Avl Lmt INR 82,120.50.',
        when,
      );
      expect(parsed, isNotNull);
      expect(parsed!.amountMinor, 349900);
      expect(parsed.isIncome, isFalse);
      expect(parsed.merchant.toLowerCase(), contains('decathlon'));
    });

    test('Kotak generic debit falls back to bank name', () {
      final parsed = SmsParser.parse(
        'VM-KOTAKB',
        'Rs.75 debited from Kotak Bank A/c x1234. Not you? Visit kotak.com/fraud',
        when,
      );
      expect(parsed, isNotNull);
      expect(parsed!.amountMinor, 7500);
      expect(parsed.merchant, 'Kotak Bank');
    });
  });

  group('SmsParser — credits', () {
    test('salary credit', () {
      final parsed = SmsParser.parse(
        'VM-HDFCBK',
        'Rs.85,000.00 credited to a/c **1234 on 01-07-26 by ACME CORP SALARY (IMPS Ref 1234567890).',
        when,
      );
      expect(parsed, isNotNull);
      expect(parsed!.amountMinor, 8500000);
      expect(parsed.isIncome, isTrue);
      expect(
        SmsCategorizer.categorize(parsed.merchant, 'salary credit',
            isIncome: true),
        TxCategory.salary,
      );
    });

    test('UPI receive', () {
      final parsed = SmsParser.parse(
        'BP-SBIINB',
        'Dear SBI User, your A/c X4321-credited by Rs.500 on 09Jul26 transfer from Rahul Sharma Ref No 519898765432 -SBI',
        when,
      );
      expect(parsed, isNotNull);
      expect(parsed!.amountMinor, 50000);
      expect(parsed.isIncome, isTrue);
    });

    test('refund is income', () {
      final parsed = SmsParser.parse(
        'AX-FLPKRT',
        'Refund of Rs.1,299.00 credited to your account for order OD1234 from Flipkart on 09-07-26.',
        when,
      );
      expect(parsed, isNotNull);
      expect(parsed!.isIncome, isTrue);
    });
  });

  group('SmsParser — rejects non-transactions', () {
    const noise = <String, String>{
      'OTP': '123456 is your OTP for txn of Rs.500.00 at Amazon. Do not share with anyone. -HDFC Bank',
      'payment reminder': 'Your credit card bill of Rs.12,340.00 is due on 15-07-26. Pay now to avoid charges.',
      'autopay preview': 'Rs.199.00 will be debited from your a/c for Spotify autopay e-mandate on 12-07-26.',
      'balance info': 'Avl Bal in A/c XX1234 is Rs.45,230.10 as on 09-07-26. -SBI',
      'promo': 'Get a personal loan of Rs.5,00,000 approved instantly! Apply now.',
      'failed txn': 'Txn of Rs.850.00 at PVR declined due to insufficient balance in a/c XX1234.',
      'payment request': 'Payment request of Rs.300.00 from cablewala@upi is pending. Approve in your UPI app.',
      'no amount': 'Your a/c XX1234 has been debited. Call bank for details.',
    };

    for (final entry in noise.entries) {
      test('ignores ${entry.key}', () {
        expect(SmsParser.parse('VM-HDFCBK', entry.value, when), isNull);
      });
    }
  });

  group('SmsParser — dedup ref', () {
    test('same message yields same ref, different message differs', () {
      const sender = 'VM-HDFCBK';
      const body = 'Rs.249.00 debited from a/c **1234 to swiggy@icici via UPI.';
      final a = SmsParser.buildRef(sender, body, when);
      final b = SmsParser.buildRef(sender, body, when);
      final c = SmsParser.buildRef(sender, '$body Ref 2', when);
      expect(a, b);
      expect(a, isNot(c));
    });
  });

  group('SmsCategorizer', () {
    test('maps known merchants', () {
      expect(
        SmsCategorizer.categorize('Swiggy', '', isIncome: false),
        TxCategory.food,
      );
      expect(
        SmsCategorizer.categorize('Uber India', '', isIncome: false),
        TxCategory.transport,
      );
      expect(
        SmsCategorizer.categorize('Jio Prepaid', 'recharge successful',
            isIncome: false),
        TxCategory.bills,
      );
      expect(
        SmsCategorizer.categorize('Myntra', '', isIncome: false),
        TxCategory.shopping,
      );
      expect(
        SmsCategorizer.categorize('BookMyShow', '', isIncome: false),
        TxCategory.entertainment,
      );
      expect(
        SmsCategorizer.categorize('Apollo Pharmacy', '', isIncome: false),
        TxCategory.health,
      );
    });

    test('salary only applies to credits', () {
      expect(
        SmsCategorizer.categorize('Acme Corp', 'salary credited',
            isIncome: true),
        TxCategory.salary,
      );
      expect(
        SmsCategorizer.categorize('Acme Corp', 'salary advance repaid',
            isIncome: false),
        TxCategory.other,
      );
    });

    test('unknown merchant falls back to other', () {
      expect(
        SmsCategorizer.categorize('Random Store 42', '', isIncome: false),
        TxCategory.other,
      );
    });
  });
}
