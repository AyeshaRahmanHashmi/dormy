import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/tool_scaffold.dart';
import '../../domain/reminder.dart';

class RemindersScreen extends ConsumerWidget {
  const RemindersScreen({super.key});

  Future<void> _addCustom(BuildContext context, WidgetRef ref) async {
    final title = TextEditingController();
    DateTime? date;
    TimeOfDay? time;

    final created = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (c) => StatefulBuilder(
        builder: (c, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(20, 4, 20, MediaQuery.of(c).viewInsets.bottom + 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('New reminder', style: Theme.of(c).textTheme.titleLarge),
              const SizedBox(height: 12),
              TextField(
                controller: title,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(hintText: 'e.g. Submit hostel form'),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.calendar_today_outlined),
                      label: Text(date == null ? 'Date' : Formatters.date(date!)),
                      onPressed: () async {
                        final d = await showDatePicker(
                          context: c,
                          initialDate: DateTime.now().add(const Duration(days: 1)),
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(const Duration(days: 730)),
                        );
                        if (d != null) setSheet(() => date = d);
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.schedule_outlined),
                      label: Text(time == null ? 'Time' : time!.format(c)),
                      onPressed: () async {
                        final tm = await showTimePicker(
                            context: c, initialTime: const TimeOfDay(hour: 9, minute: 0));
                        if (tm != null) setSheet(() => time = tm);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () {
                        if (title.text.trim().isEmpty || date == null || time == null) {
                          ScaffoldMessenger.of(c).showSnackBar(const SnackBar(
                              content: Text('Add a title, date and time.')));
                          return;
                        }
                        final when = DateTime(date!.year, date!.month, date!.day,
                            time!.hour, time!.minute);
                        if (!when.isAfter(DateTime.now())) {
                          ScaffoldMessenger.of(c).showSnackBar(const SnackBar(
                              content: Text('Pick a time in the future.')));
                          return;
                        }
                        ref.read(remindersProvider.notifier).addCustom(title.text.trim(), when);
                        Navigator.pop(c, true);
                      },
                child: const Text('Save reminder'),
              ),
            ],
          ),
        ),
      ),
    );
    title.dispose();

    if (created == true && context.mounted && !ref.read(notifSettingsProvider).enabled) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: const Text('Saved. Turn on notifications to get alerted.'),
        action: SnackBarAction(
            label: 'Enable',
            onPressed: () => ref.read(notifSettingsProvider.notifier).setEnabled(true)),
      ));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final t = Theme.of(context).textTheme;
    final settings = ref.watch(notifSettingsProvider);
    final reminders = [...ref.watch(remindersProvider)]
      ..sort((a, b) => a.fireAt(settings).compareTo(b.fireAt(settings)));
    final now = DateTime.now();

    return Scaffold(
      appBar: AppBar(title: Text(l.reminders)),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.black,
        foregroundColor: AppColors.white,
        onPressed: () => _addCustom(context, ref),
        icon: const Icon(Icons.add_alarm_outlined),
        label: const Text('New'),
      ).animate().scale(delay: 300.ms, curve: Curves.easeOutBack),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          children: [
            AnimatedSize(
              duration: 300.ms,
              child: settings.enabled
                  ? const SizedBox(width: double.infinity)
                  : Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.lavender,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.notifications_off_outlined),
                          const SizedBox(width: 12),
                          const Expanded(child: Text('Notifications are off, so reminders will not alert you.')),
                          TextButton(
                            onPressed: () async {
                              final ok = await ref
                                  .read(notifSettingsProvider.notifier)
                                  .setEnabled(true);
                              if (!ok && context.mounted) context.push('/settings');
                            },
                            child: const Text('Turn on'),
                          ),
                        ],
                      ),
                    ),
            ),
            if (reminders.isEmpty)
              const EmptyState(
                title: 'No reminders yet',
                body: 'Tap the bell on an event, save syllabus deadlines, or add your own.',
                icon: Icons.alarm_outlined,
              )
            else
              for (final (i, r) in reminders.indexed)
                Builder(builder: (context) {
                  final fire = r.fireAt(settings);
                  final past = !fire.isAfter(now);
                  return Dismissible(
                    key: ValueKey(r.id),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 24),
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.black,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Icon(Icons.delete_outline, color: AppColors.white),
                    ),
                    onDismissed: (_) => ref.read(remindersProvider.notifier).remove(r.id),
                    child: Opacity(
                      opacity: past ? 0.5 : 1,
                      child: Card(
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: r.kind == ReminderKind.deadline
                                ? AppColors.black
                                : AppColors.white,
                            child: Icon(
                              switch (r.kind) {
                                ReminderKind.deadline => Icons.flag_outlined,
                                ReminderKind.event => Icons.celebration_outlined,
                                ReminderKind.custom => Icons.alarm_outlined,
                              },
                              size: 20,
                              color: r.kind == ReminderKind.deadline
                                  ? AppColors.white
                                  : AppColors.lavenderDeep,
                            ),
                          ),
                          title: Text(r.title),
                          subtitle: Text(
                              '${past ? 'Was due' : 'Alerts'} ${Formatters.dateTime(fire)}',
                              style: t.bodySmall),
                          trailing: IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () =>
                                ref.read(remindersProvider.notifier).remove(r.id),
                          ),
                        ),
                      ),
                    ),
                  ).animate(delay: (50 * i).ms).fadeIn().slideY(begin: 0.1, end: 0);
                }),
          ],
        ),
      ),
    );
  }
}
