import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/empty_state.dart';

class HostelsScreen extends ConsumerWidget {
  const HostelsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final cityId = ref.watch(profileProvider)?.cityId;
    final data = ref.watch(hostelsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l.hostels)),
      body: data.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => EmptyState(title: l.emptyTitle, body: '$e'),
        data: (all) {
          final list =
              all.where((h) => cityId == null || h.cityId == cityId).toList();
          if (list.isEmpty) {
            return EmptyState(title: l.emptyTitle, body: l.emptyBody);
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final h in list)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Expanded(
                              child: Text(h.name,
                                  style:
                                      Theme.of(context).textTheme.titleMedium)),
                          if (h.verified)
                            const Icon(Icons.verified, size: 18),
                        ]),
                        const SizedBox(height: 4),
                        Text(h.address),
                        const SizedBox(height: 4),
                        Text(Formatters.priceRange(h.priceMin, h.priceMax)),
                        const SizedBox(height: 8),
                        Wrap(spacing: 6, children: [
                          for (final a in h.amenities) Chip(label: Text(a)),
                        ]),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
