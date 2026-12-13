import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';

class DashTool {
  const DashTool(this.label, this.icon, this.route, {this.dark = false});
  final String label;
  final IconData icon;
  final String route;
  final bool dark;
}

class DashSection {
  const DashSection(this.title, this.tools, {this.big = false});
  final String title;
  final List<DashTool> tools;

  /// Big sections use large 2-column tiles; others use compact 3-column tiles.
  final bool big;
}

List<DashSection> dashboardSections(AppLocalizations l) => [
      DashSection(
        l.sectionPlan,
        [
          DashTool(l.navChecklist, Icons.checklist_rounded, '/checklist', dark: true),
          DashTool(l.syllabus, Icons.description_outlined, '/syllabus'),
          DashTool(l.calendar, Icons.calendar_month_outlined, '/calendar'),
          DashTool(l.reminders, Icons.notifications_active_outlined, '/reminders'),
        ],
        big: true,
      ),
      DashSection(l.sectionAround, [
        DashTool(l.events, Icons.celebration_outlined, '/events'),
        DashTool(l.hostels, Icons.bed_outlined, '/hostels'),
        DashTool(l.map, Icons.map_outlined, '/map'),
      ]),
      DashSection(l.sectionLearn, [
        DashTool(l.universities, Icons.school_outlined, '/universities'),
        DashTool(l.culture, Icons.diversity_3_outlined, '/culture'),
        DashTool(l.phrases, Icons.translate_rounded, '/phrases'),
      ]),
      DashSection(l.sectionCare, [
        DashTool(l.wellbeing, Icons.favorite_border_rounded, '/wellbeing'),
        DashTool(l.help, Icons.help_outline_rounded, '/help'),
        DashTool(l.contactUs, Icons.bug_report_outlined, '/contact'),
      ]),
      DashSection(l.sectionYou, [
        DashTool(l.account, Icons.person_outline_rounded, '/account'),
        DashTool(l.settings, Icons.settings_outlined, '/settings'),
        DashTool(l.about, Icons.info_outline_rounded, '/about'),
      ]),
    ];
