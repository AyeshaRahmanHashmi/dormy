import 'json_utils.dart';

class City {
  const City({
    required this.id,
    required this.name,
    required this.country,
    this.lat,
    this.lng,
    this.description = '',
  });

  final String id;
  final String name;
  final String country;
  final double? lat;
  final double? lng;
  final String description;

  /// True if [value] (an id or a name from another data file) refers to this city.
  bool matches(String? value) => sameId(value, id) || sameId(value, name);

  factory City.fromJson(Map<String, dynamic> j) {
    final name = J.str(j, ['name', 'cityName', 'city']);
    return City(
      id: J.str(j, ['id', 'cityId', 'city_id', 'slug'], name),
      name: name,
      country: J.str(j, ['country']),
      lat: J.dbl(j, ['lat', 'latitude']),
      lng: J.dbl(j, ['lng', 'lon', 'long', 'longitude']),
      description: J.str(j, ['description', 'about']),
    );
  }
}