import 'package:firebase_auth/firebase_auth.dart';
import 'package:gigtask/core/errors/failures.dart';
import 'package:gigtask/features/auth/domain/entities/app_user.dart';

/// Remote data source wrapping [FirebaseAuth] and mapping auth errors.
class AuthRemoteDataSource {
  const AuthRemoteDataSource(this._firebaseAuth);

  final FirebaseAuth _firebaseAuth;

  AppUser? get currentUser {
    final user = _firebaseAuth.currentUser;
    if (user == null) return null;
    return _mapUser(user);
  }

  Stream<AppUser?> watchAuthState() {
    return _firebaseAuth.authStateChanges().map((user) {
      if (user == null) return null;
      return _mapUser(user);
    });
  }

  Future<AppUser> login({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthFailure('Unable to sign in. Please try again.');
      }
      return _mapUser(user);
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_mapFirebaseAuthError(e.code));
    } catch (_) {
      throw const AuthFailure('An unexpected error occurred. Please try again.');
    }
  }

  Future<AppUser> register({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthFailure('Unable to create account. Please try again.');
      }
      return _mapUser(user);
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_mapFirebaseAuthError(e.code));
    } catch (_) {
      throw const AuthFailure('An unexpected error occurred. Please try again.');
    }
  }

  Future<void> logout() async {
    try {
      await _firebaseAuth.signOut();
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_mapFirebaseAuthError(e.code));
    } catch (_) {
      throw const AuthFailure('Failed to sign out. Please try again.');
    }
  }

  AppUser _mapUser(User user) {
    return AppUser(uid: user.uid, email: user.email ?? '');
  }

  static String _mapFirebaseAuthError(String code) {
    switch (code) {
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Invalid email or password';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'network-request-failed':
        return 'Network error. Check your connection and try again.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a moment and try again.';
      default:
        return 'Authentication failed. Please try again.';
    }
  }
}

