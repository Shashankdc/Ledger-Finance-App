import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'local/database.dart';
import 'repositories/budget_repository.dart';
import 'repositories/cloud/cloud_sync_service.dart';
import 'repositories/goal_repository.dart';
import 'repositories/transaction_repository.dart';

/// Composition root for the data layer. Everything below the UI is swappable
/// here (e.g. Drift -> Firestore) without touching feature code.

final databaseProvider = Provider<LedgerDatabase>((ref) {
  final db = LedgerDatabase();
  ref.onDispose(db.close);
  return db;
});

final transactionRepositoryProvider = Provider<TransactionRepository>(
  (ref) => DriftTransactionRepository(ref.watch(databaseProvider)),
);

final budgetRepositoryProvider = Provider<BudgetRepository>(
  (ref) => DriftBudgetRepository(ref.watch(databaseProvider)),
);

final goalRepositoryProvider = Provider<GoalRepository>(
  (ref) => DriftGoalRepository(ref.watch(databaseProvider)),
);

final cloudSyncProvider = Provider<CloudSyncService>(
  (ref) => NoopCloudSyncService(),
);

/// Overridden with the real instance in main() before runApp.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('Overridden in main()'),
);
