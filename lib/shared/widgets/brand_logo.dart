import 'package:flutter/material.dart';

import '../../core/config/constants.dart';
import '../../core/theme/app_colors.dart';

/// App logo from assets/images/blobman/logo.png, with a text wordmark fallback.
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.height = 48, this.light = false});

  final double height;
  final bool light;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      Constants.logo,
      height: height,
      errorBuilder: (_, __, ___) => Text(
        'dormy',
        style: TextStyle(
          fontSize: height * 0.75,
          fontWeight: FontWeight.w800,
          letterSpacing: -1,
          color: light ? AppColors.white : AppColors.black,
        ),
      ),
    );
  }
}
