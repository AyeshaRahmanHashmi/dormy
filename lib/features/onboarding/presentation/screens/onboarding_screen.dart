import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/constants.dart';
import '../../../../core/di/providers.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/models/user_profile.dart';
import '../../../mascot/presentation/widgets/mascot_view.dart';
import '../../../../core/config/app_images.dart';
import '../../../../shared/widgets/illustration_header.dart';
import '../../../../shared/models/city_filters.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _name = TextEditingController();
  String? _cityId;
  String? _uniId;
  String _lang = 'en';

  @override
  void initState() {
    super.initState();
    // Prefill from the Firebase account if we have one.
    _name.text = ref.read(firebaseServiceProvider).currentUser?.displayName ?? '';
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    await ref.read(profileProvider.notifier).save(UserProfile(
          name: _name.text.trim(),
          cityId: _cityId!,
          universityId: _uniId,
          languageCode: _lang,
        ));
    if (mounted) context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final cities = ref.watch(citiesProvider).valueOrNull ?? [];
    final chosenCity = cityFor(cities, _cityId);
    final unis = (ref.watch(universitiesProvider).valueOrNull ?? [])
        .where((u) => universityInCity(u, chosenCity))
        .toList();

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const IllustrationHeader(asset: AppImages.guyAppear, height: 170),
            const SizedBox(height: 8),
            Text(l.welcomeTitle,
                style: Theme.of(context).textTheme.headlineMedium,
                textAlign: TextAlign.center),
            const SizedBox(height: 4),
            Text(l.welcomeBody, textAlign: TextAlign.center),
            const SizedBox(height: 28),
            TextField(
              controller: _name,
              decoration: InputDecoration(labelText: l.yourName),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _cityId,
              decoration: InputDecoration(labelText: l.chooseCity),
              items: [
                for (final c in cities)
                  DropdownMenuItem(value: c.id, child: Text(c.name)),
              ],
              onChanged: (v) => setState(() {
                _cityId = v;
                _uniId = null;
              }),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _uniId,
              decoration: InputDecoration(labelText: l.chooseUniversity),
              items: [
                for (final u in unis)
                  DropdownMenuItem(value: u.id, child: Text(u.name)),
              ],
              onChanged: (v) => setState(() => _uniId = v),
            ),
            const SizedBox(height: 16),
            Text(l.language, style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'en', label: Text('English')),
                ButtonSegment(
                  value: 'ur',
                  label: Text('اردو',
                      style: TextStyle(fontFamily: Constants.urduFont)),
                ),
              ],
              selected: {_lang},
              onSelectionChanged: (s) => setState(() => _lang = s.first),
            ),
            const SizedBox(height: 28),
            FilledButton(
              onPressed:
                  _cityId == null || _name.text.trim().isEmpty ? null : _submit,
              child: Text(l.getStarted),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => ref.read(firebaseServiceProvider).signOut(),
              child: Text(l.signOut),
            ),
          ],
        ),
      ),
    );
  }
}
