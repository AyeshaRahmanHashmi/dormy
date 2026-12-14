import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../../../core/services/firebase_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/models/user_profile.dart';
import '../../../../shared/widgets/brand_logo.dart';
import '../../../mascot/presentation/widgets/mascot_view.dart';
import '../../../../shared/models/city_filters.dart';

/// Login / sign-up with Firebase. Sign-up also asks for city + university.
class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  bool _signUp = false;
  bool _busy = false;
  bool _obscure = true;
  String? _cityId;
  String? _uniId;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _toggle() => setState(() {
        _signUp = !_signUp;
        _error = null;
      });

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_signUp && (_cityId == null || _uniId == null)) {
      setState(() => _error = 'Please choose your city and university.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    // Grab everything BEFORE any await: a successful login disposes this screen.
    final busyFlag = ref.read(authBusyProvider.notifier);
    final fb = ref.read(firebaseServiceProvider);
    final profiles = ref.read(profileProvider.notifier);
    busyFlag.state = true;
    try {
      if (_signUp) {
        await fb.signUp(_name.text, _email.text, _password.text);
        // Saving the profile flips the router guard and moves us to /home.
        await profiles.save(UserProfile(
          name: _name.text.trim(),
          cityId: _cityId!,
          universityId: _uniId,
        ));
      } else {
        await fb.signIn(_email.text, _password.text);
        final existing = await fb.fetchProfile().catchError((_) => null);
        if (existing != null) {
          await profiles.save(existing);
        } else {
          // Signed in but no profile yet: release the hold and the guard
          // sends us to /onboarding to pick a university.
          busyFlag.state = false;
        }
      }
    } catch (e) {
      setState(() => _error = FirebaseService.friendlyError(e));
    } finally {
      busyFlag.state = false;
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _forgot() async {
    final email = _email.text.trim();
    if (email.isEmpty) {
      setState(() => _error = 'Enter your email above first.');
      return;
    }
    try {
      await ref.read(firebaseServiceProvider).sendPasswordReset(email);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Password reset email sent.')));
    } catch (e) {
      setState(() => _error = FirebaseService.friendlyError(e));
    }
  }

  Future<void> _guest() async {
    // Local-only profile so the app can be used without an account.
    final city = (await ref.read(citiesProvider.future));
    await ref.read(profileProvider.notifier).save(UserProfile(
          name: 'Guest',
          cityId: city.isEmpty ? '' : city.first.id,
        ));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final t = Theme.of(context).textTheme;
    final fbReady = ref.watch(firebaseServiceProvider).available;
    final cities = ref.watch(citiesProvider).valueOrNull ?? [];
    final chosenCity = cityFor(cities, _cityId);
    final unis = (ref.watch(universitiesProvider).valueOrNull ?? [])
        .where((u) => universityInCity(u, chosenCity))
        .toList();

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Center(child: MascotView(size: 130))
                        .animate()
                        .fadeIn(duration: 400.ms)
                        .scale(begin: const Offset(0.8, 0.8), curve: Curves.easeOutBack),
                    const Center(child: BrandLogo(height: 38)),
                    const SizedBox(height: 16),
                    AnimatedSwitcher(
                      duration: 250.ms,
                      child: Text(
                        _signUp ? l.createAccount : l.welcomeBack,
                        key: ValueKey(_signUp),
                        style: t.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(l.welcomeBody,
                        style: t.bodyMedium?.copyWith(color: AppColors.grey),
                        textAlign: TextAlign.center),
                    const SizedBox(height: 24),
                    if (!fbReady)
                      fbReady
                          ? const SizedBox(height: 0)
                          : Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.lavenderLight,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Text(
                            'Firebase is not configured yet (run `flutterfire configure`). '
                                'You can still explore as a guest.'),
                      ),
                    AnimatedSize(
                      duration: 300.ms,
                      curve: Curves.easeOutCubic,
                      child: _signUp
                          ? Padding(
                              padding: const EdgeInsets.only(bottom: 14),
                              child: TextFormField(
                                controller: _name,
                                textCapitalization: TextCapitalization.words,
                                decoration: InputDecoration(
                                    labelText: l.yourName,
                                    prefixIcon: const Icon(Icons.person_outline)),
                                validator: (v) => (v == null || v.trim().isEmpty)
                                    ? 'Enter your name'
                                    : null,
                              ),
                            )
                          : const SizedBox(width: double.infinity),
                    ),
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      decoration: InputDecoration(
                          labelText: l.email,
                          prefixIcon: const Icon(Icons.mail_outline)),
                      validator: (v) {
                        final s = v?.trim() ?? '';
                        if (s.isEmpty) return 'Enter your email';
                        if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(s)) {
                          return 'Enter a valid email';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _password,
                      obscureText: _obscure,
                      autofillHints: const [AutofillHints.password],
                      decoration: InputDecoration(
                        labelText: l.password,
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                          onPressed: () => setState(() => _obscure = !_obscure),
                        ),
                      ),
                      validator: (v) => (v == null || v.length < 6)
                          ? 'At least 6 characters'
                          : null,
                    ),
                    AnimatedSize(
                      duration: 300.ms,
                      curve: Curves.easeOutCubic,
                      child: _signUp
                          ? Column(
                              children: [
                                const SizedBox(height: 14),
                                DropdownButtonFormField<String>(
                                  value: _cityId,
                                  decoration: InputDecoration(
                                      labelText: l.chooseCity,
                                      prefixIcon: const Icon(Icons.location_city_outlined)),
                                  items: [
                                    for (final c in cities)
                                      DropdownMenuItem(value: c.id, child: Text(c.name)),
                                  ],
                                  onChanged: (v) => setState(() {
                                    _cityId = v;
                                    _uniId = null;
                                  }),
                                ),
                                const SizedBox(height: 14),
                                DropdownButtonFormField<String>(
                                  value: _uniId,
                                  isExpanded: true,
                                  decoration: InputDecoration(
                                      labelText: l.chooseUniversity,
                                      prefixIcon: const Icon(Icons.school_outlined)),
                                  items: [
                                    for (final u in unis)
                                      DropdownMenuItem(value: u.id, child: Text(u.name, overflow: TextOverflow.ellipsis)),
                                  ],
                                  onChanged: _cityId == null
                                      ? null
                                      : (v) => setState(() => _uniId = v),
                                ),
                              ],
                            )
                          : const SizedBox(width: double.infinity),
                    ),
                    if (!_signUp)
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: TextButton(
                            onPressed: fbReady ? _forgot : null,
                            child: Text(l.forgotPassword)),
                      ),
                    AnimatedSize(
                      duration: 250.ms,
                      child: _error == null
                          ? const SizedBox(width: double.infinity)
                          : Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(_error!,
                                  style: TextStyle(color: Theme.of(context).colorScheme.error)),
                            ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: _busy || !fbReady ? null : _submit,
                      child: _busy
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2.5, color: AppColors.white))
                          : Text(_signUp ? l.signUp : l.login),
                    ),
                    const SizedBox(height: 6),
                    TextButton(
                      onPressed: _busy ? null : _toggle,
                      child: Text(_signUp ? l.haveAccount : l.noAccount),
                    ),
                    const SizedBox(height: 4),
                    OutlinedButton(
                        onPressed: _busy ? null : _guest,
                        child: Text(l.continueGuest)),
                  ].animate(interval: 60.ms).fadeIn(duration: 350.ms).slideY(begin: 0.06, end: 0),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
