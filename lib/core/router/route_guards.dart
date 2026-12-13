import '../../shared/models/user_profile.dart';

class RouteGuards {
  RouteGuards._();

  static const _open = {'/splash', '/auth', '/onboarding'};

  /// - No profile + no Firebase user  -> /auth
  /// - No profile + signed in         -> /onboarding (finish university setup)
  /// - Has profile                    -> keep out of /auth and /onboarding
  /// The splash screen is never redirected so its animation can finish.
  static String? redirect({
    required UserProfile? profile,
    required bool signedIn,
    required String location,
    bool holdAuth = false,
  }) {
    if (location == '/splash') return null;
    if (holdAuth && location == '/auth') return null;
    if (profile == null) {
      if (signedIn) return location == '/onboarding' ? null : '/onboarding';
      return location == '/auth' ? null : '/auth';
    }
    if (location == '/auth' || location == '/onboarding') return '/home';
    return null;
  }
}
