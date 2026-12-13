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
          leading: locked
              ? const Icon(Icons.lock_outline, color: AppColors.grey)
              : Checkbox(value: done, onChanged: (v) => onChanged?.call(v ?? false)),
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
