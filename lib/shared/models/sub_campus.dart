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

  factory SubCampus.fromJson(Map<String, dynamic> j) => SubCampus(
        id: j['id'] as String,
        name: j['name'] as String? ?? '',
        lat: (j['lat'] as num?)?.toDouble(),
        lng: (j['lng'] as num?)?.toDouble(),
        address: j['address'] as String? ?? '',
      );
}
