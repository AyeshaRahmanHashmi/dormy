import 'package:dormy/features/reminders/domain/reminder.dart';
import 'package:dormy/features/settings/domain/notification_settings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final deadline = Reminder(
      id: 1, title: 'Midterm', target: DateTime(2026, 10, 5), kind: ReminderKind.deadline);
  final event = Reminder(
      id: 2, title: 'Meetup', target: DateTime(2026, 9, 15, 17), kind: ReminderKind.event);
  final custom = Reminder(
      id: 3, title: 'Call home', target: DateTime(2026, 9, 1, 20, 30), kind: ReminderKind.custom);

  test('deadline fires N days before at the chosen time', () {
    const s = NotifSettings(daysBefore: 1, reminderHour: 9, reminderMinute: 30);
    expect(deadline.fireAt(s), DateTime(2026, 10, 4, 9, 30));
  });

  test('deadline with 0 days fires on the day', () {
    const s = NotifSettings(daysBefore: 0, reminderHour: 8);
    expect(deadline.fireAt(s), DateTime(2026, 10, 5, 8));
  });

  test('event with 0 days fires one hour before', () {
    expect(event.fireAt(const NotifSettings(daysBefore: 0)), DateTime(2026, 9, 15, 16));
    expect(event.fireAt(const NotifSettings(daysBefore: 2)), DateTime(2026, 9, 13, 17));
  });

  test('custom reminder fires exactly at its target', () {
    expect(custom.fireAt(const NotifSettings(daysBefore: 3)), DateTime(2026, 9, 1, 20, 30));
  });

  test('Reminder and NotifSettings round-trip through JSON', () {
    final back = Reminder.fromJson(deadline.toJson());
    expect(back.title, 'Midterm');
    expect(back.kind, ReminderKind.deadline);
    const s = NotifSettings(enabled: true, daysBefore: 3, dailyEnabled: true, dailyHour: 20);
    final s2 = NotifSettings.decode(s.encode());
    expect(s2.enabled, isTrue);
    expect(s2.daysBefore, 3);
    expect(s2.dailyHour, 20);
    expect(NotifSettings.decode('garbage').enabled, isFalse);
  });
}
