class CrisisLine {
  const CrisisLine({
    required this.id,
    required this.name,
    required this.phone,
    this.country = '',
    this.description = '',
    this.hours = '',
  });

  final String id;
  final String name;
  final String phone;
  final String country;
  final String description;
  final String hours;

  factory CrisisLine.fromJson(Map<String, dynamic> j) => CrisisLine(
        id: j['id'] as String,
        name: j['name'] as String? ?? '',
        phone: j['phone'] as String? ?? '',
        country: j['country'] as String? ?? '',
        description: j['description'] as String? ?? '',
        hours: j['hours'] as String? ?? '',
      );
}
