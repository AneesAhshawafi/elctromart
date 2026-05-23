// ignore_for_file: avoid_print

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

// ── Auth Result ────────────────────────────────────────────────────────────────

/// Typed return value for every AuthService method.
/// Screens pattern-match on this to decide what to display.
sealed class AuthResult {
  const AuthResult();
}

/// Operation completed successfully.
class AuthSuccess extends AuthResult {
  const AuthSuccess();
}

/// Operation failed with a human-readable [message].
class AuthError extends AuthResult {
  final String message;
  const AuthError(this.message);
}

// ── Service ────────────────────────────────────────────────────────────────────

/// Wraps [FirebaseAuth] and [GoogleSignIn] into clean, UI-friendly methods.
///
/// Extends [ChangeNotifier] so widgets can listen to auth state changes
/// if needed, though the primary routing is done via [authStateChanges].
class AuthService extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  AuthService() {
    _auth.authStateChanges().listen((_) {
      notifyListeners();
    });
  }

  // ── Convenience getters ─────────────────────────────────────────────────────

  User? get currentUser => _auth.currentUser;

  /// Stream used by [main.dart] to rebuild the widget tree on auth changes.
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // ── Email / Password Registration ───────────────────────────────────────────

  /// Creates a new account, then automatically sends a verification email.
  ///
  /// Returns [AuthSuccess] on success — the caller should navigate to
  /// [VerifyEmailScreen]. Returns [AuthError] with a friendly message on failure.
  Future<AuthResult> registerWithEmailPassword({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      // Save the display name immediately after account creation.
      await credential.user?.updateDisplayName(name.trim());

      // Automatically send the verification email right after sign-up.
      await credential.user?.sendEmailVerification();

      print('[AuthService] Registered & verification email sent to $email');
      return const AuthSuccess();
    } on FirebaseAuthException catch (e) {
      return AuthError(_friendlyMessage(e.code));
    } catch (e) {
      return AuthError('An unexpected error occurred. Please try again.');
    }
  }

  // ── Email / Password Login ──────────────────────────────────────────────────

  /// Signs in with email + password.
  ///
  /// Returns [AuthSuccess] on success. The caller checks [currentUser!.emailVerified]
  /// to decide whether to push to [MainScreen] or [VerifyEmailScreen].
  Future<AuthResult> loginWithEmailPassword({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      print('[AuthService] Signed in: ${_auth.currentUser?.email}');
      return const AuthSuccess();
    } on FirebaseAuthException catch (e) {
      return AuthError(_friendlyMessage(e.code));
    } catch (e) {
      return AuthError('An unexpected error occurred. Please try again.');
    }
  }

  // ── Google Sign-In ──────────────────────────────────────────────────────────

  /// Launches the Google OAuth flow.
  ///
  /// Google accounts are inherently verified, so on success the caller
  /// navigates directly to [MainScreen] without an email verification step.
  Future<AuthResult> signInWithGoogle() async {
    try {
      if (kIsWeb) {
        // On Web, use the Firebase native popup. It relies on firebase_options
        // and doesn't require separate google_sign_in client ID config.
        final authProvider = GoogleAuthProvider();
        authProvider.setCustomParameters({'prompt': 'select_account'});
        await _auth.signInWithPopup(authProvider);
        print('[AuthService] Google Web sign-in: ${_auth.currentUser?.email}');
        return const AuthSuccess();
      } else {
        // Clear any leftover cached Google Sign-In session before starting
        try {
          await _googleSignIn.signOut();
          await _googleSignIn.disconnect();
        } catch (_) {}

        // Mobile uses the google_sign_in package to get native tokens.
        final googleUser = await _googleSignIn.signIn();
        if (googleUser == null) {
          return const AuthError('Google sign-in was cancelled.');
        }

        final googleAuth = await googleUser.authentication;
        final credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );

        await _auth.signInWithCredential(credential);
        print('[AuthService] Google Mobile sign-in: ${_auth.currentUser?.email}');
        return const AuthSuccess();
      }
    } on FirebaseAuthException catch (e) {
      return AuthError(_friendlyMessage(e.code));
    } catch (e) {
      return AuthError('Google sign-in failed. Please try again.');
    }
  }

  // ── Email Verification ──────────────────────────────────────────────────────

  /// Sends (or resends) the verification link to the current user's email.
  Future<AuthResult> sendEmailVerificationLink() async {
    try {
      await _auth.currentUser?.sendEmailVerification();
      print('[AuthService] Verification email sent.');
      return const AuthSuccess();
    } on FirebaseAuthException catch (e) {
      return AuthError(_friendlyMessage(e.code));
    } catch (e) {
      return AuthError('Could not send verification email.');
    }
  }

  /// Reloads the user profile from Firebase and returns the verified status.
  ///
  /// Must call [reload] before reading [emailVerified] — the local cached
  /// value won't update until reload is called.
  Future<bool> checkEmailVerified() async {
    try {
      await _auth.currentUser?.reload();
      return _auth.currentUser?.emailVerified ?? false;
    } catch (_) {
      return false;
    }
  }

  // ── Password Reset ──────────────────────────────────────────────────────────

  /// Sends a password-reset email to [email].
  Future<AuthResult> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      return const AuthSuccess();
    } on FirebaseAuthException catch (e) {
      return AuthError(_friendlyMessage(e.code));
    } catch (e) {
      return AuthError('Could not send reset email. Please try again.');
    }
  }

  // ── Sign Out ────────────────────────────────────────────────────────────────

  /// Signs out from both Firebase and Google (if applicable).
  Future<void> signOut() async {
    if (!kIsWeb) {
      try {
        // _googleSignIn.signOut() is only used on Mobile.
        // Calling it on Web release mode can hang the Future forever.
        await _googleSignIn.signOut();
        await _googleSignIn.disconnect();
      } catch (_) {}
    }
    
    await _auth.signOut();
    print('[AuthService] Signed out.');
  }

  // ── Private: Friendly error messages ───────────────────────────────────────

  /// Converts Firebase error codes into user-friendly strings.
  String _friendlyMessage(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'An account with this email already exists.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'network-request-failed':
        return 'Network error. Please check your connection.';
      case 'operation-not-allowed':
        return 'This sign-in method is not enabled.';
      default:
        return 'Authentication failed. Please try again.';
    }
  }
}
