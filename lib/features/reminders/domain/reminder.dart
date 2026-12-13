import '../../settings/domain/notification_settings.dart';

enum ReminderKind { deadline, event, custom }

/// Something to be reminded about. `target` is the thing's own date (deadline
/// day, event start, or the exact moment for custom reminders); the moment the
/// notification fires is derived from it and the user's [NotifSettings].
class Reminder {
  const Reminder({
    required this.id,
    required this.title,
    required this.target,
    required this.kind,
    this.sourceKey,
  });

  /// Stable int used as the notification id.
  final int id;
  final String title;
  final DateTime target;
  final ReminderKind kind;

  /// Dedup key, e.g. `event:e1` or `deadline:Midterm:2026-10-05`.
  final String? sourceKey;

  DateTime fireAt(NotifSettings s) {
    switch (kind) {
      case ReminderKind.custom:
        return target;
      case ReminderKind.deadline:
        final at = DateTime(target.year, target.month, target.day,
            s.reminderHour, s.reminderMinute);
        return at.subtract(Duration(days: s.daysBefore));
      case ReminderKind.event:
        return s.daysBefore == 0
            ? target.subtract(const Duration(hours: 1))
            : target.subtract(Duration(days: s.daysBefore));
    }
  }

  String bodyText(NotifSettings s) {
    final d = '${target.year}-${target.month.toString().padLeft(2, '0')}-${target.day.toString().padLeft(2, '0')}';
    switch (kind) {
      case ReminderKind.custom:
        return 'Your reminder is due.';
      case ReminderKind.deadline:
        return s.daysBefore == 0 ? 'Due today ($d)' : 'Due on $d';
      case ReminderKind.event:
        return s.daysBefore == 0 ? 'Starting in about an hour' : 'Coming up on $d';
    }
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'target': target.toIso8601String(),
        'kind': kind.name,
        'sourceKey': sourceKey,
      };

  factory Reminder.fromJson(Map<String, dynamic> j) => Reminder(
        id: (j['id'] as num).toInt(),
        title: j['title'] as String? ?? '',
        target: DateTime.tryParse(j['target'] as String? ?? '') ?? DateTime.now(),
        kind: ReminderKind.values.firstWhere(
          (k) => k.name == j['kind'],
          orElse: () => ReminderKind.custom,
        ),
        sourceKey: j['sourceKey'] as String?,
      );
}
