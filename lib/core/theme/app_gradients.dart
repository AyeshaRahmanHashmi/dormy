import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Three soft gradients, all within the white / black / lavender palette.
class AppGradients {
  AppGradients._();

  static const page = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [AppColors.white, Color(0xFFF4EFFF)],
  );

  static const hero = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFDCCFFA), AppColors.lavender, Color(0xFFB39DF0)],
  );

  static const dark = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1A1A1F), Color(0xFF34285E)],
  );

  static const soft = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFF7F3FF), Color(0xFFE6DDFB)],
  );
}

/// Paints [AppGradients.page] behind its child. Used by every route.
class PageBackground extends StatelessWidget {
  const PageBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      DecoratedBox(decoration: const BoxDecoration(gradient: AppGradients.page), child: child);
}