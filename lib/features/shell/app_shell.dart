import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/theme/app_colors.dart';
import '../sms_capture/providers/sms_capture_providers.dart';

/// Persistent scaffold around the four tab branches.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Kick off the SMS catch-up scan + live listener when capture is on.
    // Watching (not reading) keeps it alive and re-runs it on re-enable.
    ref.watch(smsCaptureBootstrapProvider);

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: NavigationBar(
          selectedIndex: navigationShell.currentIndex,
          onDestinationSelected: (index) => navigationShell.goBranch(
            index,
            // Tapping the active tab pops that branch back to its root.
            initialLocation: index == navigationShell.currentIndex,
          ),
          destinations: const [
            NavigationDestination(
              icon: Icon(LucideIcons.layoutDashboard),
              label: 'Dashboard',
            ),
            NavigationDestination(
              icon: Icon(LucideIcons.arrowLeftRight),
              label: 'Transactions',
            ),
            NavigationDestination(
              icon: Icon(LucideIcons.pieChart),
              label: 'Budget',
            ),
            NavigationDestination(
              icon: Icon(LucideIcons.target),
              label: 'Goals',
            ),
          ],
        ),
      ),
    );
  }
}
