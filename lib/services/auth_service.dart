import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_user.dart';

class AuthService {
  static const _rememberKey = 'remember_me';
  static const _emailKey = 'remembered_email';

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<User?> get authChanges => _auth.authStateChanges();

  Stream<AppUser?> userStream(String uid) => _db
      .collection('users')
      .doc(uid)
      .snapshots()
      .map((doc) => doc.exists ? AppUser.fromDoc(doc) : null);

  /// Called once at start-up. Firebase keeps users signed in by default, so
  /// we sign out here if "Remember me" was left unchecked.
  Future<void> applyRememberMe() async {
    final prefs = await SharedPreferences.getInstance();
    if (!(prefs.getBool(_rememberKey) ?? false)) await _auth.signOut();
  }

  Future<String> rememberedEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_emailKey) ?? '';
  }

  /// Only the email is stored on the device, never the password.
  Future<void> _saveRememberMe(bool remember, String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_rememberKey, remember);
    if (remember) {
      await prefs.setString(_emailKey, email);
    } else {
      await prefs.remove(_emailKey);
    }
  }

  Future<void> signIn({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
    await _saveRememberMe(rememberMe, email);
  }

  Future<void> signUp({
    required String name,
    required String email,
    required String phone,
    required String password,
    required DateTime birthDate,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = credential.user!;
    try {
      await _db.collection('users').doc(user.uid).set({
        'name': name,
        'email': user.email,
        'phone': phone,
        'birthDate': Timestamp.fromDate(birthDate),
        'role': 'player', // Owners are promoted from the Firebase console.
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (_) {
      // Do not leave an account without a profile behind.
      await user.delete();
      rethrow;
    }
    await _saveRememberMe(true, email);
  }

  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email);

  Future<void> signOut() => _auth.signOut();

  static String errorMessage(Object error) {
    if (error is! FirebaseAuthException) return '$error';
    return switch (error.code) {
      'invalid-credential' ||
      'user-not-found' ||
      'wrong-password' => 'Wrong email or password.',
      'email-already-in-use' => 'This email already has an account.',
      'invalid-email' => 'The email address is not valid.',
      'weak-password' => 'The password is too weak.',
      'user-disabled' => 'This account has been disabled.',
      'too-many-requests' => 'Too many attempts. Try again later.',
      'network-request-failed' => 'No internet connection.',
      'operation-not-allowed' =>
        'Enable Email/Password sign-in in the Firebase console.',
      _ => error.message ?? 'Authentication failed.',
    };
  }
}
