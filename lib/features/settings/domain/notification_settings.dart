import 'dart:convert';

/// User preferences for reminders. Persisted as JSON in the Hive cache box.
class NotifSettings {
  const NotifSettings({
    this.enabled = false,
    this.daysBefore = 1,
    this.reminderHour = 9,
    this.reminderMinute = 0,
    this.dailyEnabled = false,
    this.dailyHour = 18,
    this.dailyMinute = 0,
  });

  final bool enabled;

  /// How many days before a deadline/event to remind (0 = on the day).
  final int daysBefore;

  /// Time of day for deadline reminders.
  final int reminderHour;
  final int reminderMinute;

  /// Daily "next checklist step" nudge.
  final bool dailyEnabled;
  final int dailyHour;
  final int dailyMinute;

  NotifSettings copyWith({
    bool? enabled,
    int? daysBefore,
    int? reminderHour,
    int? reminderMinute,
    bool? dailyEnabled,
    int? dailyHour,
    int? dailyMinute,
  }) =>
      NotifSettings(
        enabled: enabled ?? this.enabled,
        daysBefore: daysBefore ?? this.daysBefore,
        reminderHour: reminderHour ?? this.reminderHour,
        reminderMinute: reminderMinute ?? this.reminderMinute,
        dailyEnabled: dailyEnabled ?? this.dailyEnabled,
        dailyHour: dailyHour ?? this.dailyHour,
        dailyMinute: dailyMinute ?? this.dailyMinute,
      );

  Map<String, dynamic> toJson() => {
        'enabled': enabled,
        'daysBefore': daysBefore,
        'reminderHour': reminderHour,
        'reminderMinute': reminderMinute,
        'dailyEnabled': dailyEnabled,
        'dailyHour': dailyHour,
        'dailyMinute': dailyMinute,
      };

  factory NotifSettings.fromJson(Map<String, dynamic> j) => NotifSettings(
        enabled: j['enabled'] as bool? ?? false,
        daysBefore: (j['daysBefore'] as num?)?.toInt() ?? 1,
        reminderHour: (j['reminderHour'] as num?)?.toInt() ?? 9,
        reminderMinute: (j['reminderMinute'] as num?)?.toInt() ?? 0,
        dailyEnabled: j['dailyEnabled'] as bool? ?? false,
        dailyHour: (j['dailyHour'] as num?)?.toInt() ?? 18,
        dailyMinute: (j['dailyMinute'] as num?)?.toInt() ?? 0,
      );

  String encode() => jsonEncode(toJson());

  static NotifSettings decode(String? raw) {
    if (raw == null) return const NotifSettings();
    try {
      return NotifSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const NotifSettings();
    }
  }
}
