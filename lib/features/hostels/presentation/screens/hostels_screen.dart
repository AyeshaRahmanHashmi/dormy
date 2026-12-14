import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_images.dart';
import '../../../../core/di/providers.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/models/city.dart';
import '../../../../shared/models/city_filters.dart';
import '../../../../shared/widgets/city_filter_bar.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/illustration_header.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../shared/models/hostel.dart';

class HostelsScreen extends ConsumerStatefulWidget {
  const HostelsScreen({super.key});

  @override
  ConsumerState<HostelsScreen> createState() => _HostelsScreenState();
}

class _HostelsScreenState extends ConsumerState<HostelsScreen> {
  bool _picked = false;
  City? _city; // null = All (only meaningful when _picked)

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final cities = ref.watch(citiesProvider).valueOrNull ?? [];
    final unis = ref.watch(universitiesProvider).valueOrNull ?? [];
    final myCity = cityFor(cities, ref.watch(profileProvider)?.cityId);
    final data = ref.watch(hostelsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l.hostels)),
      body: data.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => EmptyState(title: l.emptyTitle, body: '$e'),
        data: (all) {
          var city = _picked ? _city : myCity;
          var list = all.where((h) => hostelInCity(h, city, unis)).toList();
          // Nothing matched the user's city? Show everything instead of a blank screen.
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
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: IllustrationHeader(
                  asset: AppImages.judge,
                  title: 'Check before you pay',
                  subtitle: 'Visit in person and never send a deposit to someone you have not met.',
                  height: 130,
                ),
              ),
              if (list.isEmpty)
                EmptyState(title: l.emptyTitle, body: l.emptyBody)
              else
                for (final h in list)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: _HostelCard(h: h),
                  ),
            ],
          );
        },
      ),
    );
  }
}
class _HostelCard extends StatelessWidget {
  const _HostelCard({required this.h});
  final Hostel h;

  String get _price {
    final a = h.priceMin, b = h.priceMax;
    if (a == null && b == null) return 'Fees not published';
    String f(int v) => v.toString().replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ',');
    if (a == null || b == null || a == b) return '${h.currency} ${f((a ?? b)!)} / month';
    return '${h.currency} ${f(a)} – ${f(b)} / month';
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Expanded(child: Text(h.name, style: t.titleMedium)),
              if (h.verified) const Icon(Icons.verified, size: 18),
            ]),
            const SizedBox(height: 6),
            Wrap(spacing: 6, runSpacing: 4, children: [
              Chip(
                  visualDensity: VisualDensity.compact,
                  label: Text(h.onCampus ? 'On campus' : 'Off campus')),
              Chip(visualDensity: VisualDensity.compact, label: Text(h.gender)),
            ]),
            if (h.address.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(h.address),
            ],
            const SizedBox(height: 6),
            Text(_price, style: t.titleSmall),
            if (h.amenities.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(spacing: 6, runSpacing: 4, children: [
                for (final a in h.amenities)
                  Chip(
                      visualDensity: VisualDensity.compact,
                      label: Text(a.replaceAll('_', ' '))),
              ]),
            ],
            if (h.notes.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(h.notes, style: t.bodySmall),
            ],
            if (h.sourceUrl != null || h.lastVerified != null) ...[
              const SizedBox(height: 8),
              Row(children: [
                if (h.lastVerified != null)
                  Expanded(child: Text('Checked ${h.lastVerified}', style: t.labelSmall))
                else
                  const Spacer(),
                if (h.sourceUrl != null)
                  TextButton.icon(
                    onPressed: () => launchUrl(Uri.parse(h.sourceUrl!),
                        mode: LaunchMode.externalApplication),
                    icon: const Icon(Icons.open_in_new, size: 16),
                    label: const Text('Source'),
                  ),
              ]),
            ],
          ],
        ),
      ),
    );
  }
}