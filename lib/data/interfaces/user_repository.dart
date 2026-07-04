import '../models/user_model.dart';

abstract class IUserRepository {
  Future<UserModel?> getUserById(String uid);
  Future<void> saveUser(UserModel user);
  Future<void> updateUserDebt(String uid, double newDebt);
  Future<void> updateUserStatus(String uid, bool isActive);
  Stream<List<UserModel>> streamAllUsers();
  Future<List<UserModel>> getAllUsers(); // For optimized dashboard loading
  Future<void> updateUserProfile(String uid, String name, String phone);
}
