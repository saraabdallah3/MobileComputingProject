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

  Stream<AppUser?> userStream(String uid) =>
      _db.collection('users').doc(uid).snapshots().asyncExpand((doc) {
        if (doc.exists) return Stream.value(AppUser.fromDoc(doc));
        return _db
            .collection('users')
            .where('uid', isEqualTo: uid)
            .limit(1)
            .snapshots()
            .map(
              (matches) => matches.docs.isEmpty
                  ? null
                  : AppUser.fromDoc(matches.docs.first),
            );
      });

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
    String role = 'player',
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = credential.user!;
    try {
      final isOwner = role == 'owner';
      final profileRole = isOwner ? 'owner' : 'player';
      final counterField = isOwner ? 'users_owner' : 'users_user';
      final prefix = isOwner ? 'owner' : 'user';
      final users = _db.collection('users');
      await _db.runTransaction((transaction) async {
        final counterRef = _db.collection('metadata').doc('counters');
        final counterSnapshot = await transaction.get(counterRef);
        final counters = counterSnapshot.data() ?? <String, dynamic>{};
        var nextNumber = ((counters[counterField] as num?)?.toInt() ?? 0) + 1;
        var profileId = '';
        while (true) {
          profileId = '${prefix}_${nextNumber.toString().padLeft(3, '0')}';
          final existing = await transaction.get(users.doc(profileId));
          if (!existing.exists) break;
          nextNumber++;
        }
        transaction.set(counterRef, {
          counterField: nextNumber,
        }, SetOptions(merge: true));
        transaction.set(users.doc(profileId), {
          'uid': user.uid,
          'name': name,
          'email': user.email,
          'phone': phone,
          'birthDate': Timestamp.fromDate(birthDate),
          'role': profileRole,
          'createdAt': FieldValue.serverTimestamp(),
        });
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
