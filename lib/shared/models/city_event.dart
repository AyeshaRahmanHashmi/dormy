import 'json_utils.dart';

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

  factory CityEvent.fromJson(Map<String, dynamic> j) {
    final title = J.str(j, ['title', 'name', 'eventName']);
    var date = J.date(j, [
      'date', 'startDate', 'start_date', 'start', 'startsAt', 'starts_at',
      'datetime', 'dateTime', 'when',
    ]) ??
        DateTime.now();

    // A separate "time" field like "17:30" is merged into a date-only value.
    final time = J.str(j, ['time', 'startTime', 'start_time']);
    final m = RegExp(r'(\d{1,2}):(\d{2})').firstMatch(time);
    if (m != null && date.hour == 0 && date.minute == 0) {
      date = DateTime(date.year, date.month, date.day, int.parse(m.group(1)!), int.parse(m.group(2)!));
    }

    return CityEvent(
      id: J.str(j, ['id', 'eventId', 'event_id'], '$title${date.toIso8601String()}'),
      cityId: J.str(j, ['cityId', 'city_id', 'city']),
      title: title,
      date: date,
      location: J.str(j, ['location', 'venue', 'place', 'address']),
      description: J.str(j, ['description', 'details', 'about']),
      url: J.strOrNull(j, ['url', 'link', 'website', 'registrationLink']),
    );
  }
}