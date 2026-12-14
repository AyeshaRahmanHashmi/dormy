import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/di/providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/config/app_images.dart';
import '../../../../shared/widgets/illustration_header.dart';
import '../../../../shared/models/city.dart';
import '../../../../shared/models/city_filters.dart';

enum _Kind { university, hostel }

class _Place {
  const _Place(this.kind, this.name, this.point, {this.subtitle = '', this.extra = ''});
  final _Kind kind;
  final String name;
  final LatLng point;
  final String subtitle;
  final String extra;
}

/// OpenStreetMap map of universities (and campuses) and hostels in the user's city.
class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  final _controller = MapController();
  bool _showUnis = true;
  bool _showHostels = true;
  _Place? _selected;

  List<_Place> _places(City? city) {
    final unis = ref.watch(universitiesProvider).valueOrNull ?? [];
    final hostels = ref.watch(hostelsProvider).valueOrNull ?? [];
    final out = <_Place>[];
    for (final u in unis.where((u) => universityInCity(u, city))) {
      if (u.lat != null && u.lng != null) {
        out.add(_Place(_Kind.university, u.name, LatLng(u.lat!, u.lng!),
            subtitle: u.shortName));
      }
      for (final c in u.subCampuses) {
        if (c.lat != null && c.lng != null) {
          out.add(_Place(_Kind.university, '${u.shortName.isEmpty ? u.name : u.shortName} - ${c.name}',
              LatLng(c.lat!, c.lng!),
              subtitle: c.address));
        }
      }
    }
    for (final h in hostels.where((h) => hostelInCity(h, city, unis))) {
      if (h.lat != null && h.lng != null) {
        out.add(_Place(_Kind.hostel, h.name, LatLng(h.lat!, h.lng!),
            subtitle: h.address,
            extra: Formatters.priceRange(h.priceMin, h.priceMax)));
      }
    }
    return out;
  }

  List<_Place> _visible(List<_Place> all) => all
      .where((p) => p.kind == _Kind.university ? _showUnis : _showHostels)
      .toList();

  void _fit(List<_Place> places, LatLng fallback) {
    if (places.isEmpty) {
      _controller.move(fallback, 12);
      return;
    }
    if (places.length == 1) {
      _controller.move(places.first.point, 15);
      return;
    }
    _controller.fitCamera(CameraFit.coordinates(
      coordinates: [for (final p in places) p.point],
      padding: const EdgeInsets.all(64),
      maxZoom: 16,
    ));
  }

  Future<void> _directions(_Place p) async {
    final uri = Uri.parse(
        'https://www.google.com/maps/dir/?api=1&destination=${p.point.latitude},${p.point.longitude}');
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Could not open a maps app.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final t = Theme.of(context).textTheme;
    final cities = ref.watch(citiesProvider).valueOrNull ?? [];
    final city = cityFor(cities, ref.watch(profileProvider)?.cityId);
    final center = (city?.lat != null && city?.lng != null)
        ? LatLng(city!.lat!, city.lng!)
        : const LatLng(30.3753, 69.3451); // Pakistan

    var all = _places(city);
    if (all.isEmpty && city != null) all = _places(null); // nothing for this city: show everything
    final visible = _visible(all);

    return Scaffold(
      appBar: AppBar(
        title: Text(l.map),
        actions: [
          IconButton(
            tooltip: 'Show all',
            icon: const Icon(Icons.fit_screen_outlined),
            onPressed: () => _fit(visible, center),
          ),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _controller,
            options: MapOptions(
              initialCenter: center,
              initialZoom: 12,
              minZoom: 3,
              maxZoom: 18,
              onTap: (_, __) => setState(() => _selected = null),
              onMapReady: () => _fit(visible, center),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.dormy.dormy',
              ),
              MarkerLayer(
                markers: [
                  for (final p in visible)
                    Marker(
                      point: p.point,
                      width: 48,
                      height: 48,
                      child: GestureDetector(
                        onTap: () {
                          setState(() => _selected = p);
                          _controller.move(p.point, _controller.camera.zoom < 14 ? 14 : _controller.camera.zoom);
                        },
                        child: AnimatedScale(
                          scale: identical(_selected, p) ? 1.25 : 1,
                          duration: 200.ms,
                          child: Container(
                            decoration: BoxDecoration(
                              color: p.kind == _Kind.university
                                  ? AppColors.black
                                  : AppColors.lavender,
                              shape: BoxShape.circle,
                              border: Border.all(color: AppColors.white, width: 3),
                              boxShadow: const [
                                BoxShadow(color: Color(0x33000000), blurRadius: 6, offset: Offset(0, 2)),
                              ],
                            ),
                            child: Icon(
                              p.kind == _Kind.university ? Icons.school : Icons.bed,
                              size: 22,
                              color: p.kind == _Kind.university
                                  ? AppColors.white
                                  : AppColors.black,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              RichAttributionWidget(
                alignment: AttributionAlignment.bottomLeft,
                attributions: [
                  TextSourceAttribution(
                    'OpenStreetMap contributors',
                    onTap: () => launchUrl(Uri.parse('https://openstreetmap.org/copyright')),
                  ),
                ],
              ),
            ],
          ),
          // Filter chips
          Positioned(
            top: 12,
            left: 12,
            right: 12,
            child: Row(
              children: [
                FilterChip(
                  avatar: const Icon(Icons.school, size: 18),
                  label: Text(l.universities),
                  selected: _showUnis,
                  backgroundColor: AppColors.white,
                  selectedColor: AppColors.lavender,
                  onSelected: (v) => setState(() {
                    _showUnis = v;
                    _selected = null;
                  }),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  avatar: const Icon(Icons.bed, size: 18),
                  label: Text(l.hostels),
                  selected: _showHostels,
                  backgroundColor: AppColors.white,
                  selectedColor: AppColors.lavender,
                  onSelected: (v) => setState(() {
                    _showHostels = v;
                    _selected = null;
                  }),
                ),
              ],
            ).animate().fadeIn(delay: 200.ms).slideY(begin: -0.3, end: 0),
          ),
          if (all.isEmpty)
            Positioned(
              top: 64,
              left: 24,
              right: 24,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset(AppImages.city,
                          height: 90,
                          errorBuilder: (_, __, ___) => const SizedBox.shrink()),
                      const SizedBox(height: 8),
                      Text('No places with coordinates for your city yet.',
                          style: t.bodyMedium, textAlign: TextAlign.center),
                    ],
                  ),
                ),
              ),
            ),
          // Detail sheet
          AnimatedPositioned(
            duration: 300.ms,
            curve: Curves.easeOutCubic,
            left: 12,
            right: 12,
            bottom: _selected == null ? -240 : 28,
            child: _selected == null
                ? const SizedBox(height: 0)
                : Card(
                    elevation: 6,
                    color: AppColors.white,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: _selected!.kind == _Kind.university
                                    ? AppColors.black
                                    : AppColors.lavender,
                                child: Icon(
                                  _selected!.kind == _Kind.university ? Icons.school : Icons.bed,
                                  color: _selected!.kind == _Kind.university
                                      ? AppColors.white
                                      : AppColors.black,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(_selected!.name,
                                    style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                              ),
                              IconButton(
                                icon: const Icon(Icons.close),
                                onPressed: () => setState(() => _selected = null),
                              ),
                            ],
                          ),
                          if (_selected!.subtitle.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(_selected!.subtitle, style: t.bodyMedium),
                          ],
                          if (_selected!.extra.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(_selected!.extra,
                                style: t.bodyMedium?.copyWith(color: AppColors.lavenderDeep, fontWeight: FontWeight.w700)),
                          ],
                          const SizedBox(height: 12),
                          FilledButton.icon(
                            icon: const Icon(Icons.directions_outlined),
                            label: const Text('Directions'),
                            onPressed: () => _directions(_selected!),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
