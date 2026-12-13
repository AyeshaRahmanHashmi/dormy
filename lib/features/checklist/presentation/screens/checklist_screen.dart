import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/dependency_graph/task_states.dart';
import '../../../../core/di/providers.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/models/checklist_item.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/locked_tile.dart';

class ChecklistScreen extends ConsumerWidget {
  const ChecklistScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final nodes = ref.watch(checklistNodesProvider);
    final items = ref.watch(checklistTemplatesProvider).valueOrNull ?? [];
    final byId = <String, ChecklistItem>{for (final i in items) i.id: i};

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
              for (final n in list)
                LockedTile(
                  title: n.title,
                  subtitle: n.state == TaskState.locked
                      ? l.lockedHint
                      : byId[n.id]?.description,
                  locked: n.state == TaskState.locked,
                  done: n.state == TaskState.done,
                  onLockedTap: () => ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(SnackBar(content: Text(l.lockedHint))),
                  onChanged: (checked) async {
                    final svc = await ref.read(dependencyServiceProvider.future);
                    final done =
                        ref.read(profileProvider)?.completedTaskIds ?? {};
                    final next = checked
                        ? svc.complete(n.id, done)
                        : svc.uncomplete(n.id, done);
                    await ref.read(profileProvider.notifier).setCompleted(next);
                  },
                ),
            ],
          );
        },
      ),
    );
  }
}
