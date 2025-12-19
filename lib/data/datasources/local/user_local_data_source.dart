import '../../../core/database/app_database.dart';
import '../../../domain/entities/user.dart';

class UserLocalDataSource {
  UserLocalDataSource({AppDatabase? database}) : _database = database ?? AppDatabase();

  final AppDatabase _database;

  Future<User?> getUserByEmail(String email) {
    return _database.getUserByEmail(email);
  }

  Future<List<User>> getAllUsers() {
    return _database.getAllUsers();
  }

  Future<int> updateUser(User user) {
    return _database.updateUser(user);
  }

  Future<User> createUser(User user) {
    return _database.insertUser(user);
  }
}

