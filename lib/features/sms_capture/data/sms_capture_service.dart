import 'dart:io';

import 'package:another_telephony/telephony.dart';
import 'package:flutter/foundation.dart';

import '../../../data/repositories/transaction_repository.dart';
import '../domain/sms_categorizer.dart';
import '../domain/sms_parser.dart';

/// Reads bank/UPI SMS and turns them into transactions.
///
/// Android-only ([isSupported] guards every entry point). Two paths:
///  * [scanInbox] — bulk import of everything received since the last scan
///    (first run: the past 6 months). Called on app start and from settings.
///  * [startListening] — live capture of messages arriving while the app is
///    in the foreground. Missed ones are picked up by the next scan.
class SmsCaptureService {
  SmsCaptureService(this._transactions);

  final TransactionRepository _transactions;
  final Telephony _telephony = Telephony.instance;

  static bool get isSupported => !kIsWeb && Platform.isAndroid;

  /// Shows the system permission dialog if needed. False = denied.
  Future<bool> requestPermission() async {
    if (!isSupported) return false;
    return await _telephony.requestPhoneAndSmsPermissions ?? false;
  }

  /// Imports transactional SMS received after [since]. Returns how many new
  /// transactions were created (duplicates are skipped via smsRef).
  Future<int> scanInbox({required DateTime since}) async {
    if (!isSupported) return 0;

    final messages = await _telephony.getInboxSms(
      columns: [SmsColumn.ADDRESS, SmsColumn.BODY, SmsColumn.DATE],
      filter: SmsFilter.where(SmsColumn.DATE)
          .greaterThan(since.millisecondsSinceEpoch.toString()),
    );

    var imported = 0;
    for (final message in messages) {
      if (await _handleMessage(
        message.address ?? '',
        message.body ?? '',
        message.date != null
            ? DateTime.fromMillisecondsSinceEpoch(message.date!)
            : DateTime.now(),
      )) {
        imported++;
      }
    }
    return imported;
  }

  /// Foreground listener for messages arriving while the app is open.
  void startListening() {
    if (!isSupported) return;
    _telephony.listenIncomingSms(
      onNewMessage: (SmsMessage message) {
        _handleMessage(
          message.address ?? '',
          message.body ?? '',
          DateTime.now(),
        );
      },
      listenInBackground: false,
    );
  }

  /// Parse → categorize → insert. Returns true if a new row was created.
  Future<bool> _handleMessage(String sender, String body, DateTime date) {
    final parsed = SmsParser.parse(sender, body, date);
    if (parsed == null) return Future.value(false);

    return _transactions.add(
      merchant: parsed.merchant,
      category: SmsCategorizer.categorize(
        parsed.merchant,
        body,
        isIncome: parsed.isIncome,
      ),
      amountMinor: parsed.amountMinor,
      isIncome: parsed.isIncome,
      date: parsed.date,
      note: 'Auto-captured from SMS',
      smsRef: parsed.smsRef,
    );
  }
}
