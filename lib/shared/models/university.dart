import 'json_utils.dart';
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

  /// Every string another file might use to refer to this university.
  Set<String> get aliases => {
    id.trim().toLowerCase(),
    name.trim().toLowerCase(),
    shortName.trim().toLowerCase(),
  }..remove('');

  factory University.fromJson(Map<String, dynamic> j) {
    final name = J.str(j, ['name', 'universityName', 'title']);
    final shortName =
    J.str(j, ['shortName', 'short_name', 'abbreviation', 'abbr', 'acronym', 'code']);
    return University(
      id: J.str(j, ['id', 'universityId', 'university_id', 'slug'],
          shortName.isNotEmpty ? shortName : name),
      cityId: J.str(j, ['cityId', 'city_id', 'city', 'cityName']),
      name: name,
      shortName: shortName,
      image: J.strOrNull(j, ['image', 'imageUrl', 'image_url', 'photo', 'img']),
      lat: J.dbl(j, ['lat', 'latitude']),
      lng: J.dbl(j, ['lng', 'lon', 'long', 'longitude']),
      website: J.strOrNull(j, ['website', 'url', 'link']),
      subCampuses: J.mapList(j, ['subCampuses', 'sub_campuses', 'campuses', 'subcampuses'])
          .map(SubCampus.fromJson)
          .toList(),
    );
  }
}