import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../core/theme/app_colors.dart';

class IllustrationHeader extends StatelessWidget {
  const IllustrationHeader({
    super.key,
    required this.asset,
    this.title,
    this.subtitle,
    this.height = 150,
  });

  final String asset;
  final String? title;
  final String? subtitle;
  final double height;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        children: [
          Image.asset(asset,
              height: height,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => const SizedBox.shrink()),
          if (title != null) ...[
            const SizedBox(height: 8),
            Text(title!,
                textAlign: TextAlign.center,
                style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
          ],
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(subtitle!,
                textAlign: TextAlign.center,
                style: t.bodyMedium?.copyWith(color: AppColors.grey)),
          ],
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.06, end: 0);
  }
}