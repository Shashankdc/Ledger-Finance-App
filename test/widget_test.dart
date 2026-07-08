import 'package:flutter_test/flutter_test.dart';
import 'package:ledger/core/utils/formatters.dart';
import 'package:ledger/data/models/budget.dart';
import 'package:ledger/data/models/category.dart';
import 'package:ledger/data/models/goal.dart';

void main() {
  group('Formatters', () {
    test('formats minor units as INR with Indian grouping', () {
      expect(Formatters.money(123456), '₹1,234.56');
      expect(Formatters.money(12345678), '₹1,23,456.78'); // lakh grouping
      expect(Formatters.money(0), '₹0.00');
    });

    test('signs income and expenses', () {
      expect(Formatters.signedMoney(5200, isIncome: true), '+₹52.00');
      expect(Formatters.signedMoney(875, isIncome: false), '-₹8.75');
    });

    test('labels today and yesterday', () {
      final now = DateTime.now();
      expect(Formatters.dayHeader(now), 'Today');
      expect(
        Formatters.dayHeader(now.subtract(const Duration(days: 1))),
        'Yesterday',
      );
    });
  });

  group('BudgetProgress', () {
    const budget = Budget(id: 1, category: TxCategory.food, limitMinor: 10000);

    test('under budget', () {
      const progress = BudgetProgress(budget: budget, spentMinor: 2500);
      expect(progress.fraction, 0.25);
      expect(progress.remainingMinor, 7500);
      expect(progress.isOver, isFalse);
    });

    test('over budget clamps fraction but keeps ratio', () {
      const progress = BudgetProgress(budget: budget, spentMinor: 15000);
      expect(progress.fraction, 1.0);
      expect(progress.ratio, 1.5);
      expect(progress.isOver, isTrue);
    });
  });

  group('GoalWithProgress', () {
    final goal = Goal(
      id: 1,
      name: 'Vacation',
      targetMinor: 100000,
      targetDate: DateTime(2027, 1, 1),
      createdAt: DateTime(2026, 1, 1),
    );

    test('sums contributions', () {
      final progress = GoalWithProgress(
        goal: goal,
        contributions: [
          GoalContribution(
              id: 1, goalId: 1, amountMinor: 30000, date: DateTime(2026, 2, 1)),
          GoalContribution(
              id: 2, goalId: 1, amountMinor: 20000, date: DateTime(2026, 3, 1)),
        ],
      );
      expect(progress.savedMinor, 50000);
      expect(progress.fraction, 0.5);
      expect(progress.remainingMinor, 50000);
      expect(progress.isComplete, isFalse);
    });

    test('complete when saved >= target', () {
      final progress = GoalWithProgress(
        goal: goal,
        contributions: [
          GoalContribution(
              id: 1, goalId: 1, amountMinor: 120000, date: DateTime(2026, 2, 1)),
        ],
      );
      expect(progress.isComplete, isTrue);
      expect(progress.fraction, 1.0);
      expect(progress.remainingMinor, 0);
    });
  });
}
