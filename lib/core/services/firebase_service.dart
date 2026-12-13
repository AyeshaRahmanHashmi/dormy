import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../shared/models/user_profile.dart';

/// Wraps Firebase Auth + Firestore. When Firebase is not configured
/// ([available] == false) every call degrades gracefully so the app still runs.
class FirebaseService {
  FirebaseService({required this.available});

  final bool available;

  FirebaseAuth get _auth => FirebaseAuth.instance;
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  User? get currentUser => available ? _auth.currentUser : null;
  Stream<User?> get authChanges =>
      available ? _auth.authStateChanges() : Stream<User?>.value(null);

  Future<void> signIn(String email, String password) async {
    _require();
    await _auth.signInWithEmailAndPassword(email: email.trim(), password: password);
  }

  Future<void> signUp(String name, String email, String password) async {
    _require();
    final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(), password: password);
    await cred.user?.updateDisplayName(name.trim());
  }

  Future<void> sendPasswordReset(String email) async {
    _require();
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> signOut() async {
    if (available) await _auth.signOut();
  }

  /// Deletes the Firebase account and its profile document.
  /// Throws `requires-recent-login` if the session is too old.
  Future<void> deleteAccount() async {
    final user = currentUser;
    if (user == null) return;
    try {
      await _db.collection('users').doc(user.uid).delete();
    } catch (_) {}
    await user.delete();
  }

  // ---- Profile in Firestore: users/{uid} ----
  Future<void> saveProfile(UserProfile p) async {
    final user = currentUser;
    if (user == null) return;
    await _db.collection('users').doc(user.uid).set({
      ...p.toJson(),
      'email': user.email,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<UserProfile?> fetchProfile() async {
    final user = currentUser;
    if (user == null) return null;
    final snap = await _db.collection('users').doc(user.uid).get();
    final data = snap.data();
    if (data == null || (data['cityId'] ?? '') == '') return null;
    return UserProfile.fromJson(Map<String, dynamic>.from(data));
  }

  // ---- Bug reports / complaints: reports/{auto-id} ----
  Future<void> submitReport({
    required String category,
    required String message,
  }) async {
    _require();
    final user = currentUser;
    await _db.collection('reports').add({
      'category': category,
      'message': message,
      'uid': user?.uid,
      'email': user?.email,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  void _require() {
    if (!available) {
      throw StateError('Firebase is not configured. Run `flutterfire configure`.');
    }
  }

  /// Friendly text for FirebaseAuthException codes.
  static String friendlyError(Object e) {
    if (e is FirebaseAuthException) {
      switch (e.code) {
        case 'invalid-email':
          return 'That email address does not look right.';
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          return 'Incorrect email or password.';
        case 'email-already-in-use':
          return 'An account with this email already exists. Try logging in.';
        case 'weak-password':
          return 'Password is too weak. Use at least 6 characters.';
        case 'network-request-failed':
          return 'No internet connection. Please try again.';
        case 'too-many-requests':
          return 'Too many attempts. Please wait a moment and retry.';
        case 'requires-recent-login':
          return 'For security, please log in again and retry.';
      }
      return e.message ?? 'Authentication failed.';
    }
    if (e is StateError) return e.message;
    return 'Something went wrong. Please try again.';
  }
}
