import 'package:flutter/material.dart';

import '../../core/config/app_images.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/asset_utils.dart';

class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.height = 48, this.light = false});

  final double height;
  final bool light;

  Widget _wordmark() => Text(
    'dormy',
    style: TextStyle(
      fontSize: height * 0.75,
      fontWeight: FontWeight.w800,
      letterSpacing: -1,
      color: light ? AppColors.white : AppColors.black,
    ),
  );

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: AssetUtils.firstExisting(AppImages.logoCandidates),
      builder: (context, snap) {
        final path = snap.data;
        if (path == null) {
          return snap.connectionState == ConnectionState.done
              ? _wordmark()
              : SizedBox(height: height);
        }
        return Image.asset(path, height: height, errorBuilder: (_, __, ___) => _wordmark());
      },
    );
  }
}