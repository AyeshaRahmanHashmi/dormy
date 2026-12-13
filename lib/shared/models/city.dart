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

  factory City.fromJson(Map<String, dynamic> j) => City(
        id: j['id'] as String,
        name: j['name'] as String? ?? '',
        country: j['country'] as String? ?? '',
        lat: (j['lat'] as num?)?.toDouble(),
        lng: (j['lng'] as num?)?.toDouble(),
        description: j['description'] as String? ?? '',
      );
}
