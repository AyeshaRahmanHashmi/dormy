import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/tool_scaffold.dart';
import '../../../../core/config/env.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _pickTime(
    BuildContext context,
    int hour,
    int minute,
    void Function(TimeOfDay) onPicked,
  ) async {
    final t = await showTimePicker(
        context: context, initialTime: TimeOfDay(hour: hour, minute: minute));
    if (t != null) onPicked(t);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final t = Theme.of(context).textTheme;
    final profile = ref.watch(profileProvider);
    final n = ref.watch(notifSettingsProvider);
    final notifier = ref.read(notifSettingsProvider.notifier);

    Widget header(String s) => Padding(
          padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
          child: Text(s,
              style: t.titleSmall?.copyWith(
                  color: AppColors.lavenderDeep, fontWeight: FontWeight.w800)),
        );

    const dayOptions = [(0, 'On the day'), (1, '1 day before'), (2, '2 days'), (3, '3 days'), (7, '1 week')];

    return ToolScaffold(
      title: l.settings,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          header(l.language),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'en', label: Text('English')),
                  ButtonSegment(value: 'ur', label: Text('اردو')),
                ],
                selected: {profile?.languageCode ?? 'en'},
                onSelectionChanged: (s) =>
                    ref.read(profileProvider.notifier).setLanguage(s.first),
              ),
            ),
          ),
          header('Notifications & reminders'),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  activeColor: AppColors.lavenderDeep,
                  title: const Text('Enable notifications'),
                  subtitle: const Text('Deadlines, events and your own reminders.'),
                  value: n.enabled,
                  onChanged: (v) async {
                    final ok = await notifier.setEnabled(v);
                    if (!ok && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                          content: Text(
                              'Permission denied. Allow notifications for Dormy in your phone settings.')));
                    }
                  },
                ),
                AnimatedSize(
                  duration: 300.ms,
                  curve: Curves.easeOutCubic,
                  child: !n.enabled
                      ? const SizedBox(width: double.infinity)
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Divider(height: 1),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
                              child: Text('Remind me for deadlines & events',
                                  style: t.titleSmall),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              child: Wrap(
                                spacing: 8,
                                children: [
                                  for (final (d, label) in dayOptions)
                                    ChoiceChip(
                                      label: Text(label),
                                      selected: n.daysBefore == d,
                                      onSelected: (_) =>
                                          notifier.update(n.copyWith(daysBefore: d)),
                                    ),
                                ],
                              ),
                            ),
                            ListTile(
                              leading: const Icon(Icons.schedule_outlined),
                              title: const Text('Deadline reminder time'),
                              trailing: Text(
                                  TimeOfDay(hour: n.reminderHour, minute: n.reminderMinute)
                                      .format(context),
                                  style: t.titleSmall),
                              onTap: () => _pickTime(
                                  context,
                                  n.reminderHour,
                                  n.reminderMinute,
                                  (p) => notifier.update(n.copyWith(
                                      reminderHour: p.hour, reminderMinute: p.minute))),
                            ),
                            const Divider(height: 1),
                            SwitchListTile(
                              activeColor: AppColors.lavenderDeep,
                              title: const Text('Daily checklist nudge'),
                              subtitle: const Text('A gentle reminder to do one next step.'),
                              value: n.dailyEnabled,
                              onChanged: (v) => notifier.update(n.copyWith(dailyEnabled: v)),
                            ),
                            if (n.dailyEnabled)
                              ListTile(
                                leading: const Icon(Icons.access_time),
                                title: const Text('Nudge time'),
                                trailing: Text(
                                    TimeOfDay(hour: n.dailyHour, minute: n.dailyMinute)
                                        .format(context),
                                    style: t.titleSmall),
                                onTap: () => _pickTime(
                                    context,
                                    n.dailyHour,
                                    n.dailyMinute,
                                    (p) => notifier.update(n.copyWith(
                                        dailyHour: p.hour, dailyMinute: p.minute))),
                              ),
                            const Divider(height: 1),
                            ListTile(
                              leading: const Icon(Icons.notifications_active_outlined),
                              title: const Text('Send a test notification'),
                              onTap: () => ref
                                  .read(notificationServiceProvider)
                                  .showNow('Dormy', 'Notifications are working 💜'),
                            ),
                            ListTile(
                              leading: const Icon(Icons.alarm_outlined),
                              title: const Text('Manage reminders'),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () => context.push('/reminders'),
                            ),
                          ],
                        ),
                ),
              ],
            ),
          ),
          header('AI assistant'),
          Card(
            child: ListTile(
              leading: const Icon(Icons.auto_awesome_outlined),
              title: const Text('Check AI connection'),
              subtitle: Text(Env.hasGemini
                  ? 'Model: ${Env.geminiModel}  ·  key ends …${Env.geminiApiKey.substring(Env.geminiApiKey.length - 4)}'
                  : dotenv.isInitialized
                  ? '.env loaded but GEMINI_API_KEY is empty or missing'
                  : '.env was not loaded (check pubspec assets, then rebuild)'),
              onTap: () async {
                final m = ScaffoldMessenger.of(context);
                m
                  ..hideCurrentSnackBar()
                  ..showSnackBar(const SnackBar(content: Text('Contacting Gemini…')));
                final problem = await ref.read(geminiServiceProvider).check();
                m
                  ..hideCurrentSnackBar()
                  ..showSnackBar(SnackBar(content: Text(problem ?? 'AI is working ✓')));
              },
            ),
          ),
          header('Data & privacy'),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.event_busy_outlined),
                  title: const Text('Clear saved deadlines & reminders'),
                  onTap: () async {
                    await ref.read(deadlinesProvider.notifier).clear();
                    await ref.read(remindersProvider.notifier).clear();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Cleared.')));
                    }
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.restart_alt_rounded),
                  title: const Text('Reset checklist progress'),
                  onTap: () async {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (c) => AlertDialog(
                        title: const Text('Reset progress?'),
                        content: const Text('All checklist tasks will be marked as not done.'),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
                          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Reset')),
                        ],
                      ),
                    );
                    if (ok == true) {
                      await ref.read(profileProvider.notifier).setCompleted({});
                    }
                  },
                ),
              ],
            ),
          ),
        ].animate(interval: 50.ms).fadeIn(duration: 300.ms).slideY(begin: 0.05, end: 0),
      ),
    );
  }
}
