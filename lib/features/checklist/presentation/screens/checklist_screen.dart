import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/dependency_graph/task_states.dart';
import '../../../../core/di/providers.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/models/checklist_item.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/locked_tile.dart';
import '../../../../core/config/app_images.dart';
import '../../../../shared/widgets/illustration_header.dart';

class ChecklistScreen extends ConsumerWidget {
  const ChecklistScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final nodes = ref.watch(checklistNodesProvider);
    final items = ref.watch(checklistTemplatesProvider).valueOrNull ?? [];
    final byId = <String, ChecklistItem>{for (final i in items) i.id: i};

    final svc = ref.watch(dependencyServiceProvider).valueOrNull;
    final completed = ref.watch(profileProvider.select((p) => p?.completedTaskIds)) ?? <String>{};

    // "Finish first: A, B" for a locked task, so it is clear what is blocking it.
    String? blockedBy(String id) {
      final ids = svc?.blockers(id, completed) ?? const <String>[];
      if (ids.isEmpty) return null;
      return 'Finish first: ${ids.map((b) => byId[b]?.title ?? b).join(', ')}';
    }

    return Scaffold(
      appBar: AppBar(title: Text(l.navChecklist)),
      body: nodes.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => EmptyState(title: l.emptyTitle, body: '$e'),
        data: (list) {
          if (list.isEmpty) {
            return EmptyState(title: l.emptyTitle, body: l.emptyBody);
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              IllustrationHeader(
                asset: list.every((n) => n.state == TaskState.done)
                    ? AppImages.groupCelebrate
                    : AppImages.motivated,
                title: list.every((n) => n.state == TaskState.done)
                    ? l.allDone
                    : l.checklistProgress,
                subtitle:
                '${list.where((n) => n.state == TaskState.done).length} / ${list.length}',
                height: 130,
              ),
              if (svc != null && !svc.hasDependencies)
                const Card(
                  child: ListTile(
                    leading: Icon(Icons.info_outline),
                    title: Text('No prerequisites found in the checklist data'),
                    subtitle: Text(
                        'Tasks cannot lock because none of them lists a prerequisite the app understands. Check the field name in checklist_templates.json (dependsOn).'),
                  ),
                ),
              for (final n in list)
                LockedTile(
                  title: n.title,
                  subtitle: n.state == TaskState.locked
                      ? (blockedBy(n.id) ?? l.lockedHint)
                      : byId[n.id]?.description,
                  locked: n.state == TaskState.locked,
                  done: n.state == TaskState.done,
                  onLockedTap: () => ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(SnackBar(content: Text(blockedBy(n.id) ?? l.lockedHint))),
                  onChanged: (checked) async {
                    final svc = await ref.read(dependencyServiceProvider.future);
                    final done =
                        ref.read(profileProvider)?.completedTaskIds ?? <String>{};
                    final Set<String> next;
                    try {
                      next = checked
                          ? svc.complete(n.id, done)
                          : svc.uncomplete(n.id, done);
                    } on StateError {
                      return; // still locked; ignore the tap
                    }
                    await ref.read(profileProvider.notifier).setCompleted(next);

                    if (!checked && context.mounted) {
                      // Everything that was checked before, minus what is checked now,
                      // minus the task the user just unchecked = tasks that got re-locked.
                      final relocked = done.difference(next)..remove(n.id);
                      if (relocked.isNotEmpty) {
                        final names = relocked.map((id) => byId[id]?.title ?? id).join(', ');
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(SnackBar(content: Text('Locked again: $names')));
                      }
                    }
                  },
                ),
            ],
          );
        },
      ),
    );
  }
}
