import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/models/checklist_item.dart';
import '../../shared/models/city.dart';
import '../../shared/models/city_event.dart';
import '../../shared/models/crisis_line.dart';
import '../../shared/models/culture_card.dart';
import '../../shared/models/hostel.dart';
import '../../shared/models/phrase.dart';
import '../../shared/models/university.dart';
import '../../shared/models/user_profile.dart';
import '../dependency_graph/dependency_service.dart';
import '../dependency_graph/task_node.dart';
import 'package:flutter/material.dart' show TimeOfDay;

import '../../features/reminders/domain/reminder.dart';
import '../../features/settings/domain/notification_settings.dart';
import '../../features/syllabus/domain/deadline.dart';
import '../services/calendar_service.dart';
import '../services/firebase_service.dart';
import '../services/gemini_service.dart';
import '../services/hive_service.dart';
import '../services/json_loader.dart';
import '../services/notification_service.dart';
import '../services/supabase_service.dart';
import '../services/tts_service.dart';

// ---- Services (hive + supabase are overridden in main.dart after init) ----
final hiveServiceProvider =
    Provider<HiveService>((ref) => throw UnimplementedError());
final supabaseServiceProvider =
    Provider<SupabaseService>((ref) => throw UnimplementedError());
final firebaseServiceProvider =
    Provider<FirebaseService>((ref) => throw UnimplementedError());
final notificationServiceProvider =
    Provider<NotificationService>((ref) => throw UnimplementedError());
final geminiServiceProvider = Provider((ref) => GeminiService());
final ttsServiceProvider = Provider((ref) => TtsService());
final calendarServiceProvider = Provider((ref) => CalendarService());
final jsonLoaderProvider = Provider((ref) => JsonLoader());

// ---- Profile ----
class ProfileNotifier extends StateNotifier<UserProfile?> {
  ProfileNotifier(this._ref) : super(_ref.read(hiveServiceProvider).readProfile());
  final Ref _ref;

  Future<void> save(UserProfile p) async {
    state = p;
    await _ref.read(hiveServiceProvider).saveProfile(p);
    // Best-effort cloud backup; never blocks or breaks the local flow.
    _ref.read(supabaseServiceProvider).backupProfile(p).catchError((_) {});
    _ref.read(firebaseServiceProvider).saveProfile(p).catchError((_) {});
  }

  Future<void> setCompleted(Set<String> ids) async {
    final p = state;
    if (p != null) await save(p.copyWith(completedTaskIds: ids));
  }

  Future<void> setLanguage(String code) async {
    final p = state;
    if (p != null) await save(p.copyWith(languageCode: code));
  }

  Future<void> reset() async {
    state = null;
    await _ref.read(hiveServiceProvider).clearProfile();
  }
}

final profileProvider =
    StateNotifierProvider<ProfileNotifier, UserProfile?>(ProfileNotifier.new);

// ---- Curated content ----
final citiesProvider =
    FutureProvider<List<City>>((ref) => ref.read(jsonLoaderProvider).cities());
final universitiesProvider = FutureProvider<List<University>>(
    (ref) => ref.read(jsonLoaderProvider).universities());
final hostelsProvider =
    FutureProvider<List<Hostel>>((ref) => ref.read(jsonLoaderProvider).hostels());
final checklistTemplatesProvider = FutureProvider<List<ChecklistItem>>(
    (ref) => ref.read(jsonLoaderProvider).checklistTemplates());
final cultureCardsProvider = FutureProvider<List<CultureCard>>(
    (ref) => ref.read(jsonLoaderProvider).cultureCards());
final phrasesProvider =
    FutureProvider<List<Phrase>>((ref) => ref.read(jsonLoaderProvider).phrases());
final eventsProvider =
    FutureProvider<List<CityEvent>>((ref) => ref.read(jsonLoaderProvider).events());
final crisisLinesProvider = FutureProvider<List<CrisisLine>>(
    (ref) => ref.read(jsonLoaderProvider).crisisLines());

// ---- Checklist dependency graph ----
final dependencyServiceProvider = FutureProvider<DependencyService>((ref) async {
  final items = await ref.watch(checklistTemplatesProvider.future);
  return DependencyService(items);
});

final checklistNodesProvider = FutureProvider<List<TaskNode>>((ref) async {
  final svc = await ref.watch(dependencyServiceProvider.future);
  final done = ref.watch(profileProvider.select((p) => p?.completedTaskIds)) ?? {};
  return svc.resolve(done);
});

// ---- Firebase auth ----
final authStateProvider = StreamProvider<User?>(
    (ref) => ref.watch(firebaseServiceProvider).authChanges);

// ---- Notification settings ----
class NotifSettingsNotifier extends StateNotifier<NotifSettings> {
  NotifSettingsNotifier(this._ref)
      : super(NotifSettings.decode(
            _ref.read(hiveServiceProvider).cacheGet('notif_settings')));
  final Ref _ref;

  Future<void> update(NotifSettings s) async {
    state = s;
    await _ref.read(hiveServiceProvider).cachePut('notif_settings', s.encode());
    await _ref.read(remindersProvider.notifier).sync();
  }

  /// Turns notifications on (asking the OS for permission) or off.
  /// Returns false if the user denied permission.
  Future<bool> setEnabled(bool on) async {
    if (on) {
      final ok = await _ref.read(notificationServiceProvider).requestPermission();
      if (!ok) return false;
    }
    await update(state.copyWith(enabled: on));
    return true;
  }
}

final notifSettingsProvider =
    StateNotifierProvider<NotifSettingsNotifier, NotifSettings>(NotifSettingsNotifier.new);

// ---- Reminders ----
class RemindersNotifier extends StateNotifier<List<Reminder>> {
  RemindersNotifier(this._ref) : super(const []) {
    final raw = _ref.read(hiveServiceProvider).cacheGet('reminders');
    if (raw != null) {
      try {
        state = (jsonDecode(raw) as List)
            .map((e) => Reminder.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      } catch (_) {}
    }
    // Re-register OS notifications on every launch (cheap and keeps them fresh).
    Future.microtask(sync);
  }
  final Ref _ref;

  int _nextId() {
    final hive = _ref.read(hiveServiceProvider);
    final id = int.tryParse(hive.cacheGet('reminder_seq') ?? '') ?? 100;
    hive.cachePut('reminder_seq', '${id + 1}');
    return id;
  }

  bool hasKey(String key) => state.any((r) => r.sourceKey == key);

  Future<void> addCustom(String title, DateTime when) =>
      _add(Reminder(id: _nextId(), title: title, target: when, kind: ReminderKind.custom));

  Future<void> addDeadlines(List<Deadline> items) async {
    final fresh = <Reminder>[];
    for (final d in items) {
      final key = 'deadline:${d.title}:${d.date.toIso8601String()}';
      if (hasKey(key) || fresh.any((r) => r.sourceKey == key)) continue;
      fresh.add(Reminder(
          id: _nextId(),
          title: d.title,
          target: d.date,
          kind: ReminderKind.deadline,
          sourceKey: key));
    }
    if (fresh.isEmpty) return;
    state = [...state, ...fresh];
    await _persistAndSync();
  }

  /// Adds a reminder for an event, or removes it if one already exists.
  Future<bool> toggleEvent(String eventId, String title, DateTime start) async {
    final key = 'event:$eventId';
    if (hasKey(key)) {
      state = state.where((r) => r.sourceKey != key).toList();
      await _persistAndSync();
      return false;
    }
    await _add(Reminder(
        id: _nextId(),
        title: title,
        target: start,
        kind: ReminderKind.event,
        sourceKey: key));
    return true;
  }

  Future<void> remove(int id) async {
    state = state.where((r) => r.id != id).toList();
    await _persistAndSync();
  }

  Future<void> clear() async {
    state = const [];
    await _persistAndSync();
  }

  Future<void> _add(Reminder r) async {
    state = [...state, r];
    await _persistAndSync();
  }

  Future<void> _persistAndSync() async {
    await _ref
        .read(hiveServiceProvider)
        .cachePut('reminders', jsonEncode(state.map((e) => e.toJson()).toList()));
    await sync();
  }

  /// Cancels every scheduled notification and re-registers the current ones.
  Future<void> sync() async {
    final svc = _ref.read(notificationServiceProvider);
    final s = _ref.read(notifSettingsProvider);
    await svc.cancelAll();
    if (!s.enabled) return;
    for (final r in state) {
      await svc.schedule(
        id: r.id,
        title: r.title,
        body: r.bodyText(s),
        when: r.fireAt(s),
      );
    }
    if (s.dailyEnabled) {
      await svc.scheduleDaily(
        title: 'Dormy',
        body: 'Take one small step on your arrival checklist 💜',
        time: TimeOfDay(hour: s.dailyHour, minute: s.dailyMinute),
      );
    }
  }
}

final remindersProvider =
    StateNotifierProvider<RemindersNotifier, List<Reminder>>(RemindersNotifier.new);

// ---- Deadlines extracted from syllabi (stored locally) ----
class DeadlinesNotifier extends StateNotifier<List<Deadline>> {
  DeadlinesNotifier(this._ref) : super(const []) {
    final raw = _ref.read(hiveServiceProvider).cacheGet('deadlines');
    if (raw != null) {
      state = (jsonDecode(raw) as List)
          .map((e) => Deadline.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList()
        ..sort((a, b) => a.date.compareTo(b.date));
    }
  }
  final Ref _ref;

  Future<void> addAll(List<Deadline> items) async {
    final all = [...state];
    for (final d in items) {
      final dup = all.any((x) => x.title == d.title && x.date == d.date);
      if (!dup) all.add(d);
    }
    all.sort((a, b) => a.date.compareTo(b.date));
    state = all;
    await _persist();
  }

  Future<void> remove(Deadline d) async {
    state = state.where((x) => !(x.title == d.title && x.date == d.date)).toList();
    await _persist();
  }

  Future<void> clear() async {
    state = const [];
    await _persist();
  }

  Future<void> _persist() => _ref
      .read(hiveServiceProvider)
      .cachePut('deadlines', jsonEncode(state.map((e) => e.toJson()).toList()));
}

final deadlinesProvider =
    StateNotifierProvider<DeadlinesNotifier, List<Deadline>>(DeadlinesNotifier.new);

/// True while login/sign-up is in progress, so the router does not bounce the
/// user to /onboarding between "account created" and "profile saved".
final authBusyProvider = StateProvider<bool>((ref) => false);
