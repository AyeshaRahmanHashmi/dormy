import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../core/config/app_images.dart';
import '../../../../shared/widgets/illustration_header.dart';

class CultureScreen extends ConsumerWidget {
  const CultureScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final data = ref.watch(cultureCardsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.culture)),
      body: data.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => EmptyState(title: l.emptyTitle, body: '$e'),
        data: (list) => list.isEmpty
            ? EmptyState(title: l.emptyTitle, body: l.emptyBody)
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const IllustrationHeader(asset: AppImages.cooking, height: 130),
                  for (final c in list)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${c.emoji} ${c.title}',
                                style: Theme.of(context).textTheme.titleMedium),
                            const SizedBox(height: 6),
                            Text(c.body),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}
