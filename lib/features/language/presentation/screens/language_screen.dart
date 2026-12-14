import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/constants.dart';
import '../../../../core/di/providers.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../core/config/app_images.dart';
import '../../../../shared/widgets/illustration_header.dart';

class LanguageScreen extends ConsumerWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final data = ref.watch(phrasesProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.phrases)),
      body: data.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => EmptyState(title: l.emptyTitle, body: '$e'),
        data: (list) => list.isEmpty
            ? EmptyState(title: l.emptyTitle, body: l.emptyBody)
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const IllustrationHeader(asset: AppImages.people, height: 120),
                  for (final p in list)
                    Card(
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(16),
                        title: Text(p.english),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 6),
                            if (p.urdu.isNotEmpty)
                              Text(p.urdu,
                                  textDirection: TextDirection.rtl,
                                  style: const TextStyle(
                                      fontFamily: Constants.urduFont,
                                      fontSize: 22,
                                      height: 1.9,
                                      color: Colors.black)),
                            if (p.transliteration.isNotEmpty)
                              Text(p.transliteration),
                          ],
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.volume_up_outlined),
                          onPressed: () => ref
                              .read(ttsServiceProvider)
                              .speak(p.urdu.isNotEmpty ? p.urdu : p.local),
                        ),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}
