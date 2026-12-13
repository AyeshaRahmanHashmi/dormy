class Hostel {
  const Hostel({
    required this.id,
    required this.cityId,
    required this.name,
    this.address = '',
    this.lat,
    this.lng,
    this.priceMin,
    this.priceMax,
    this.gender = 'any',
    this.amenities = const [],
    this.contact,
    this.verified = false,
  });

  final String id;
  final String cityId;
  final String name;
  final String address;
  final double? lat;
  final double? lng;
  final int? priceMin;
  final int? priceMax;
  final String gender;
  final List<String> amenities;
  final String? contact;
  final bool verified;

  factory Hostel.fromJson(Map<String, dynamic> j) => Hostel(
        id: j['id'] as String,
        cityId: j['cityId'] as String? ?? '',
        name: j['name'] as String? ?? '',
        address: j['address'] as String? ?? '',
        lat: (j['lat'] as num?)?.toDouble(),
        lng: (j['lng'] as num?)?.toDouble(),
        priceMin: (j['priceMin'] as num?)?.toInt(),
        priceMax: (j['priceMax'] as num?)?.toInt(),
        gender: j['gender'] as String? ?? 'any',
        amenities: ((j['amenities'] as List?) ?? const []).cast<String>(),
        contact: j['contact'] as String?,
        verified: j['verified'] as bool? ?? false,
      );
}
