import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/constants.dart';
import '../../../../core/di/providers.dart';
import '../../../../core/services/firebase_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/tool_scaffold.dart';

/// Sends a bug report / complaint / suggestion to Firestore `reports`.
class ContactScreen extends ConsumerStatefulWidget {
  const ContactScreen({super.key});

  @override
  ConsumerState<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends ConsumerState<ContactScreen> {
  static const _categories = ['Bug', 'Complaint', 'Suggestion', 'Other'];
  final _formKey = GlobalKey<FormState>();
  final _message = TextEditingController();
  String _category = _categories.first;
  bool _busy = false;
  bool _sent = false;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(firebaseServiceProvider)
          .submitReport(category: _category, message: _message.text.trim());
      if (mounted) setState(() => _sent = true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(FirebaseService.friendlyError(e))));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final t = Theme.of(context).textTheme;
    return ToolScaffold(
      title: l.contactUs,
      body: AnimatedSwitcher(
        duration: 350.ms,
        child: _sent
            ? Center(
                key: const ValueKey('sent'),
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.check_circle_rounded, size: 84)
                          .animate()
                          .scale(curve: Curves.elasticOut, duration: 700.ms),
                      const SizedBox(height: 12),
                      Text('Thank you!', style: t.headlineSmall),
                      const SizedBox(height: 6),
                      const Text('Your message reached the Dormy team.',
                          textAlign: TextAlign.center),
                      const SizedBox(height: 24),
                      FilledButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text('Back')),
                    ],
                  ),
                ),
              )
            : Form(
                key: _formKey,
                child: ListView(
                  key: const ValueKey('form'),
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text('Found a bug or have a complaint? Tell us and we will look into it.',
                        style: t.bodyMedium),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final c in _categories)
                          ChoiceChip(
                            label: Text(c),
                            selected: _category == c,
                            onSelected: (_) => setState(() => _category = c),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _message,
                      maxLines: 8,
                      maxLength: 1000,
                      decoration: const InputDecoration(
                          hintText: 'Describe what happened…'),
                      validator: (v) => (v == null || v.trim().length < 10)
                          ? 'Please write at least 10 characters'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: _busy ? null : _send,
                      child: _busy
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                          : const Text('Send'),
                    ),
                    const SizedBox(height: 12),
                    Center(
                      child: Text('Or email ${Constants.supportEmail}',
                          style: t.bodySmall),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
