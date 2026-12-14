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
    final result = await showModalBottomSheet<_NewReminder>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _NewReminderSheet(),
    );
    if (result == null) return;

    await ref.read(remindersProvider.notifier).addCustom(result.title, result.when);

    if (context.mounted && !ref.read(notifSettingsProvider).enabled) {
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

class _NewReminder {
  const _NewReminder(this.title, this.when);
  final String title;
  final DateTime when;
}

class _NewReminderSheet extends StatefulWidget {
  const _NewReminderSheet();

  @override
  State<_NewReminderSheet> createState() => _NewReminderSheetState();
}

class _NewReminderSheetState extends State<_NewReminderSheet> {
  final _title = TextEditingController();
  DateTime? _date;
  TimeOfDay? _time;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  void _save() {
    final messenger = ScaffoldMessenger.of(context);
    if (_title.text.trim().isEmpty || _date == null || _time == null) {
      messenger.showSnackBar(const SnackBar(content: Text('Add a title, date and time.')));
      return;
    }
    final when = DateTime(_date!.year, _date!.month, _date!.day, _time!.hour, _time!.minute);
    if (!when.isAfter(DateTime.now())) {
      messenger.showSnackBar(const SnackBar(content: Text('Pick a time in the future.')));
      return;
    }
    Navigator.of(context).pop(_NewReminder(_title.text.trim(), when));
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('New reminder', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          TextField(
            controller: _title,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(hintText: 'e.g. Submit hostel form'),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.calendar_today_outlined),
                  label: Text(_date == null ? 'Date' : Formatters.date(_date!)),
                  onPressed: () async {
                    final d = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now().add(const Duration(days: 1)),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 730)),
                    );
                    if (d != null && mounted) setState(() => _date = d);
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.schedule_outlined),
                  label: Text(_time == null ? 'Time' : _time!.format(context)),
                  onPressed: () async {
                    final tm = await showTimePicker(
                        context: context, initialTime: const TimeOfDay(hour: 9, minute: 0));
                    if (tm != null && mounted) setState(() => _time = tm);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: _save, child: const Text('Save reminder')),
        ],
      ),
    );
  }
}