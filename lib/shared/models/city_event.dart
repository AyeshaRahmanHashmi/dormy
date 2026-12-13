class CityEvent {
  const CityEvent({
    required this.id,
    required this.cityId,
    required this.title,
    required this.date,
    this.location = '',
    this.description = '',
    this.url,
  });

  final String id;
  final String cityId;
  final String title;
  final DateTime date;
  final String location;
  final String description;
  final String? url;

  factory CityEvent.fromJson(Map<String, dynamic> j) => CityEvent(
        id: j['id'] as String,
        cityId: j['cityId'] as String? ?? '',
        title: j['title'] as String? ?? '',
        date: DateTime.tryParse(j['date'] as String? ?? '') ?? DateTime.now(),
        location: j['location'] as String? ?? '',
        description: j['description'] as String? ?? '',
        url: j['url'] as String?,
      );
}
