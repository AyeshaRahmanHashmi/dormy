import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/empty_state.dart';

class UniversitiesScreen extends ConsumerWidget {
  const UniversitiesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final cityId = ref.watch(profileProvider)?.cityId;
    final data = ref.watch(universitiesProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l.universities)),
      body: data.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => EmptyState(title: l.emptyTitle, body: '$e'),
        data: (all) {
          final list =
              all.where((u) => cityId == null || u.cityId == cityId).toList();
          if (list.isEmpty) {
            return EmptyState(title: l.emptyTitle, body: l.emptyBody);
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final u in list)
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (u.image != null)
                        Image.asset(u.image!,
                            height: 140,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                const SizedBox(height: 0)),
                      ListTile(
                        title: Text(u.name),
                        subtitle: Text(u.subCampuses.isEmpty
                            ? u.shortName
                            : u.subCampuses.map((s) => s.name).join(' · ')),
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
