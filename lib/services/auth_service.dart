import '../models/user_model.dart';

abstract class AuthService {
  Future<UserModel?> signInWithEmail(String email, String password);
  Future<UserModel?> signUpWithEmail(String email, String password, String name);
  Future<UserModel?> signInWithGoogle();
  Future<UserModel?> signInWithApple();
  Future<void> signOut();
  Future<UserModel?> getCurrentUser();
  Future<void> updateUserProfile(UserModel user);
  Future<void> deleteAccount();
  Stream<UserModel?> get authStateChanges;
}
