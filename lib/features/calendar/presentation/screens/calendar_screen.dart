import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/app_images.dart';
import '../../../../core/di/providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/models/city_filters.dart';
import '../../../../shared/widgets/illustration_header.dart';
import '../../../../shared/widgets/tool_scaffold.dart';
import '../../../reminders/domain/reminder.dart';

enum _Kind { deadline, event, reminder }

class _Entry {
  const _Entry(this.title, this.date, this.kind, {this.onDelete});
  final String title;
  final DateTime date;
  final _Kind kind;
  final VoidCallback? onDelete;
}

/// Month calendar showing syllabus deadlines, city events and your own reminders.
class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  late DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime _selected = DateTime.now();

  bool _same(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  void _shift(int delta) =>
      setState(() => _month = DateTime(_month.year, _month.month + delta));

  void _jumpTo(DateTime d) => setState(() {
    _selected = d;
    _month = DateTime(d.year, d.month);
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final t = Theme.of(context).textTheme;
    final deadlines = ref.watch(deadlinesProvider);
    final reminders = ref.watch(remindersProvider);
    final cities = ref.watch(citiesProvider).valueOrNull ?? [];
    final myCity = cityFor(cities, ref.watch(profileProvider)?.cityId);
    final events = (ref.watch(eventsProvider).valueOrNull ?? [])
        .where((e) => eventInCity(e, myCity));

    final entries = <_Entry>[
      for (final d in deadlines)
        _Entry(d.title, d.date, _Kind.deadline,
            onDelete: () => ref.read(deadlinesProvider.notifier).remove(d)),
      for (final e in events) _Entry(e.title, e.date, _Kind.event),
      // Deadline/event reminders are already shown above; only custom ones are new here.
      for (final r in reminders.where((r) => r.kind == ReminderKind.custom))
        _Entry(r.title, r.target, _Kind.reminder,
            onDelete: () => ref.read(remindersProvider.notifier).remove(r.id)),
    ];

    final first = DateTime(_month.year, _month.month, 1);
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final lead = first.weekday % 7; // Sunday-first grid
    final cells = lead + daysInMonth;

    final dayEntries = entries.where((e) => _same(e.date, _selected)).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    final monthEntries = entries
        .where((e) => e.date.year == _month.year && e.date.month == _month.month)
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    final startOfToday = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
    final upcoming = entries.where((e) => !e.date.isBefore(startOfToday)).toList()
      ..sort((a, b) => a.date.compareTo(b.date));

    const names = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];

    return ToolScaffold(
      title: l.calendar,
      actions: [
        IconButton(
          tooltip: 'Today',
          icon: const Icon(Icons.today_outlined),
          onPressed: () => _jumpTo(DateTime.now()),
        ),
        IconButton(
          tooltip: 'Reminders',
          icon: const Icon(Icons.notifications_active_outlined),
          onPressed: () => context.push('/reminders'),
        ),
      ],
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.lavenderLight,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(onPressed: () => _shift(-1), icon: const Icon(Icons.chevron_left)),
                    Expanded(
                      child: Text('${months[_month.month - 1]} ${_month.year}',
                          textAlign: TextAlign.center,
                          style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                    ),
                    IconButton(onPressed: () => _shift(1), icon: const Icon(Icons.chevron_right)),
                  ],
                ),
                Row(
                  children: [
                    for (final n in names)
                      Expanded(
                        child: Center(
                          child: Text(n, style: t.labelMedium?.copyWith(color: AppColors.grey)),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: cells,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 7, childAspectRatio: 1),
                  itemBuilder: (context, i) {
                    if (i < lead) return const SizedBox.shrink();
                    final day = DateTime(_month.year, _month.month, i - lead + 1);
                    final sel = _same(day, _selected);
                    final today = _same(day, DateTime.now());
                    final has = entries.any((e) => _same(e.date, day));
                    return GestureDetector(
                      onTap: () => setState(() => _selected = day),
                      child: Container(
                        margin: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: sel
                              ? AppColors.black
                              : today
                              ? AppColors.lavender
                              : Colors.transparent,
                          shape: BoxShape.circle,
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Text('${day.day}',
                                style: TextStyle(
                                    color: sel ? AppColors.white : AppColors.black,
                                    fontWeight: today || sel ? FontWeight.w800 : FontWeight.w500)),
                            if (has)
                              Positioned(
                                bottom: 5,
                                child: Container(
                                  width: 5,
                                  height: 5,
                                  decoration: BoxDecoration(
                                    color: sel ? AppColors.lavender : AppColors.lavenderDeep,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(Formatters.date(_selected),
              style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          if (dayEntries.isEmpty)
            Text('Nothing on this day.', style: t.bodyMedium?.copyWith(color: AppColors.grey))
          else
            for (final e in dayEntries) _EntryTile(entry: e),
          const SizedBox(height: 20),
          Text('In ${months[_month.month - 1]}',
              style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          if (monthEntries.isEmpty)
            Text('Nothing this month.', style: t.bodyMedium?.copyWith(color: AppColors.grey))
          else
            for (final e in monthEntries)
              _EntryTile(entry: e, showDate: true, onTap: () => _jumpTo(e.date)),
          const SizedBox(height: 20),
          Text('Coming up', style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          if (upcoming.isEmpty)
            const IllustrationHeader(
              asset: AppImages.studySleep,
              title: 'Nothing coming up',
              subtitle: 'Add reminders, save syllabus deadlines or follow events.',
              height: 120,
            )
          else
            for (final e in upcoming.take(8))
              _EntryTile(entry: e, showDate: true, onTap: () => _jumpTo(e.date)),
        ],
      ),
    );
  }
}

class _EntryTile extends StatelessWidget {
  const _EntryTile({required this.entry, this.showDate = false, this.onTap});
  final _Entry entry;
  final bool showDate;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final dark = entry.kind == _Kind.deadline;
    final icon = switch (entry.kind) {
      _Kind.deadline => Icons.flag_outlined,
      _Kind.event => Icons.celebration_outlined,
      _Kind.reminder => Icons.alarm_outlined,
    };
    final label = switch (entry.kind) {
      _Kind.deadline => 'Deadline',
      _Kind.event => 'Event',
      _Kind.reminder => 'Reminder',
    };
    final when = entry.kind == _Kind.deadline
        ? Formatters.date(entry.date)
        : Formatters.dateTime(entry.date);
    return Card(
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: dark ? AppColors.black : AppColors.lavender,
          child: Icon(icon, color: dark ? AppColors.white : AppColors.black, size: 20),
        ),
        title: Text(entry.title),
        subtitle: Text(showDate ? '$label · $when' : label),
        trailing: entry.onDelete == null
            ? null
            : IconButton(icon: const Icon(Icons.delete_outline), onPressed: entry.onDelete),
      ),
    );
  }
}