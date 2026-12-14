import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_images.dart';
import '../../../../core/di/providers.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/models/city.dart';
import '../../../../shared/models/city_filters.dart';
import '../../../../shared/widgets/city_filter_bar.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/illustration_header.dart';
import '../../../../shared/widgets/university_image.dart';

class UniversitiesScreen extends ConsumerStatefulWidget {
  const UniversitiesScreen({super.key});

  @override
  ConsumerState<UniversitiesScreen> createState() => _UniversitiesScreenState();
}

class _UniversitiesScreenState extends ConsumerState<UniversitiesScreen> {
  bool _picked = false; // true once the user taps a chip
  City? _city; // null = All (only meaningful when _picked)

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final cities = ref.watch(citiesProvider).valueOrNull ?? [];
    final myCity = cityFor(cities, ref.watch(profileProvider)?.cityId);
    final data = ref.watch(universitiesProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l.universities)),
      body: data.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => EmptyState(title: l.emptyTitle, body: '$e'),
        data: (all) {
          // Default to the user's city, but never show an empty list if other cities have data.
          var city = _picked ? _city : myCity;
          var list = all.where((u) => universityInCity(u, city)).toList();
          if (!_picked && list.isEmpty && all.isNotEmpty) {
            city = null;
            list = all;
          }

          return ListView(
            padding: const EdgeInsets.symmetric(vertical: 16),
            children: [
              CityFilterBar(
                cities: cities,
                selected: city,
                onSelected: (c) => setState(() {
                  _picked = true;
                  _city = c;
                }),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: const IllustrationHeader(asset: AppImages.groupStudy, height: 120),
              ),
              if (list.isEmpty)
                EmptyState(title: l.emptyTitle, body: l.emptyBody)
              else
                for (final u in list)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Card(
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          UniversityImage(university: u),
                          ListTile(
                            title: Text(u.name),
                            subtitle: Text(u.subCampuses.isEmpty
                                ? u.shortName
                                : u.subCampuses.map((s) => s.name).join(' · ')),
                          ),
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