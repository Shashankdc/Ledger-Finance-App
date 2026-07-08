import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/providers.dart';
import '../data/sms_capture_service.dart';

/// Riverpod glue for SMS auto-capture.
///
/// The enabled flag lives in shared_preferences; when it's on,
/// [smsCaptureBootstrapProvider] (watched once from the app shell) runs a
/// catch-up inbox scan and attaches the live listener.

final smsCaptureServiceProvider = Provider<SmsCaptureService>(
  (ref) => SmsCaptureService(ref.watch(transactionRepositoryProvider)),
);

class SmsCaptureEnabledNotifier extends Notifier<bool> {
  static const _key = 'sms_capture_enabled';

  @override
  bool build() =>
      ref.watch(sharedPreferencesProvider).getBool(_key) ?? false;

  /// Returns false when the user denied the SMS permission.
  Future<bool> enable() async {
    final granted =
        await ref.read(smsCaptureServiceProvider).requestPermission();
    if (!granted) return false;
    state = true;
    await ref.read(sharedPreferencesProvider).setBool(_key, true);
    return true;
  }

  Future<void> disable() async {
    state = false;
    await ref.read(sharedPreferencesProvider).setBool(_key, false);
  }
}

final smsCaptureEnabledProvider =
    NotifierProvider<SmsCaptureEnabledNotifier, bool>(
        SmsCaptureEnabledNotifier.new);

/// Runs one catch-up scan (since the last one, or 6 months back on the very
/// first run) and starts the foreground listener. Returns the number of
/// transactions imported by the catch-up scan.
final smsCaptureBootstrapProvider = FutureProvider<int>((ref) async {
  if (!SmsCaptureService.isSupported) return 0;
  if (!ref.watch(smsCaptureEnabledProvider)) return 0;

  final service = ref.read(smsCaptureServiceProvider);
  final imported = await service.scanInbox(since: ref.read(lastSmsScanProvider));
  await ref.read(lastSmsScanProvider.notifier).markNow();
  service.startListening();
  return imported;
});

class LastSmsScanNotifier extends Notifier<DateTime> {
  static const _key = 'last_sms_scan_ms';

  @override
  DateTime build() {
    final stored = ref.watch(sharedPreferencesProvider).getInt(_key);
    if (stored != null) return DateTime.fromMillisecondsSinceEpoch(stored);
    // First scan reaches 6 months back to backfill history.
    final now = DateTime.now();
    return DateTime(now.year, now.month - 6, now.day);
  }

  Future<void> markNow() async {
    final now = DateTime.now();
    state = now;
    await ref
        .read(sharedPreferencesProvider)
        .setInt(_key, now.millisecondsSinceEpoch);
  }
}

final lastSmsScanProvider =
    NotifierProvider<LastSmsScanNotifier, DateTime>(LastSmsScanNotifier.new);
