import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_gradients.dart';

/// Soft fade + slight upward slide used for every route, for a seamless feel.
CustomTransitionPage<void> dormyPage(GoRouterState state, Widget child,
    {bool fadeOnly = false}) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: PageBackground(child: child),
    transitionDuration: const Duration(milliseconds: 380),
    reverseTransitionDuration: const Duration(milliseconds: 280),
    transitionsBuilder: (context, animation, secondary, child) {
      final curved =
          CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
      if (fadeOnly) return FadeTransition(opacity: curved, child: child);
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween(begin: const Offset(0, 0.04), end: Offset.zero)
              .animate(curved),
          child: child,
        ),
      );
    },
  );
}
