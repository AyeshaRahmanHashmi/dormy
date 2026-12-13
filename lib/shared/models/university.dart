import 'sub_campus.dart';

class University {
  const University({
    required this.id,
    required this.cityId,
    required this.name,
    this.shortName = '',
    this.image,
    this.lat,
    this.lng,
    this.website,
    this.subCampuses = const [],
  });

  final String id;
  final String cityId;
  final String name;
  final String shortName;
  final String? image;
  final double? lat;
  final double? lng;
  final String? website;
  final List<SubCampus> subCampuses;

  factory University.fromJson(Map<String, dynamic> j) => University(
        id: j['id'] as String,
        cityId: j['cityId'] as String? ?? '',
        name: j['name'] as String? ?? '',
        shortName: j['shortName'] as String? ?? '',
        image: j['image'] as String?,
        lat: (j['lat'] as num?)?.toDouble(),
        lng: (j['lng'] as num?)?.toDouble(),
        website: j['website'] as String?,
        subCampuses: ((j['subCampuses'] as List?) ?? const [])
            .map((e) => SubCampus.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );
}
