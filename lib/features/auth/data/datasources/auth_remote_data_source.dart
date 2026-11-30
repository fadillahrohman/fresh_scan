import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../../core/error/exceptions.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> signInWithGoogle();
  UserModel? getCurrentUser();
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
  UserModel? getCurrentUser() {
    final user = firebaseAuth.currentUser;
    return user == null ? null : UserModel.fromFirebaseUser(user);
  }

  @override
  Future<void> signOut() async {
    await Future.wait([firebaseAuth.signOut(), googleSignIn.signOut()]);
  }
}
