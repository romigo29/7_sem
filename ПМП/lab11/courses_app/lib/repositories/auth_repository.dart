import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../services/analytics_service.dart';

class AuthRepository {
  AuthRepository({
    FirebaseAuth? auth,
    GoogleSignIn? googleSignIn,
    this._analytics,
  }) : _auth = auth ?? FirebaseAuth.instance,
       _googleSignIn = googleSignIn ?? GoogleSignIn.instance;

  final FirebaseAuth _auth;
  final GoogleSignIn _googleSignIn;
  final AnalyticsService? _analytics;
  Future<void>? _googleInitialization;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<void> signIn(String email, String password) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
    _analytics?.record('login', parameters: {'method': 'password'});
  }

  Future<void> signInWithGoogle() async {
    await (_googleInitialization ??= _googleSignIn.initialize());
    if (!_googleSignIn.supportsAuthenticate()) {
      throw FirebaseAuthException(code: 'google-sign-in-unsupported');
    }
    await _googleSignIn.signOut();
    final account = await _googleSignIn.authenticate();
    final idToken = account.authentication.idToken;
    if (idToken == null || idToken.isEmpty) {
      throw FirebaseAuthException(code: 'invalid-google-token');
    }
    await _auth.signInWithCredential(
      GoogleAuthProvider.credential(idToken: idToken),
    );
    _analytics?.record('login', parameters: {'method': 'google'});
  }

  Future<void> register(String email, String password) async {
    await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    _analytics?.record('sign_up', parameters: {'method': 'password'});
  }

  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
    _analytics?.record('password_reset_requested');
  }

  Future<void> signOut() async {
    try {
      if (!kIsWeb && _googleInitialization != null) {
        await _googleInitialization;
        await _googleSignIn.signOut();
      }
    } finally {
      await _auth.signOut();
      _analytics?.record('logout');
    }
  }
}
