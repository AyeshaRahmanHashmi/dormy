import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/config/app_images.dart';
import '../../core/theme/app_colors.dart';
import '../models/university.dart';

/// Shows a university photo. Looks in assets/images/universities/ for a file
/// named after the university's id, short name or name, with ANY common
/// extension (png, jpg, jpeg, webp), ignoring upper/lower case. A web address
/// in the JSON `image` field also works.
class UniversityImage extends StatelessWidget {
  const UniversityImage({super.key, required this.university, this.height = 140});

  final University university;
  final double height;

  static Future<List<String>>? _files;

  /// Every asset inside the universities folder, read once from the app's asset list.
  static Future<List<String>> _folderFiles() => _files ??= () async {
    try {
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      return manifest
          .listAssets()
          .where((a) => a.startsWith('${AppImages.universities}/'))
          .toList();
    } catch (_) {
      return <String>[];
    }
  }();

  static String _base(String path) {
    final file = path.split('/').last;
    final dot = file.lastIndexOf('.');
    return (dot > 0 ? file.substring(0, dot) : file).toLowerCase();
  }

  /// "Quaid-i-Azam University" -> qau, "University of the Punjab" -> pu / up.
  static Set<String> _acronyms(String name) {
    const skip = {'of', 'the', 'and', 'for', 'in', 'at'};
    final words = name
        .toLowerCase()
        .split(RegExp(r'[^a-z0-9]+'))
        .where((w) => w.length > 1 && !skip.contains(w))
        .toList();
    if (words.isEmpty) return {};
    String initials(List<String> w) => w.map((e) => e[0]).join();
    final withoutUni = words.where((w) => w != 'university').toList();
    return {initials(words), '${initials(withoutUni)}u'};
  }

  static const _imageExt = ['.png', '.jpg', '.jpeg', '.webp'];

  /// An asset path, a web address, or null if nothing matches.
  Future<String?> _resolve() async {
    final u = university;
    final json = u.image?.trim() ?? '';
    if (json.startsWith('http')) return json;

    final files = (await _folderFiles())
        .where((f) => _imageExt.any(f.toLowerCase().endsWith))
        .toList();

    // 1. The path written in the JSON, if that exact asset exists.
    if (json.isNotEmpty && files.contains(json)) return json;

    final slug = u.name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_');
    final names = <String>{
      if (json.isNotEmpty) _base(json),
      u.id.toLowerCase(),
      u.id.toLowerCase().replaceFirst(RegExp(r'^uni[_-]'), ''),
      u.shortName.toLowerCase(),
      slug,
      ..._acronyms(u.name),
    }..removeWhere((e) => e.isEmpty);

    // 2. File name equals one of the names.
    for (final f in files) {
      if (names.contains(_base(f))) return f;
    }
    // 3. File name (3+ letters) appears inside the university's name or id.
    final haystack = '${u.name} ${u.id}'.toLowerCase();
    for (final f in files) {
      final b = _base(f);
      if (b.length >= 3 && haystack.contains(b)) return f;
    }

    if (kDebugMode) {
      debugPrint('UniversityImage: no image for "${u.id}" (${u.name}). '
          'Tried names $names. Files in ${AppImages.universities}: '
          '${files.map(_base).toList()}');
    }
    return null;
  }

  Widget _placeholder() => Container(
    height: height,
    width: double.infinity,
    color: AppColors.lavender.withOpacity(0.4),
    alignment: Alignment.center,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.school_outlined, size: 44, color: AppColors.lavenderDeep),
        if (university.shortName.isNotEmpty)
          Text(university.shortName,
              style: const TextStyle(
                  color: AppColors.lavenderDark, fontWeight: FontWeight.w800)),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: _resolve(),
      builder: (context, snap) {
        final path = snap.data;
        if (path == null) return _placeholder();

        final image = path.startsWith('http')
            ? Image.network(path,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
            errorBuilder: (_, __, ___) => _placeholder())
            : Image.asset(path,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
            errorBuilder: (_, __, ___) => _placeholder());

        // Whole picture, centred, never cropped or stretched.
        return Container(
          height: height,
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.lavender.withOpacity(0.35),
                Colors.white,
              ],
            ),
          ),
          padding: const EdgeInsets.all(12),
          child: Center(child: image),
        );
      },
    );
  }
}