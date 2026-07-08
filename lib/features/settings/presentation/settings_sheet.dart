import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/settings/settings_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/providers.dart';
import '../../sms_capture/data/sms_capture_service.dart';
import '../../sms_capture/providers/sms_capture_providers.dart';

/// App settings: SMS auto-capture, display name, and the data-reset switch.
Future<void> showSettingsSheet(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (context) => const _SettingsSheet(),
  );
}

class _SettingsSheet extends ConsumerStatefulWidget {
  const _SettingsSheet();

  @override
  ConsumerState<_SettingsSheet> createState() => _SettingsSheetState();
}

class _SettingsSheetState extends ConsumerState<_SettingsSheet> {
  bool _scanning = false;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final captureEnabled = ref.watch(smsCaptureEnabledProvider);
    final userName = ref.watch(userNameProvider);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.xxl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Settings', style: textTheme.titleLarge),
          const SizedBox(height: AppSpacing.lg),

          if (SmsCaptureService.isSupported) ...[
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              secondary: const Icon(LucideIcons.messageSquare,
                  color: AppColors.accent, size: 20),
              title: Text('SMS auto-capture', style: textTheme.titleSmall),
              subtitle: Text(
                'Log bank & UPI debit/credit messages automatically',
                style: textTheme.bodySmall,
              ),
              value: captureEnabled,
              activeTrackColor: AppColors.accent,
              onChanged: (value) => _toggleCapture(enable: value),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              enabled: captureEnabled && !_scanning,
              leading: _scanning
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(LucideIcons.refreshCw,
                      color: AppColors.textSecondary, size: 20),
              title: Text('Scan SMS inbox now', style: textTheme.titleSmall),
              subtitle: Text(
                captureEnabled
                    ? 'Import messages received since the last scan'
                    : 'Enable auto-capture first',
                style: textTheme.bodySmall,
              ),
              onTap: _scanNow,
            ),
            const Divider(height: AppSpacing.xl),
          ],

          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(LucideIcons.user,
                color: AppColors.textSecondary, size: 20),
            title: Text('Your name', style: textTheme.titleSmall),
            subtitle: Text(
              userName.isEmpty ? 'Used in the dashboard greeting' : userName,
              style: textTheme.bodySmall,
            ),
            onTap: _editName,
          ),
          const Divider(height: AppSpacing.xl),

          ListTile(
            contentPadding: EdgeInsets.zero,
            leading:
                const Icon(LucideIcons.trash2, color: AppColors.expense, size: 20),
            title: Text(
              'Clear all data',
              style: textTheme.titleSmall!.copyWith(color: AppColors.expense),
            ),
            subtitle: Text(
              'Delete every transaction, budget and goal — including demo data',
              style: textTheme.bodySmall,
            ),
            onTap: _confirmClear,
          ),
        ],
      ),
    );
  }

  Future<void> _toggleCapture({required bool enable}) async {
    final notifier = ref.read(smsCaptureEnabledProvider.notifier);
    if (!enable) {
      await notifier.disable();
      return;
    }
    final granted = await notifier.enable();
    if (!granted && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('SMS permission denied — auto-capture stays off.'),
        ),
      );
      return;
    }
    // First enable: backfill immediately so the effect is visible.
    if (granted) await _scanNow();
  }

  Future<void> _scanNow() async {
    if (_scanning) return;
    setState(() => _scanning = true);
    try {
      final service = ref.read(smsCaptureServiceProvider);
      final imported =
          await service.scanInbox(since: ref.read(lastSmsScanProvider));
      await ref.read(lastSmsScanProvider.notifier).markNow();
      service.startListening();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              imported == 0
                  ? 'No new transactions found in your SMS inbox.'
                  : 'Imported $imported transaction${imported == 1 ? '' : 's'} from SMS.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _scanning = false);
    }
  }

  Future<void> _editName() async {
    final controller =
        TextEditingController(text: ref.read(userNameProvider));
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Your name'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(hintText: 'e.g. Alex'),
          onSubmitted: (value) => Navigator.pop(dialogContext, value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (name != null) {
      await ref.read(userNameProvider.notifier).setName(name);
    }
  }

  Future<void> _confirmClear() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear all data?'),
        content: const Text(
          'Every transaction, budget and goal will be permanently deleted. '
          'This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'Delete everything',
              style: TextStyle(color: AppColors.expense),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(databaseProvider).clearAllData();
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('All data cleared. Fresh start!')),
        );
      }
    }
  }
}
