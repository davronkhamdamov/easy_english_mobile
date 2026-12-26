import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

abstract class FirebaseAuthDataSource {
  Future<UserCredential?> signInWithGoogle();
  Future<UserCredential?> signInWithApple();
  Future<void> revokeAppleAuthorization();
  Future<void> signOut();
  User? get currentUser;
}

class FirebaseAuthDataSourceImpl implements FirebaseAuthDataSource {
  FirebaseAuth get _auth => FirebaseAuth.instance;
  static final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  static Future<void>? _googleSignInInitialization;

  static Future<void> _initializeGoogleSignIn() =>
      _googleSignInInitialization ??= _googleSignIn.initialize();

  @override
  Future<UserCredential?> signInWithGoogle() async {
    debugPrint('[Google sign-in] Requesting Google credentials.');
    try {
      await _initializeGoogleSignIn();
      final googleUser = await _googleSignIn.authenticate();
      final credential = GoogleAuthProvider.credential(
        idToken: googleUser.authentication.idToken,
      );
      debugPrint(
        '[Google sign-in] Exchanging Google credentials with Firebase.',
      );
      return await _auth.signInWithCredential(credential);
    } on GoogleSignInException catch (error) {
      // Android can report an OAuth configuration failure as a cancellation.
      debugPrint('[Google sign-in] Google SDK returned ${error.code.name}.');
      if (error.code == GoogleSignInExceptionCode.canceled ||
          error.code == GoogleSignInExceptionCode.interrupted ||
          error.code == GoogleSignInExceptionCode.uiUnavailable) {
        return null;
      }
      rethrow;
    } on FirebaseAuthException catch (error) {
      debugPrint('[Google sign-in] Firebase Auth returned ${error.code}.');
      rethrow;
    }
  }

  @override
  Future<UserCredential?> signInWithApple() async {
    try {
      return await _auth.signInWithProvider(
        AppleAuthProvider()
          ..addScope('email')
          ..addScope('name'),
      );
    } on FirebaseAuthException catch (error) {
      if (error.code == 'canceled') return null;
      rethrow;
    }
  }

  @override
  Future<void> revokeAppleAuthorization() async {
    final user = _auth.currentUser;
    if (user == null ||
        !user.providerData.any(
          (provider) => provider.providerId == 'apple.com',
        )) {
      return;
    }

    var step = 'reauthentication';
    try {
      final credential = await user.reauthenticateWithProvider(
        AppleAuthProvider(),
      );
      final code = credential.additionalUserInfo?.authorizationCode;
      if (code == null || code.isEmpty) {
        debugPrint('[Account deletion] Apple authorization code was missing.');
        throw StateError('Apple did not return an authorization code.');
      }
      step = 'token revocation';
      await _auth.revokeTokenWithAuthorizationCode(code);
    } on FirebaseAuthException catch (error) {
      debugPrint('[Account deletion] Apple $step failed: ${error.code}.');
      rethrow;
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _initializeGoogleSignIn();
      await _googleSignIn.signOut();
    } finally {
      // A provider failure must not leave the Firebase session active.
      await _auth.signOut();
    }
  }

  @override
  User? get currentUser => _auth.currentUser;
}
