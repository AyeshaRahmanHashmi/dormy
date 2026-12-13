import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/about/presentation/screens/about_screen.dart';
import '../../features/account/presentation/screens/account_screen.dart';
import '../../features/auth/presentation/screens/auth_screen.dart';
import '../../features/calendar/presentation/screens/calendar_screen.dart';
import '../../features/checklist/presentation/screens/checklist_screen.dart';
import '../../features/contact/presentation/screens/contact_screen.dart';
import '../../features/culture/presentation/screens/culture_screen.dart';
import '../../features/events/presentation/screens/events_screen.dart';
import '../../features/help/presentation/screens/help_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/hostels/presentation/screens/hostels_screen.dart';
import '../../features/language/presentation/screens/language_screen.dart';
import '../../features/map/presentation/screens/map_screen.dart';
import '../../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../../features/reminders/presentation/screens/reminders_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/splash/presentation/screens/splash_screen.dart';
import '../../features/syllabus/presentation/screens/syllabus_screen.dart';
import '../../features/universities/presentation/screens/universities_screen.dart';
import '../../features/wellbeing/presentation/screens/wellbeing_screen.dart';
import '../../shared/widgets/page_transitions.dart';
import '../di/providers.dart';
import 'route_guards.dart';

GoRoute _route(String path, Widget Function() build, {bool fadeOnly = false}) =>
    GoRoute(
      path: path,
      pageBuilder: (context, state) =>
          dormyPage(state, build(), fadeOnly: fadeOnly),
    );

final routerProvider = Provider<GoRouter>((ref) {
  // Re-run redirects whenever the profile, Firebase user or auth-busy flag changes.
  final refresh = ValueNotifier<int>(0);
  void bump(_, __) => refresh.value++;
  ref.listen(profileProvider, bump);
  ref.listen(authStateProvider, bump);
  ref.listen(authBusyProvider, bump);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: refresh,
    redirect: (context, state) => RouteGuards.redirect(
      profile: ref.read(profileProvider),
      signedIn: ref.read(firebaseServiceProvider).currentUser != null,
      holdAuth: ref.read(authBusyProvider),
      location: state.matchedLocation,
    ),
    routes: [
      _route('/splash', () => const SplashScreen(), fadeOnly: true),
      _route('/auth', () => const AuthScreen(), fadeOnly: true),
      _route('/onboarding', () => const OnboardingScreen()),
      _route('/home', () => const HomeScreen(), fadeOnly: true),
      // Tools (pushed on top of the dashboard so Back returns to it)
      _route('/checklist', () => const ChecklistScreen()),
      _route('/syllabus', () => const SyllabusScreen()),
      _route('/calendar', () => const CalendarScreen()),
      _route('/reminders', () => const RemindersScreen()),
      _route('/events', () => const EventsScreen()),
      _route('/hostels', () => const HostelsScreen()),
      _route('/universities', () => const UniversitiesScreen()),
      _route('/map', () => const MapScreen()),
      _route('/culture', () => const CultureScreen()),
      _route('/phrases', () => const LanguageScreen()),
      _route('/wellbeing', () => const WellbeingScreen()),
      _route('/help', () => const HelpScreen()),
      _route('/contact', () => const ContactScreen()),
      _route('/account', () => const AccountScreen()),
      _route('/settings', () => const SettingsScreen()),
      _route('/about', () => const AboutScreen()),
    ],
  );
});
