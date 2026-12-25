import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Authentification Firebase : e-mail / mot de passe et Google Sign-In.
class AuthService {
  AuthService({FirebaseAuth? auth, GoogleSignIn? googleSignIn})
    : _auth = auth ?? FirebaseAuth.instance,
      _google = googleSignIn ?? GoogleSignIn.instance;

  final FirebaseAuth _auth;
  final GoogleSignIn _google;
  Future<void>? _googleInit;

  Stream<User?> authStateChanges() => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<User> signInWithEmail(String email, String password) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    return credential.user!;
  }

  Future<User> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user!;
    await user.updateDisplayName(name.trim());
    try {
      await user.sendEmailVerification();
    } on FirebaseAuthException {
      // L'envoi peut échouer (quota) sans bloquer l'inscription.
    }
    await user.reload();
    return _auth.currentUser ?? user;
  }

  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email.trim());

  /// google_sign_in 7 : `initialize()` une seule fois, puis `authenticate()`.
  /// Sur Android, l'identifiant client « Web » est lu dans
  /// `google-services.json` (ressource `default_web_client_id`).
  Future<void> _ensureGoogleInitialized() =>
      _googleInit ??= _google.initialize();

  Future<User> signInWithGoogle() async {
    await _ensureGoogleInitialized();
    final account = await _google.authenticate(scopeHint: const ['email']);
    final idToken = account.authentication.idToken;
    if (idToken == null) {
      throw const GoogleSignInException(
        code: GoogleSignInExceptionCode.providerConfigurationError,
        description: 'Google did not return an ID token',
      );
    }
    final credential = GoogleAuthProvider.credential(idToken: idToken);
    final result = await _auth.signInWithCredential(credential);
    return result.user!;
  }

  Future<void> signOut() async {
    if (_googleInit != null) {
      try {
        await _google.signOut();
      } catch (_) {
        // Déconnexion Google best-effort : Firebase reste la référence.
      }
    }
    await _auth.signOut();
  }
}
