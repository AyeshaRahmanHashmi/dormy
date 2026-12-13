import 'package:dormy/core/router/route_guards.dart';
import 'package:dormy/features/syllabus/domain/deadline.dart';
import 'package:dormy/shared/models/user_profile.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Deadline.parse reads "YYYY-MM-DD - item" lines', () {
    final out = Deadline.parse('''
Grading: 40% final
2026-10-05 - Midterm exam
- 2026-11-20: Project report
not a date line
''');
    expect(out.length, 2);
    expect(out.first.title, 'Midterm exam');
    expect(out.last.date, DateTime(2026, 11, 20));
  });

  group('RouteGuards.redirect', () {
    const profile = UserProfile(name: 'A', cityId: 'lahore');

    test('splash is never redirected', () {
      expect(RouteGuards.redirect(profile: null, signedIn: false, location: '/splash'), isNull);
    });
    test('no profile, signed out -> /auth', () {
      expect(RouteGuards.redirect(profile: null, signedIn: false, location: '/home'), '/auth');
    });
    test('no profile, signed in -> /onboarding', () {
      expect(RouteGuards.redirect(profile: null, signedIn: true, location: '/home'), '/onboarding');
    });
    test('profile present keeps users out of /auth', () {
      expect(RouteGuards.redirect(profile: profile, signedIn: true, location: '/auth'), '/home');
    });
    test('auth hold prevents bounce to onboarding', () {
      expect(
          RouteGuards.redirect(profile: null, signedIn: true, location: '/auth', holdAuth: true),
          isNull);
    });
  });
}
