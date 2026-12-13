import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class ProgressRing extends StatelessWidget {
  const ProgressRing({super.key, required this.value, this.size = 96, this.label});

  /// 0.0 - 1.0
  final double value;
  final double size;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox.expand(
            child: CircularProgressIndicator(
              value: value.clamp(0, 1),
              strokeWidth: size / 9,
              strokeCap: StrokeCap.round,
              backgroundColor: AppColors.lavenderLight,
              color: AppColors.lavenderDeep,
            ),
          ),
          Text(
            label ?? '${(value * 100).round()}%',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
