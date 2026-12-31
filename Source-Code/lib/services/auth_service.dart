import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../utils/input_validators.dart';

/// Firebase Authentication service supporting registration, login, logout,
/// password reset, email verification, and anonymous guest access with
/// safe offline/uninitialized guards.
class AuthService {
  AuthService._();

  static final AuthService instance = AuthService._();

  bool get isFirebaseReady => Firebase.apps.isNotEmpty;

  FirebaseAuth get _auth {
    if (!isFirebaseReady) {
      throw FirebaseAuthException(
        code: 'firebase-not-configured',
        message:
            'Firebase is not configured yet. Continue as Guest or configure Firebase credentials.',
      );
    }
    return FirebaseAuth.instance;
  }

  User? get currentUser =>
      isFirebaseReady ? FirebaseAuth.instance.currentUser : null;

  Stream<User?> get authStateChanges => isFirebaseReady
      ? FirebaseAuth.instance.authStateChanges()
      : Stream<User?>.value(null);

  bool get isGuest => currentUser?.isAnonymous ?? false;
  bool get isEmailVerified => currentUser?.emailVerified ?? false;

  static String? validateEmail(String? value) =>
      InputValidators.validateEmail(value);

  static String? validatePassword(String? value) =>
      InputValidators.validatePassword(value);

  Future<UserCredential> registerWithEmail({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    await credential.user?.sendEmailVerification();
    return credential;
  }

  Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) {
    return _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<UserCredential> signInAsGuest() {
    return _auth.signInAnonymously();
  }

  Future<void> sendPasswordResetEmail(String email) {
    return _auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> sendEmailVerification() async {
    await currentUser?.sendEmailVerification();
  }

  Future<void> reloadUser() async {
    await currentUser?.reload();
  }

  Future<void> signOut() async {
    if (!isFirebaseReady) return;
    await FirebaseAuth.instance.signOut();
  }
}
