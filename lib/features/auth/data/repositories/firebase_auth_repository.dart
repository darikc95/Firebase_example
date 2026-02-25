import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_application_32/features/auth/domain/entities/app_user.dart';
import 'package:flutter_application_32/features/auth/domain/repositories/auth_repository.dart';

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._auth);

  final FirebaseAuth _auth;

  @override
  Stream<AppUser?> authStateChanges() {
    return _auth.authStateChanges().map(_mapUser);
  }

  @override
  AppUser? get currentUser => _mapUser(_auth.currentUser);

  @override
  Future<void> signIn({required String email, required String password}) {
    return _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  @override
  Future<void> signUp({
    required String email,
    required String password,
    String? displayName,
    String? photoUrl,
  }) async {
    final credentials = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    final user = credentials.user;
    if (user == null) {
      return;
    }

    final computedName = (displayName == null || displayName.isEmpty)
        ? email.split('@').first
        : displayName;
    final computedPhotoUrl = (photoUrl == null || photoUrl.isEmpty)
        ? null
        : photoUrl;

    await user.updateDisplayName(computedName);
    await user.updatePhotoURL(computedPhotoUrl);
    await user.reload();
  }

  @override
  Future<void> signOut() {
    return _auth.signOut();
  }

  @override
  Future<void> sendPasswordResetEmail({required String email}) {
    return _auth.sendPasswordResetEmail(email: email);
  }

  @override
  Future<void> updateProfile({String? displayName, String? photoUrl}) async {
    final user = _auth.currentUser;
    if (user == null) {
      return;
    }

    await user.updateDisplayName(
      (displayName == null || displayName.isEmpty) ? null : displayName,
    );
    await user.updatePhotoURL(
      (photoUrl == null || photoUrl.isEmpty) ? null : photoUrl,
    );
    await user.reload();
  }

  AppUser? _mapUser(User? user) {
    if (user == null) {
      return null;
    }

    return AppUser(
      uid: user.uid,
      email: user.email,
      displayName: user.displayName,
      photoUrl: user.photoURL,
    );
  }
}
