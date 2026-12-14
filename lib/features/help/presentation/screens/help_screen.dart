import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/mascot_bubble.dart';
import '../../../../shared/widgets/tool_scaffold.dart';
import '../../../../core/config/app_images.dart';
import '../../../../shared/widgets/illustration_header.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  static const _faqs = <(String, String)>[
    ('How does the arrival checklist work?',
        'Tasks unlock in order. For example, you can only open a bank account after your university registration and housing are done. Tap a task to mark it complete; locked tasks show what you need to finish first.'),
    ('How do I add my syllabus?',
        'Open Syllabus, paste the text, and tap Decode. Dormy lists your grading breakdown and deadlines, and you can save the dates to your Calendar.'),
    ('Is my data private?',
        'Your progress is stored on your device. If you have an account, your profile (name, city, university) is also backed up securely so you can restore it on a new phone.'),
    ('Why are some features asking for an AI key?',
        'Syllabus decoding and wellbeing replies use Gemini. Without a key those features show a friendly offline message.'),
    ('I am feeling overwhelmed. What can I do?',
        'Open Wellbeing for a gentle check-in and a list of support lines. If you are in danger or need urgent help, call your local emergency number.'),
    ('How do I change my university or language?',
        'Go to Account to change your university, and Settings to switch between English and Urdu.'),
  ];

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return ToolScaffold(
      title: l.help,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const IllustrationHeader(asset: AppImages.confused, height: 130),
          const MascotBubble(message: 'Stuck? Here are answers to the things new students ask most.')
              .animate()
              .fadeIn()
              .slideY(begin: 0.1, end: 0),
          const SizedBox(height: 16),
          for (final (i, f) in _faqs.indexed)
            Card(
              child: Theme(
                data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  tilePadding: const EdgeInsets.symmetric(horizontal: 16),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  expandedAlignment: Alignment.centerLeft,
                  iconColor: AppColors.lavenderDeep,
                  title: Text(f.$1, style: const TextStyle(fontWeight: FontWeight.w700)),
                  children: [Text(f.$2)],
                ),
              ),
            ).animate(delay: (60 * i).ms).fadeIn().slideY(begin: 0.1, end: 0),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => context.push('/wellbeing'),
            icon: const Icon(Icons.favorite_border_rounded),
            label: Text(l.crisisLines),
          ),
          const SizedBox(height: 10),
          FilledButton.icon(
            onPressed: () => context.push('/contact'),
            icon: const Icon(Icons.bug_report_outlined),
            label: Text(l.contactUs),
          ),
        ],
      ),
    );
  }
}
