import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../../core/error/exceptions.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> signInWithGoogle();
  Future<UserModel?> getCurrentUser();
  Future<void> signOut();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final FirebaseAuth firebaseAuth;
  final GoogleSignIn googleSignIn;

  AuthRemoteDataSourceImpl({
    required this.firebaseAuth,
    required this.googleSignIn,
  });

  @override
  Future<UserModel> signInWithGoogle() async {
    try {
      if (kIsWeb) {
        // google_sign_in's authenticate() is not available in the browser;
        // Firebase opens the Google popup itself.
        final result = await firebaseAuth.signInWithPopup(
          GoogleAuthProvider(),
        );
        final user = result.user;
        if (user == null) {
          throw const ServerException('User data not found.');
        }
        return UserModel.fromFirebaseUser(user);
      }

      // Open the Google account selection dialog (API v7+)
      final GoogleSignInAccount googleUser = await googleSignIn.authenticate();

      // Retrieve the idToken synchronously
      final GoogleSignInAuthentication googleAuth = googleUser.authentication;

      // Create OAuth credentials for Firebase using an idToken
      final OAuthCredential credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      // Sign in to Firebase Auth
      final UserCredential userCredential = await firebaseAuth
          .signInWithCredential(credential);

      final User? user = userCredential.user;
      if (user == null) {
        throw const ServerException('User data not found.');
      }

      return UserModel.fromFirebaseUser(user);
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        throw const ServerException('SignIn canceled by user.');
      }
      throw ServerException(e.description ?? 'Google authentication failed.');
    } on FirebaseAuthException catch (e) {
      throw ServerException(e.message ?? 'Firebase authentication failed.');
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException('Failed to log in with Google: $e');
    }
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    // The first event is the restored session. In the browser currentUser is
    // still null right after start-up, so wait for it.
    final user = await firebaseAuth.authStateChanges().first;
    return user == null ? null : UserModel.fromFirebaseUser(user);
  }

  @override
  Future<void> signOut() async {
    await Future.wait([
      firebaseAuth.signOut(),
      if (!kIsWeb) googleSignIn.signOut(),
    ]);
  }
}
