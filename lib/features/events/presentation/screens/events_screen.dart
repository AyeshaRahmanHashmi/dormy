import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../core/config/app_images.dart';
import '../../../../shared/widgets/illustration_header.dart';
import '../../../../shared/models/city_filters.dart';

class EventsScreen extends ConsumerWidget {
  const EventsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final cities = ref.watch(citiesProvider).valueOrNull ?? [];
    final myCity = cityFor(cities, ref.watch(profileProvider)?.cityId);
    final data = ref.watch(eventsProvider);
    final reminders = ref.watch(remindersProvider); // rebuild when a bell toggles
    final notifOn = ref.watch(notifSettingsProvider).enabled;

    return Scaffold(
      appBar: AppBar(title: Text(l.events)),
      body: data.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => EmptyState(title: l.emptyTitle, body: '$e'),
        data: (all) {
          final list = all.where((e) => eventInCity(e, myCity)).toList()
            ..sort((a, b) => a.date.compareTo(b.date));
          if (list.isEmpty) {
            return EmptyState(title: l.emptyTitle, body: l.emptyBody);
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const IllustrationHeader(asset: AppImages.groupCelebrate, height: 130),
              for (final (i, e) in list.indexed)
                Builder(builder: (context) {
                  final key = 'event:${e.id}';
                  final reminded = reminders.any((r) => r.sourceKey == key);
                  return Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(16),
                      title: Text(e.title),
                      subtitle: Text(
                          '${Formatters.dateTime(e.date)}\n${e.location}\n${e.description}'),
                      isThreeLine: true,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Remind me',
                            icon: AnimatedSwitcher(
                              duration: 250.ms,
                              transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
                              child: Icon(
                                reminded
                                    ? Icons.notifications_active
                                    : Icons.notifications_none_outlined,
                                key: ValueKey(reminded),
                                color: reminded ? AppColors.lavenderDeep : null,
                              ),
                            ),
                            onPressed: () async {
                              final added = await ref
                                  .read(remindersProvider.notifier)
                                  .toggleEvent(e.id, e.title, e.date);
                              if (!context.mounted) return;
                              final messenger = ScaffoldMessenger.of(context)
                                ..hideCurrentSnackBar();
                              if (added && !notifOn) {
                                messenger.showSnackBar(SnackBar(
                                  content: const Text('Reminder saved. Turn on notifications to get alerted.'),
                                  action: SnackBarAction(
                                    label: 'Enable',
                                    onPressed: () => ref
                                        .read(notifSettingsProvider.notifier)
                                        .setEnabled(true),
                                  ),
                                ));
                              } else {
                                messenger.showSnackBar(SnackBar(
                                    content: Text(added ? 'Reminder set.' : 'Reminder removed.')));
                              }
                            },
                          ),
                          IconButton(
                            tooltip: 'Add to phone calendar',
                            icon: const Icon(Icons.event_available_outlined),
                            onPressed: () => ref.read(calendarServiceProvider).addEvent(
                                  title: e.title,
                                  start: e.date,
                                  description: e.description,
                                  location: e.location,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ).animate(delay: (60 * i).ms).fadeIn().slideY(begin: 0.1, end: 0);
                }),
            ],
          );
        },
      ),
    );
  }
}
