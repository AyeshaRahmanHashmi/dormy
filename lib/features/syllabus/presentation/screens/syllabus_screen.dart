import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/env.dart';
import '../../../../core/di/providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/syllabus_extractor.dart';
import '../../domain/deadline.dart';
import '../../../../core/config/app_images.dart';
import '../../../../shared/widgets/illustration_header.dart';

/// Upload a syllabus (PDF / .txt) or paste its text -> Gemini summary, grading
/// breakdown and deadlines -> save to Calendar with reminders.
class SyllabusScreen extends ConsumerStatefulWidget {
  const SyllabusScreen({super.key});

  @override
  ConsumerState<SyllabusScreen> createState() => _SyllabusScreenState();
}

class _SyllabusScreenState extends ConsumerState<SyllabusScreen> {
  final _text = TextEditingController();
  final _extractor = SyllabusExtractor();
  String? _fileName;
  String? _result;
  List<Deadline> _found = const [];
  bool _loading = false;
  bool _reading = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _snack(String msg) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(msg)));

  Future<void> _pickFile() async {
    setState(() => _reading = true);
    try {
      final f = await _extractor.pick();
      if (f != null) {
        setState(() {
          _fileName = f.name;
          _text.text = f.text;
          _result = null;
          _found = const [];
        });
      }
    } on SyllabusReadException catch (e) {
      _snack(e.message);
    } catch (_) {
      _snack('Something went wrong while reading the file.');
    } finally {
      if (mounted) setState(() => _reading = false);
    }
  }

  Future<void> _run() async {
    if (_text.text.trim().isEmpty) {
      _snack('Upload a file or paste your syllabus first.');
      return;
    }
    setState(() => _loading = true);
    try {
      final r = await ref.read(geminiServiceProvider).decodeSyllabus(_text.text);
      setState(() {
        _result = r ?? 'Add GEMINI_API_KEY to .env to enable AI.';
        _found = r == null
            ? const []
            : Deadline.parse(r, course: _fileName?.replaceAll(RegExp(r'\.\w+$'), '') ?? '');
      });
    } catch (e) {
      setState(() {
        _result = e.toString();
        _found = const [];
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _saveToCalendar() async {
    await ref.read(deadlinesProvider.notifier).addAll(_found);
    await ref.read(remindersProvider.notifier).addDeadlines(_found);
    if (!mounted) return;
    final on = ref.read(notifSettingsProvider).enabled;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(on
            ? 'Saved to your calendar with reminders.'
            : 'Saved to your calendar. Turn on notifications for reminders.'),
        action: on
            ? null
            : SnackBarAction(
                label: 'Enable',
                onPressed: () => ref.read(notifSettingsProvider.notifier).setEnabled(true)),
      ));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(l.syllabus)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const IllustrationHeader(
              asset: AppImages.book,
              title: 'Turn your syllabus into a plan',
              height: 110,
            ),
            // Upload card
            InkWell(
              borderRadius: BorderRadius.circular(24),
              onTap: _reading ? null : _pickFile,
              child: Ink(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.lavenderLight,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.lavender, width: 1.5),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: AppColors.black,
                      child: _reading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.white))
                          : const Icon(Icons.upload_file_rounded, color: AppColors.white),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_fileName ?? 'Upload syllabus',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: t.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                          const SizedBox(height: 2),
                          Text(_fileName == null ? 'PDF or .txt, up to 15 MB' : 'Tap to choose a different file',
                              style: t.bodySmall?.copyWith(color: AppColors.grey)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ).animate().fadeIn().slideY(begin: 0.08, end: 0),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Row(children: [
                const Expanded(child: Divider()),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text('or paste text', style: t.bodySmall?.copyWith(color: AppColors.grey)),
                ),
                const Expanded(child: Divider()),
              ]),
            ),
            TextField(
              controller: _text,
              maxLines: 8,
              decoration: const InputDecoration(hintText: 'Paste your syllabus here…'),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _loading ? null : _run,
              child: _loading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.white))
                  : Text(Env.hasGemini ? 'Decode syllabus' : 'Decode (AI key needed)'),
            ),
            if (_result != null) ...[
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: SelectableText(_result!),
                ),
              ).animate().fadeIn().slideY(begin: 0.05, end: 0),
            ],
            if (_found.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text('Found ${_found.length} deadlines', style: t.titleSmall),
              const SizedBox(height: 6),
              for (final d in _found.take(6))
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.flag_outlined, color: AppColors.lavenderDeep),
                  title: Text(d.title),
                  trailing: Text(Formatters.date(d.date)),
                ),
              const SizedBox(height: 8),
              FilledButton.icon(
                icon: const Icon(Icons.calendar_month_outlined),
                label: const Text('Save to Calendar + reminders'),
                onPressed: _saveToCalendar,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
