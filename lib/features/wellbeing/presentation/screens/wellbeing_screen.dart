import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_images.dart';
import '../../../../core/config/env.dart';
import '../../../../core/di/providers.dart';
import '../../../../core/services/gemini_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';

class _Msg {
  const _Msg(this.fromUser, this.text);
  final bool fromUser;
  final String text;
}

class WellbeingScreen extends ConsumerStatefulWidget {
  const WellbeingScreen({super.key});

  @override
  ConsumerState<WellbeingScreen> createState() => _WellbeingScreenState();
}

class _WellbeingScreenState extends ConsumerState<WellbeingScreen> {
  static const _moods = ['😄 Great', '🙂 Okay', '😕 Meh', '😞 Low', '😣 Struggling'];
  static const _greeting =
      "Hi, I'm Dormy 💜 How are you settling in? Pick a mood above or just tell me what's on your mind.";

  // Words that mean we should point to real people straight away instead of chatting.
  static const _riskWords = [
    'suicid', 'kill myself', 'end my life', 'want to die', 'wanna die', 'self harm',
    'self-harm', 'hurt myself', 'harm myself', 'no reason to live', 'end it all',
    'better off dead',
  ];

  static const _offlineTips = [
    "That sounds like a lot. Let's keep it small: have some water and take a few slow breaths. Then maybe message someone you trust.",
    "Moving to a new place is hard, and it's okay to feel unsettled. A short walk or a call home can help a little.",
    "You're doing better than you think. Try one tiny step today, like the next item on your checklist.",
  ];

  final _msgs = <_Msg>[const _Msg(false, _greeting)];
  final _input = TextEditingController();
  final _scroll = ScrollController();
  String? _mood;
  bool _thinking = false;

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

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

  bool _risky(String text) {
    final t = text.toLowerCase();
    return _riskWords.any(t.contains);
  }

  String _crisisReply() {
    final lines = (ref.read(crisisLinesProvider).valueOrNull ?? []).take(3).toList();
    final list = lines.map((c) => '${c.name}: ${c.phone}').join('\n');
    return "I'm really sorry you're hurting this much. You deserve support from a real person right now. "
        'Please reach out to someone near you, or one of these lines:\n\n$list\n\n'
        'If you might act on these thoughts or you are in danger, call your local emergency number now. '
        "I'm here too, and I'm glad you told me.";
  }

  String _offlineReply() => _offlineTips[_msgs.length % _offlineTips.length];

  void _scrollDown() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(_scroll.position.maxScrollExtent,
          duration: 250.ms, curve: Curves.easeOut);
    });
  }

  Future<void> _send(String raw) async {
    final text = raw.trim();
    if (text.isEmpty || _thinking) return;
    _input.clear();
    setState(() {
      _msgs.add(_Msg(true, text));
      _thinking = true;
    });
    _scrollDown();

    String reply;
    if (_risky(text)) {
      reply = _crisisReply();
    } else {
      try {
        final recent = _msgs.skip(math.max(0, _msgs.length - 14));
        final turns = [for (final m in recent) ChatTurn(m.fromUser, m.text)];
        reply = await ref.read(geminiServiceProvider).wellbeingChat(turns) ?? _offlineReply();
      } on GeminiException catch (e) {
        reply = '${_offlineReply()}\n\n(AI unavailable: ${e.message})';
      } catch (_) {
        reply = _offlineReply();
      }
    }
    if (!mounted) return;
    setState(() {
      _msgs.add(_Msg(false, reply));
      _thinking = false;
    });
    _scrollDown();
  }

  Widget _bubble(_Msg m) {
    final t = Theme.of(context).textTheme;
    final maxW = MediaQuery.sizeOf(context).width * 0.72;
    return Align(
      alignment: m.fromUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(maxWidth: maxW),
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: m.fromUser ? AppColors.black : AppColors.lavenderLight,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(m.fromUser ? 18 : 4),
            bottomRight: Radius.circular(m.fromUser ? 4 : 18),
          ),
        ),
        child: SelectableText(
          m.text,
          style: t.bodyMedium?.copyWith(
              color: m.fromUser ? AppColors.white : AppColors.black, height: 1.35),
        ),
      ),
    ).animate().fadeIn(duration: 220.ms).slideY(begin: 0.15, end: 0);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final t = Theme.of(context).textTheme;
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
          Text('How are you feeling?', style: t.titleLarge),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final m in _moods)
              ChoiceChip(
                label: Text(m),
                selected: _mood == m,
                selectedColor: AppColors.lavender,
                onSelected: (_) {
                  setState(() => _mood = m);
                  _send("I'm feeling $m today.");
                },
              ),
          ]),
          const SizedBox(height: 20),

          // ---- Chat box ----
          Row(children: [
            const Icon(Icons.chat_bubble_outline_rounded, size: 20),
            const SizedBox(width: 8),
            Expanded(child: Text('Chat with Dormy', style: t.titleMedium)),
            if (_msgs.length > 1)
              TextButton(
                onPressed: () => setState(() {
                  _msgs
                    ..clear()
                    ..add(const _Msg(false, _greeting));
                  _mood = null;
                }),
                child: const Text('Clear'),
              ),
          ]),
          if (!Env.hasGemini)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                'AI chat is off (no GEMINI_API_KEY in .env). Dormy will reply with simple tips.',
                style: t.bodySmall?.copyWith(color: AppColors.grey),
              ),
            ),
          Container(
            height: 320,
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.divider),
            ),
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    controller: _scroll,
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                    children: [
                      for (final m in _msgs) _bubble(m),
                      if (_thinking)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                          child: Text('Dormy is typing…',
                              style: t.bodySmall?.copyWith(color: AppColors.grey))
                              .animate(onPlay: (c) => c.repeat(reverse: true))
                              .fade(begin: 0.4, end: 1, duration: 600.ms),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 8, 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _input,
                          minLines: 1,
                          maxLines: 3,
                          textInputAction: TextInputAction.send,
                          onSubmitted: _send,
                          decoration: InputDecoration(
                            hintText: 'Tell Dormy how you feel…',
                            filled: true,
                            fillColor: AppColors.lavenderLight,
                            contentPadding:
                            const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      IconButton.filled(
                        style: IconButton.styleFrom(backgroundColor: AppColors.black),
                        onPressed: _thinking ? null : () => _send(_input.text),
                        icon: const Icon(Icons.arrow_upward_rounded, color: AppColors.white),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Dormy is an AI companion, not a therapist. Messages are sent to Google Gemini to write replies and are not saved in the app.',
            style: t.bodySmall?.copyWith(color: AppColors.grey),
          ),

          const SizedBox(height: 24),
          Text(l.crisisLines, style: t.titleLarge),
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