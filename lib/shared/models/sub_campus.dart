import 'json_utils.dart';

class SubCampus {
  const SubCampus({
    required this.id,
    required this.name,
    this.lat,
    this.lng,
    this.address = '',
  });

  final String id;
  final String name;
  final double? lat;
  final double? lng;
  final String address;

  factory SubCampus.fromJson(Map<String, dynamic> j) {
    final name = J.str(j, ['name', 'campusName', 'title']);
    return SubCampus(
      id: J.str(j, ['id', 'campusId'], name),
      name: name,
      lat: J.dbl(j, ['lat', 'latitude']),
      lng: J.dbl(j, ['lng', 'lon', 'long', 'longitude']),
      address: J.str(j, ['address', 'location']),
    );
  }
}