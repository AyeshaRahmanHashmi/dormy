import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import 'dashboard_tools.dart';
import '../../../../core/theme/app_gradients.dart';

/// A tappable dashboard tile with a subtle press-scale animation.
class ToolTile extends StatefulWidget {
  const ToolTile({super.key, required this.tool, required this.onTap, this.big = false});

  final DashTool tool;
  final VoidCallback onTap;
  final bool big;

  @override
  State<ToolTile> createState() => _ToolTileState();
}

class _ToolTileState extends State<ToolTile> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final dark = widget.tool.dark;
    final fg = dark ? AppColors.white : AppColors.black;
    final iconBg = dark ? AppColors.lavender : AppColors.white;
    final big = widget.big;

    return GestureDetector(
      onTapDown: (_) => setState(() => _down = true),
      onTapCancel: () => setState(() => _down = false),
      onTapUp: (_) => setState(() => _down = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? 0.95 : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: Container(
          padding: EdgeInsets.all(big ? 16 : 12),
          decoration: BoxDecoration(
            gradient: dark ? AppGradients.dark : AppGradients.soft,
            borderRadius: BorderRadius.circular(big ? 24 : 20),
          ),
          child: Column(
            crossAxisAlignment: big ? CrossAxisAlignment.start : CrossAxisAlignment.center,
            mainAxisAlignment: big ? MainAxisAlignment.spaceBetween : MainAxisAlignment.center,
            children: [
              Container(
                width: big ? 46 : 40,
                height: big ? 46 : 40,
                decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
                child: Icon(widget.tool.icon,
                    size: big ? 24 : 22,
                    color: dark ? AppColors.black : AppColors.lavenderDeep),
              ),
              SizedBox(height: big ? 0 : 8),
              Text(
                widget.tool.label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: big ? TextAlign.start : TextAlign.center,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: fg,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
