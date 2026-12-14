import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../mascot/presentation/widgets/mascot_view.dart';

/// Animated launch screen: lavender blobs drift, the mascot pops in, the logo
/// and tagline fade up, then we hand over to the router (which decides between
/// auth / onboarding / dashboard).
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 2800), () {
      if (mounted) context.go('/home');
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Widget _blob(double size, Color color) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Stack(
        children: [
          Positioned(
            top: -90,
            left: -70,
            child: _blob(260, AppColors.lavenderLight)
                .animate(onPlay: (c) => c.repeat(reverse: true))
                .moveY(begin: 0, end: 24, duration: 3.seconds, curve: Curves.easeInOut),
          ),
          Positioned(
            bottom: -110,
            right: -80,
            child: _blob(300, AppColors.lavender.withOpacity(0.55))
                .animate(onPlay: (c) => c.repeat(reverse: true))
                .moveY(begin: 0, end: -28, duration: 3.5.seconds, curve: Curves.easeInOut),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const MascotView(size: 230)
                    .animate()
                    .scale(
                        begin: const Offset(0.3, 0.3),
                        end: const Offset(1, 1),
                        duration: 750.ms,
                        curve: Curves.elasticOut)
                    .fadeIn(duration: 300.ms),
                const SizedBox(height: 24),
                Text(l.splashTagline,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.lavenderDark, fontWeight: FontWeight.w600))
                    .animate(delay: 700.ms)
                    .fadeIn(duration: 500.ms)
                    .slideY(begin: 0.4, end: 0, curve: Curves.easeOutCubic),
                const SizedBox(height: 8),
                Text(l.splashTagline,
                        style: Theme.of(context)
                            .textTheme
                            .bodyLarge
                            ?.copyWith(color: AppColors.grey))
                    .animate(delay: 1000.ms)
                    .fadeIn(duration: 500.ms),
              ],
            ),
          ),
          Positioned(
            bottom: 56,
            left: 0,
            right: 0,
            child: const Center(
              child: SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                    strokeWidth: 3, color: AppColors.lavenderDeep),
              ),
            ).animate(delay: 1400.ms).fadeIn(),
          ),
        ],
      ),
    );
  }
}
