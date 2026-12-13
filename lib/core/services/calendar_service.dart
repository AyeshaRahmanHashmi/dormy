import 'package:add_2_calendar/add_2_calendar.dart';

class CalendarService {
  /// Opens the system calendar prefilled with the event.
  Future<bool> addEvent({
    required String title,
    required DateTime start,
    DateTime? end,
    String description = '',
    String location = '',
  }) {
    return Add2Calendar.addEvent2Cal(
      Event(
        title: title,
        description: description,
        location: location,
        startDate: start,
        endDate: end ?? start.add(const Duration(hours: 1)),
      ),
    );
  }
}
