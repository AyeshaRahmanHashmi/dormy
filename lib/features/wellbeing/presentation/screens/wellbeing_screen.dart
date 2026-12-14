import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/config/app_images.dart';
import 'package:flutter_animate/flutter_animate.dart';

class WellbeingScreen extends ConsumerStatefulWidget {
  const WellbeingScreen({super.key});

  @override
  ConsumerState<WellbeingScreen> createState() => _WellbeingScreenState();
}

class _WellbeingScreenState extends ConsumerState<WellbeingScreen> {
  static const _moods = ['😄 Great', '🙂 Okay', '😕 Meh', '😞 Low', '😣 Struggling'];
  String? _mood;
  String? _reply;
  bool _loading = false;

  String _illustration() {
    switch (_mood) {
      case '😄 Great':
      case '🙂 Okay':
        return AppImages.motivated;
      case '😞 Low':
      case '😣 Struggling':
        return AppImages.studyStress;
      default:
        return AppImages.offerCoffee;
    }
  }

  Future<void> _checkIn(String mood) async {
    setState(() {
      _mood = mood;
      _loading = true;
    });
    try {
      final r = await ref
          .read(geminiServiceProvider)
          .wellbeingReply('I am a new student and I feel: $mood');
      setState(() => _reply = r ??
          'Thanks for checking in. Small steps help: drink water, take a short walk, message someone you trust.');
    } catch (_) {
      setState(() => _reply = 'Thanks for checking in. Be gentle with yourself today.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final lines = ref.watch(crisisLinesProvider).valueOrNull ?? [];
    return Scaffold(
      appBar: AppBar(title: Text(l.wellbeing)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AnimatedSwitcher(
            duration: 350.ms,
            child: Image.asset(
              _illustration(),
              key: ValueKey(_illustration()),
              height: 140,
              errorBuilder: (_, __, ___) => const SizedBox(height: 140),
            ),
          ),
          const SizedBox(height: 8),
          Text('How are you feeling?', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final m in _moods)
              ChoiceChip(
                label: Text(m),
                selected: _mood == m,
                onSelected: (_) => _checkIn(m),
              ),
          ]),
          if (_loading) const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator())),
          if (_reply != null)
            Card(
                child: Padding(
                    padding: const EdgeInsets.all(16), child: Text(_reply!))),
          const SizedBox(height: 24),
          Text(l.crisisLines, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          for (final c in lines)
            Card(
              child: ListTile(
                leading: const Icon(Icons.phone_in_talk_outlined),
                title: Text(c.name),
                subtitle: Text('${c.phone}\n${c.description}'),
                isThreeLine: true,
              ),
            ),
        ],
      ),
    );
  }
}
