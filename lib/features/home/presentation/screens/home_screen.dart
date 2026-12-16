import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/dependency_graph/task_states.dart';
import '../../../../core/di/providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/brand_logo.dart';
import '../../../../shared/widgets/progress_ring.dart';
import '../../../mascot/presentation/widgets/mascot_view.dart';
import '../widgets/dashboard_tools.dart';
import '../widgets/tool_tile.dart';
import '../../../../core/theme/app_gradients.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final t = Theme.of(context).textTheme;
    final profile = ref.watch(profileProvider);
    final nodes = ref.watch(checklistNodesProvider).valueOrNull ?? [];
    final done = nodes.where((n) => n.state == TaskState.done).length;
    final next = nodes.where((n) => n.state == TaskState.available).toList();
    final name = (profile?.name.isNotEmpty ?? false) ? profile!.name.split(' ').first : '';

    final sections = dashboardSections(l);

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: Row(
                  children: [
                    const BrandLogo(height: 30),
                    const Spacer(),
                    IconButton.filledTonal(
                      style: IconButton.styleFrom(backgroundColor: AppColors.lavenderLight),
                      onPressed: () => context.push('/account'),
                      icon: const Icon(Icons.person_outline_rounded, color: AppColors.black),
                    ),
                  ],
                ),
              ),
            ),
            // ---- Hero: greeting + mascot ----
            SliverToBoxAdapter(
              child: Container(
                margin: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                padding: const EdgeInsets.fromLTRB(20, 16, 8, 16),
                decoration: BoxDecoration(
                  gradient: AppGradients.hero,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: const [
                    BoxShadow(color: Color(0x338B73D9), blurRadius: 18, offset: Offset(0, 8)),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name.isEmpty ? l.appName : l.hiUser(name),
                            style: t.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w800, color: AppColors.black),
                          ).animate().fadeIn(duration: 500.ms).slideX(begin: -0.1, end: 0),
                          const SizedBox(height: 6),
                          Text(l.dashTagline,
                                  style: t.bodyMedium?.copyWith(color: AppColors.lavenderDark))
                              .animate(delay: 150.ms)
                              .fadeIn(duration: 500.ms),
                          const SizedBox(height: 14),
                          GestureDetector(
                            onTap: () => context.push('/checklist'),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                children: [
                                  ProgressRing(
                                    size: 44,
                                    value: nodes.isEmpty ? 0 : done / nodes.length,
                                    label: '$done/${nodes.length}',
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      next.isEmpty ? l.allDone : next.first.title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: t.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ).animate(delay: 300.ms).fadeIn().slideY(begin: 0.2, end: 0),
                        ],
                      ),
                    ),
                    const SizedBox(width: 4),
                    const MascotView(size: 150)
                        .animate()
                        .fadeIn(duration: 400.ms)
                        .scale(
                            begin: const Offset(0.7, 0.7),
                            end: const Offset(1, 1),
                            curve: Curves.easeOutBack,
                            duration: 600.ms),
                  ],
                ),
              ).animate().fadeIn(duration: 350.ms),
            ),
            // ---- Tool sections ----
            for (final (si, s) in sections.indexed) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 10),
                  child: Text(s.title,
                          style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800))
                      .animate(delay: (80 * si).ms)
                      .fadeIn(),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: s.big ? 2 : 3,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: s.big ? 1.45 : 1.0,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, i) {
                      final tool = s.tools[i];
                      return ToolTile(
                        tool: tool,
                        big: s.big,
                        onTap: () => context.push(tool.route),
                      )
                          .animate(delay: (80 * si + 60 * i).ms)
                          .fadeIn(duration: 350.ms)
                          .slideY(begin: 0.15, end: 0, curve: Curves.easeOutCubic);
                    },
                    childCount: s.tools.length,
                  ),
                ),
              ),
            ],
            const SliverToBoxAdapter(child: SizedBox(height: 32)),
          ],
        ),
      ),
    );
  }
}
