import 'json_utils.dart';

class Hostel {
  const Hostel({
    required this.id,
    required this.cityId,
    required this.name,
    this.approxLocation = false,
    this.universityId = '',
    this.address = '',
    this.lat,
    this.lng,
    this.priceMin,
    this.priceMax,
    this.currency = 'PKR',
    this.gender = 'any',
    this.amenities = const [],
    this.contact,
    this.verified = false,
    this.onCampus = false,
    this.notes = '',
    this.sourceUrl,
    this.lastVerified,
  });

  final String id;
  final String cityId;
  final String universityId;
  final bool approxLocation;
  final String name;
  final String address;
  final double? lat;
  final double? lng;
  final int? priceMin;
  final int? priceMax;
  final String currency;
  final String gender;
  final List<String> amenities;
  final String? contact;
  final bool verified;
  final bool onCampus;
  final String notes;
  final String? sourceUrl;
  final String? lastVerified;

  factory Hostel.fromJson(Map<String, dynamic> j) {
    final name = J.str(j, ['name', 'hostelName', 'title']);
    final assoc = J.str(j, ['associationType', 'association_type', 'type']);
    // Your data puts "[citation:12]" markers in notes; hide them from students.
    final notes = J
        .str(j, ['notes', 'note', 'description', 'about'])
        .replaceAll(RegExp(r'\s*\[citation:\d+\]'), '')
        .trim();
    return Hostel(
      id: J.str(j, ['id', 'hostelId', 'hostel_id'], name),
      cityId: J.str(j, ['cityId', 'city_id', 'city']),
      approxLocation: J.str(j, ['locationAccuracy', 'location_accuracy'], 'exact').toLowerCase() != 'exact',
      universityId: J.str(j, [
        'universityId', 'university_id', 'university', 'nearUniversity', 'near_university', 'uni',
      ]),
      name: name,
      address: J.str(j, ['address', 'location', 'area']),
      lat: J.dbl(j, ['lat', 'latitude']),
      lng: J.dbl(j, ['lng', 'lon', 'long', 'longitude']),
      priceMin: J.integer(j, [
        'rentMin', 'rent_min', 'priceMin', 'price_min', 'minPrice', 'min_price',
        'price', 'rent', 'monthlyRent',
      ]),
      priceMax: J.integer(j, [
        'rentMax', 'rent_max', 'priceMax', 'price_max', 'maxPrice', 'max_price',
        'price', 'rent', 'monthlyRent',
      ]),
      currency: J.str(j, ['currency'], 'PKR'),
      gender: J.str(j, ['gender', 'for'], 'any'),
      amenities: J.strList(j, ['amenities', 'facilities', 'features']),
      contact: J.strOrNull(j, ['contact', 'phone', 'phoneNumber', 'contactNumber', 'whatsapp']),
      verified: J.boolean(j, ['verified', 'isVerified']) || assoc == 'on_campus_official',
      onCampus: assoc == 'on_campus_official',
      notes: notes,
      sourceUrl: J.strOrNull(j, ['associationSourceUrl', 'sourceUrl', 'source_url', 'source']),
      lastVerified: J.strOrNull(j, ['lastVerifiedDate', 'last_verified', 'verifiedOn']),
    );
  }
}