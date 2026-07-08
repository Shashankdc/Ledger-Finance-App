import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/budget/presentation/budget_screen.dart';
import '../../features/dashboard/presentation/dashboard_screen.dart';
import '../../features/goals/presentation/goal_detail_screen.dart';
import '../../features/goals/presentation/goals_screen.dart';
import '../../features/shell/app_shell.dart';
import '../../data/models/transaction_entry.dart';
import '../../features/transactions/presentation/add_transaction_screen.dart';
import '../../features/transactions/presentation/transactions_screen.dart';

/// Route paths in one place so navigation calls never use raw strings.
abstract final class Routes {
  static const dashboard = '/dashboard';
  static const transactions = '/transactions';
  static const addTransaction = '/transactions/add';
  static const editTransaction = '/transactions/edit';
  static const budget = '/budget';
  static const goals = '/goals';

  static String goalDetail(int id) => '/goals/$id';
}

final _rootNavigatorKey = GlobalKey<NavigatorState>();

/// Four persistent tabs via an indexed-stack shell; form/detail screens push
/// on the root navigator so they slide over the bottom bar.
final appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: Routes.dashboard,
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          AppShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(routes: [
          GoRoute(
            path: Routes.dashboard,
            builder: (context, state) => const DashboardScreen(),
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: Routes.transactions,
            builder: (context, state) => const TransactionsScreen(),
            routes: [
              GoRoute(
                path: 'add',
                parentNavigatorKey: _rootNavigatorKey,
                pageBuilder: (context, state) => const MaterialPage(
                  fullscreenDialog: true,
                  child: AddTransactionScreen(),
                ),
              ),
              GoRoute(
                path: 'edit',
                parentNavigatorKey: _rootNavigatorKey,
                pageBuilder: (context, state) => MaterialPage(
                  fullscreenDialog: true,
                  child: AddTransactionScreen(
                    existing: state.extra as TransactionEntry?,
                  ),
                ),
              ),
            ],
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: Routes.budget,
            builder: (context, state) => const BudgetScreen(),
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: Routes.goals,
            builder: (context, state) => const GoalsScreen(),
            routes: [
              GoRoute(
                path: ':id',
                parentNavigatorKey: _rootNavigatorKey,
                builder: (context, state) => GoalDetailScreen(
                  goalId: int.parse(state.pathParameters['id']!),
                ),
              ),
            ],
          ),
        ]),
      ],
    ),
  ],
);
