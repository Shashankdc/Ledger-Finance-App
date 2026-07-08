import 'package:drift/drift.dart';

import '../local/database.dart';
import '../models/goal.dart';

/// Savings goals contract.
abstract interface class GoalRepository {
  /// All goals with their contribution history, newest goal first.
  Stream<List<GoalWithProgress>> watchAll();

  /// A single goal (emits again whenever a contribution is added).
  Stream<GoalWithProgress?> watchGoal(int id);

  Future<void> addGoal({
    required String name,
    required int targetMinor,
    required DateTime targetDate,
  });

  Future<void> contribute(int goalId, int amountMinor, DateTime date);

  Future<void> deleteGoal(int id);
}

class DriftGoalRepository implements GoalRepository {
  DriftGoalRepository(this._db);

  final LedgerDatabase _db;

  @override
  Stream<List<GoalWithProgress>> watchAll() {
    // A join keeps one stream reactive to both goals and contributions.
    final query = _db.select(_db.goals).join([
      leftOuterJoin(
        _db.goalContributions,
        _db.goalContributions.goalId.equalsExp(_db.goals.id),
      ),
    ])
      ..orderBy([
        OrderingTerm.desc(_db.goals.createdAt),
        OrderingTerm.desc(_db.goalContributions.date),
      ]);

    return query.watch().map(_groupRows);
  }

  @override
  Stream<GoalWithProgress?> watchGoal(int id) {
    final query = _db.select(_db.goals).join([
      leftOuterJoin(
        _db.goalContributions,
        _db.goalContributions.goalId.equalsExp(_db.goals.id),
      ),
    ])
      ..where(_db.goals.id.equals(id))
      ..orderBy([OrderingTerm.desc(_db.goalContributions.date)]);

    return query.watch().map((rows) {
      final grouped = _groupRows(rows);
      return grouped.isEmpty ? null : grouped.first;
    });
  }

  List<GoalWithProgress> _groupRows(List<TypedResult> rows) {
    final byGoal = <int, GoalWithProgress>{};
    for (final row in rows) {
      final goalRow = row.readTable(_db.goals);
      final contributionRow = row.readTableOrNull(_db.goalContributions);

      final existing = byGoal[goalRow.id] ??
          GoalWithProgress(
            goal: Goal(
              id: goalRow.id,
              name: goalRow.name,
              targetMinor: goalRow.targetMinor,
              targetDate: goalRow.targetDate,
              createdAt: goalRow.createdAt,
            ),
            contributions: const [],
          );

      byGoal[goalRow.id] = contributionRow == null
          ? existing
          : existing.copyWith(contributions: [
              ...existing.contributions,
              GoalContribution(
                id: contributionRow.id,
                goalId: contributionRow.goalId,
                amountMinor: contributionRow.amountMinor,
                date: contributionRow.date,
              ),
            ]);
    }
    return byGoal.values.toList();
  }

  @override
  Future<void> addGoal({
    required String name,
    required int targetMinor,
    required DateTime targetDate,
  }) {
    return _db.into(_db.goals).insert(GoalsCompanion.insert(
          name: name,
          targetMinor: targetMinor,
          targetDate: targetDate,
          createdAt: DateTime.now(),
        ));
  }

  @override
  Future<void> contribute(int goalId, int amountMinor, DateTime date) {
    return _db.into(_db.goalContributions).insert(
          GoalContributionsCompanion.insert(
            goalId: goalId,
            amountMinor: amountMinor,
            date: date,
          ),
        );
  }

  @override
  Future<void> deleteGoal(int id) =>
      (_db.delete(_db.goals)..where((g) => g.id.equals(id))).go();
}
