import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/goal.dart';
import '../../../data/providers.dart';

/// All goals + contribution history, live from Drift.
final goalsProvider = StreamProvider<List<GoalWithProgress>>(
  (ref) => ref.watch(goalRepositoryProvider).watchAll(),
);

/// A single goal for the detail screen.
final goalDetailProvider =
    StreamProvider.family<GoalWithProgress?, int>(
  (ref, id) => ref.watch(goalRepositoryProvider).watchGoal(id),
);
