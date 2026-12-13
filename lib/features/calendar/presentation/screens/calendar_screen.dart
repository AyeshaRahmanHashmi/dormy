import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/tool_scaffold.dart';

class _Entry {
  const _Entry(this.title, this.date, this.kind, {this.onDelete});
  final String title;
  final DateTime date;
  final String kind; // 'deadline' | 'event'
  final VoidCallback? onDelete;
}

/// Month calendar showing syllabus deadlines and city events. Pure Flutter
/// (no extra calendar package).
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

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final t = Theme.of(context).textTheme;
    final deadlines = ref.watch(deadlinesProvider);
    final cityId = ref.watch(profileProvider)?.cityId;
    final events = (ref.watch(eventsProvider).valueOrNull ?? [])
        .where((e) => cityId == null || e.cityId == cityId);

    final entries = <_Entry>[
      for (final d in deadlines)
        _Entry(d.title, d.date, 'deadline',
            onDelete: () => ref.read(deadlinesProvider.notifier).remove(d)),
      for (final e in events) _Entry(e.title, e.date, 'event'),
    ];

    final first = DateTime(_month.year, _month.month, 1);
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final lead = first.weekday % 7; // Sunday-first grid
    final cells = lead + daysInMonth;
    final dayEntries = entries.where((e) => _same(e.date, _selected)).toList();
    final upcoming = entries.where((e) => e.date.isAfter(DateTime.now())).toList()
      ..sort((a, b) => a.date.compareTo(b.date));

    const names = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];

    return ToolScaffold(
      title: l.calendar,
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
                      child: AnimatedSwitcher(
                        duration: 250.ms,
                        child: Text('${months[_month.month - 1]} ${_month.year}',
                            key: ValueKey(_month),
                            textAlign: TextAlign.center,
                            style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                      ),
                    ),
                    IconButton(onPressed: () => _shift(1), icon: const Icon(Icons.chevron_right)),
                  ],
                ),
                Row(
                  children: [
                    for (final n in names)
                      Expanded(
                        child: Center(
                          child: Text(n,
                              style: t.labelMedium?.copyWith(color: AppColors.grey)),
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
                    final has = entries.where((e) => _same(e.date, day));
                    return GestureDetector(
                      onTap: () => setState(() => _selected = day),
                      child: AnimatedContainer(
                        duration: 200.ms,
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
                            if (has.isNotEmpty)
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
          ).animate().fadeIn(duration: 350.ms).slideY(begin: 0.05, end: 0),
          const SizedBox(height: 20),
          Text(Formatters.date(_selected),
              style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          if (dayEntries.isEmpty)
            Text('Nothing on this day.', style: t.bodyMedium?.copyWith(color: AppColors.grey))
          else
            for (final e in dayEntries) _EntryTile(entry: e),
          const SizedBox(height: 20),
          Text('Coming up', style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          if (upcoming.isEmpty)
            EmptyState(
              title: l.emptyTitle,
              body: 'Decode a syllabus to add your deadlines here.',
              icon: Icons.event_busy_outlined,
            )
          else
            for (final e in upcoming.take(8)) _EntryTile(entry: e, showDate: true),
        ],
      ),
    );
  }
}

class _EntryTile extends StatelessWidget {
  const _EntryTile({required this.entry, this.showDate = false});
  final _Entry entry;
  final bool showDate;

  @override
  Widget build(BuildContext context) {
    final isDeadline = entry.kind == 'deadline';
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isDeadline ? AppColors.black : AppColors.lavender,
          child: Icon(isDeadline ? Icons.flag_outlined : Icons.celebration_outlined,
              color: isDeadline ? AppColors.white : AppColors.black, size: 20),
        ),
        title: Text(entry.title),
        subtitle: Text(showDate
            ? Formatters.date(entry.date)
            : (isDeadline ? 'Deadline' : 'Event')),
        trailing: entry.onDelete == null
            ? null
            : IconButton(
                icon: const Icon(Icons.delete_outline), onPressed: entry.onDelete),
      ),
    ).animate().fadeIn(duration: 250.ms);
  }
}
