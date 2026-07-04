import '../models/user_model.dart';

abstract class IAuthRepository {
  Future<UserModel?> getCurrentUser(); //
  Future<UserModel?> signInWithGoogle();
  Future<UserModel?> signInWithApple();
  Future<UserModel?> signInWithEmail(String email, String password);
  Future<void> signOut();
  Stream<UserModel?> get authStateChanges;
}
