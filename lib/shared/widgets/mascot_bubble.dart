import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../features/mascot/presentation/widgets/mascot_view.dart';

/// Mascot + speech bubble used for tips and nudges.
class MascotBubble extends StatelessWidget {
  const MascotBubble({super.key, required this.message, this.mascotSize = 72});

  final String message;
  final double mascotSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        MascotView(size: mascotSize),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: const BoxDecoration(
              color: AppColors.lavenderLight,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
                bottomRight: Radius.circular(20),
                bottomLeft: Radius.circular(4),
              ),
            ),
            child: Text(message, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ),
      ],
    );
  }
}
