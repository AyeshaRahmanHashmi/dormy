import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../../../core/services/firebase_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/models/user_profile.dart';
import '../../../../shared/widgets/tool_scaffold.dart';
import '../../../mascot/presentation/widgets/mascot_view.dart';
import '../../../../shared/models/city_filters.dart';

class AccountScreen extends ConsumerStatefulWidget {
  const AccountScreen({super.key});

  @override
  ConsumerState<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends ConsumerState<AccountScreen> {
  Future<void> _signOut() async {
    await ref.read(firebaseServiceProvider).signOut();
    // Clearing the profile makes the router guard return us to /auth.
    await ref.read(profileProvider.notifier).reset();
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Delete account?'),
        content: const Text(
            'This permanently deletes your account and cloud profile. Local progress on this device will also be cleared.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Delete', style: TextStyle(color: Color(0xFFB3261E)))),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ref.read(firebaseServiceProvider).deleteAccount();
      await ref.read(profileProvider.notifier).reset();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(FirebaseService.friendlyError(e))));
      }
    }
  }

  Future<void> _changeCity(UserProfile p) async {
    final cities = await ref.read(citiesProvider.future);
    if (!mounted) return;
    final picked = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (c) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final city in cities)
              ListTile(
                leading: const Icon(Icons.location_city_outlined),
                title: Text(city.name),
                subtitle: city.country.isEmpty ? null : Text(city.country),
                trailing: city.matches(p.cityId) ? const Icon(Icons.check) : null,
                onTap: () => Navigator.pop(c, city.id),
              ),
          ],
        ),
      ),
    );
    if (picked == null || picked == p.cityId) return;
    // The old university may not be in the new city, so clear it and ask again.
    final updated = p.copyWith(cityId: picked, universityId: '');
    await ref.read(profileProvider.notifier).save(updated);
    if (mounted) await _changeUniversity(updated);
  }

  Future<void> _changeUniversity(UserProfile p) async {
    final cities = await ref.read(citiesProvider.future);
    final myCity = cityFor(cities, p.cityId);
    final unis = (await ref.read(universitiesProvider.future))
        .where((u) => universityInCity(u, myCity))
        .toList();
    if (!mounted) return;
    final picked = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (c) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final u in unis)
              ListTile(
                leading: const Icon(Icons.school_outlined),
                title: Text(u.name),
                trailing: u.id == p.universityId ? const Icon(Icons.check) : null,
                onTap: () => Navigator.pop(c, u.id),
              ),
            if (unis.isEmpty)
              const Padding(
                  padding: EdgeInsets.all(24), child: Text('No universities listed for your city yet.')),
          ],
        ),
      ),
    );
    if (picked != null) {
      await ref.read(profileProvider.notifier).save(p.copyWith(universityId: picked));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final t = Theme.of(context).textTheme;
    final profile = ref.watch(profileProvider);
    final fb = ref.watch(firebaseServiceProvider);
    final user = fb.currentUser;
    final cities = ref.watch(citiesProvider).valueOrNull ?? [];
    final unis = ref.watch(universitiesProvider).valueOrNull ?? [];

    if (profile == null) return ToolScaffold(title: l.account, body: const SizedBox());

    final cityName = cityFor(cities, profile.cityId)?.name ?? '—';
    final uniName = unis.where((u) => u.id == profile.universityId && profile.universityId != '').map((u) => u.name).firstOrNull ?? 'Not set';

    Widget row(IconData icon, String label, String value, {VoidCallback? onTap}) => Card(
          child: ListTile(
            leading: Icon(icon, color: AppColors.lavenderDeep),
            title: Text(label, style: t.bodySmall?.copyWith(color: AppColors.grey)),
            subtitle: Text(value, style: t.titleSmall),
            trailing: onTap == null ? null : const Icon(Icons.edit_outlined, size: 18),
            onTap: onTap,
          ),
        );

    return ToolScaffold(
      title: l.account,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: Column(
              children: [
                const MascotView(size: 110),
                const SizedBox(height: 8),
                Text(profile.name, style: t.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
                if (user?.email != null)
                  Text(user!.email!, style: t.bodyMedium?.copyWith(color: AppColors.grey)),
                if (user == null)
                  const Chip(label: Text('Guest mode (not backed up)')),
              ],
            ),
          ).animate().fadeIn().slideY(begin: 0.08, end: 0),
          const SizedBox(height: 16),
          row(Icons.location_city_outlined, 'City', cityName,
              onTap: () => _changeCity(profile)),
          row(Icons.school_outlined, 'University', uniName,
              onTap: () => _changeUniversity(profile)),
          row(Icons.translate_rounded, l.language, profile.languageCode == 'ur' ? 'اردو' : 'English'),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _signOut,
            icon: const Icon(Icons.logout_rounded),
            label: Text(l.signOut),
          ),
          if (user != null) ...[
            const SizedBox(height: 10),
            TextButton(
              onPressed: _delete,
              child: const Text('Delete my account',
                  style: TextStyle(color: Color(0xFFB3261E))),
            ),
          ],
        ].animate(interval: 50.ms).fadeIn(duration: 300.ms),
      ),
    );
  }
}
