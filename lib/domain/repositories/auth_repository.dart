import '../entities/user.dart';

abstract class AuthRepository {
  Future<User?> login({required String email, required String password});
  Future<void> logout();
  Future<User?> getCurrentUser();
  Future<bool> isLoggedIn();
  Future<List<User>> getAllUsers();
  Future<void> updateUser(User user);
  Future<User> register({
    required String name,
    required String email,
    required String password,
    String? phone,
    String? address,
  });
}

