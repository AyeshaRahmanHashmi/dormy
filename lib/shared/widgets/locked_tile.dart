import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// A checklist row that is greyed out with a lock until prerequisites are done.
class LockedTile extends StatelessWidget {
  const LockedTile({
    super.key,
    required this.title,
    this.subtitle,
    this.locked = false,
    this.done = false,
    this.onChanged,
    this.onLockedTap,
  });

  final String title;
  final String? subtitle;
  final bool locked;
  final bool done;
  final ValueChanged<bool>? onChanged;
  final VoidCallback? onLockedTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Opacity(
      opacity: locked ? 0.55 : 1,
      child: Card(
        child: ListTile(
          onTap: locked ? onLockedTap : () => onChanged?.call(!done),
          leading: AnimatedSwitcher(
            duration: const Duration(milliseconds: 320),
            switchInCurve: Curves.easeOutBack,
            transitionBuilder: (child, anim) => ScaleTransition(
              scale: anim,
              child: RotationTransition(
                turns: Tween(begin: 0.9, end: 1.0).animate(anim),
                child: child,
              ),
            ),
            child: locked
                ? const Icon(Icons.lock_rounded, key: ValueKey('lock'), color: AppColors.lavenderDeep)
                : Checkbox(
                key: const ValueKey('box'),
                value: done,
                onChanged: (v) => onChanged?.call(v ?? false)),
          ),
          title: Text(
            title,
            style: t.titleSmall?.copyWith(
              decoration: done ? TextDecoration.lineThrough : null,
            ),
          ),
          subtitle: subtitle == null ? null : Text(subtitle!),
        ),
      ),
    );
  }
}
