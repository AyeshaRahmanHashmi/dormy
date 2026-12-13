import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../core/config/constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/brand_logo.dart';
import '../../../../shared/widgets/tool_scaffold.dart';
import '../../../mascot/presentation/widgets/mascot_view.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final t = Theme.of(context).textTheme;
    return ToolScaffold(
      title: l.about,
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(child: const MascotView(size: 160)
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .moveY(begin: 0, end: -8, duration: 1800.ms, curve: Curves.easeInOut)),
          const SizedBox(height: 8),
          const Center(child: BrandLogo(height: 42)),
          const SizedBox(height: 4),
          Center(child: Text('Version ${Constants.appVersion}',
              style: t.bodySmall?.copyWith(color: AppColors.grey))),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.lavenderLight,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Text(
              'Moving to a new city to study is one of the most stressful transitions a young person makes. '
              'Dormy turns that chaos into a personal, step-by-step arrival plan: find safe housing, '
              'sort your documents and bank, understand your courses, learn local phrases and customs, '
              'and look after your wellbeing - all in one friendly place.',
              style: t.bodyMedium?.copyWith(height: 1.5),
            ),
          ),
          const SizedBox(height: 16),
          const Card(
            child: ListTile(
              leading: Icon(Icons.shield_outlined, color: AppColors.lavenderDeep),
              title: Text('Local-first'),
              subtitle: Text('Your progress lives on your device. Cloud backup is optional.'),
            ),
          ),
          const Card(
            child: ListTile(
              leading: Icon(Icons.auto_awesome_outlined, color: AppColors.lavenderDeep),
              title: Text('AI that knows its limits'),
              subtitle: Text('Dormy never diagnoses and always points to real people for support.'),
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => showLicensePage(
                context: context,
                applicationName: Constants.appName,
                applicationVersion: Constants.appVersion),
            child: const Text('Open-source licenses'),
          ),
          const SizedBox(height: 16),
          Center(child: Text('Made with 💜 for students far from home',
              style: t.bodySmall?.copyWith(color: AppColors.grey))),
        ].animate(interval: 60.ms).fadeIn(duration: 350.ms),
      ),
    );
  }
}
