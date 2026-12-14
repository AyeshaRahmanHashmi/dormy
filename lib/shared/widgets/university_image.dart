import 'package:flutter/material.dart';

import '../../core/config/app_images.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/asset_utils.dart';
import '../models/university.dart';

class UniversityImage extends StatelessWidget {
  const UniversityImage({super.key, required this.university, this.height = 140});

  final University university;
  final double height;

  Widget _placeholder() => Container(
    height: height,
    width: double.infinity,
    color: AppColors.lavender.withOpacity(0.4),
    child: const Icon(Icons.school_outlined, size: 48, color: AppColors.lavenderDeep),
  );

  @override
  Widget build(BuildContext context) {
    final u = university;
    final names = <String>{
      u.id.toLowerCase(),
      u.id.toLowerCase().replaceFirst(RegExp(r'^uni[_-]'), ''),
      u.shortName.toLowerCase(),
    }..removeWhere((e) => e.isEmpty);
    final candidates = <String>[
      if (u.image != null && u.image!.isNotEmpty) u.image!,
      for (final n in names) '${AppImages.universities}/$n.png',
    ];

    return FutureBuilder<String?>(
      future: AssetUtils.firstExisting(candidates),
      builder: (context, snap) {
        final path = snap.data;
        if (path == null) return _placeholder();
        return Image.asset(path,
            height: height,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => _placeholder());
      },
    );
  }
}