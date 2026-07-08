import 'package:freezed_annotation/freezed_annotation.dart';

part 'goal.freezed.dart';
part 'goal.g.dart';

/// A savings goal (e.g. "Emergency Fund").
@freezed
class Goal with _$Goal {
  const factory Goal({
    required int id,
    required String name,
    required int targetMinor,
    required DateTime targetDate,
    required DateTime createdAt,
  }) = _Goal;

  factory Goal.fromJson(Map<String, dynamic> json) => _$GoalFromJson(json);
}

/// A single contribution toward a goal — kept as its own record so the
/// goal detail screen can show a progress history.
@freezed
class GoalContribution with _$GoalContribution {
  const factory GoalContribution({
    required int id,
    required int goalId,
    required int amountMinor,
    required DateTime date,
  }) = _GoalContribution;

  factory GoalContribution.fromJson(Map<String, dynamic> json) =>
      _$GoalContributionFromJson(json);
}

/// Goal + its contributions, with derived progress. Computed in the
/// repository layer; never persisted.
@freezed
class GoalWithProgress with _$GoalWithProgress {
  const factory GoalWithProgress({
    required Goal goal,
    required List<GoalContribution> contributions,
  }) = _GoalWithProgress;

  const GoalWithProgress._();

  int get savedMinor =>
      contributions.fold(0, (sum, c) => sum + c.amountMinor);
  int get remainingMinor =>
      (goal.targetMinor - savedMinor).clamp(0, goal.targetMinor);
  double get fraction =>
      goal.targetMinor == 0 ? 0 : (savedMinor / goal.targetMinor).clamp(0, 1);
  bool get isComplete => savedMinor >= goal.targetMinor;
}
