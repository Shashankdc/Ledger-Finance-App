import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';

/// App settings persisted in shared_preferences.
///
/// Kept deliberately small: the app is dark-only by design, so the only
/// user-facing preference today is the display name used in the dashboard
/// greeting.
class UserNameNotifier extends Notifier<String> {
  static const _key = 'user_name';

  @override
  String build() =>
      ref.watch(sharedPreferencesProvider).getString(_key) ?? '';

  Future<void> setName(String name) async {
    final trimmed = name.trim();
    state = trimmed;
    final prefs = ref.read(sharedPreferencesProvider);
    if (trimmed.isEmpty) {
      await prefs.remove(_key);
    } else {
      await prefs.setString(_key, trimmed);
    }
  }
}

final userNameProvider =
    NotifierProvider<UserNameNotifier, String>(UserNameNotifier.new);
