import '../../core/error/app_exception.dart';
import '../../core/utils/password_hasher.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/local/session_local_data_source.dart';
import '../datasources/local/user_local_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    UserLocalDataSource? userLocalDataSource,
    SessionLocalDataSource? sessionLocalDataSource,
  })  : _userLocalDataSource = userLocalDataSource ?? UserLocalDataSource(),
        _sessionLocalDataSource = sessionLocalDataSource ?? SessionLocalDataSource();

  final UserLocalDataSource _userLocalDataSource;
  final SessionLocalDataSource _sessionLocalDataSource;

  @override
  Future<User?> login({required String email, required String password}) async {
    final user = await _userLocalDataSource.getUserByEmail(email.trim());
    if (user == null) {
      return null;
    }
    final hashedInput = PasswordHasher.hash(password);
    final storedPassword = user.password;
    final isValid = storedPassword == hashedInput || storedPassword == password;
    if (!isValid) {
      return null;
    }

    User sanitizedUser = user;
    if (storedPassword == password) {
      sanitizedUser = user.copyWith(password: hashedInput);
      await _userLocalDataSource.updateUser(sanitizedUser);
    }

    final safeUser = sanitizedUser.copyWith(password: '');
    await _sessionLocalDataSource.persistUser(safeUser);
    return safeUser;
  }

  @override
  Future<void> logout() {
    return _sessionLocalDataSource.clearSession();
  }

  @override
  Future<User?> getCurrentUser() {
    return _sessionLocalDataSource.getCurrentUser();
  }

  @override
  Future<bool> isLoggedIn() {
    return _sessionLocalDataSource.isLoggedIn();
  }

  @override
  Future<List<User>> getAllUsers() {
    return _userLocalDataSource.getAllUsers();
  }

  @override
  Future<void> updateUser(User user) async {
    await _userLocalDataSource.updateUser(user);
    await _sessionLocalDataSource.persistUser(user.copyWith(password: ''));
  }

  @override
  Future<User> register({
    required String name,
    required String email,
    required String password,
    String? phone,
    String? address,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final existing = await _userLocalDataSource.getUserByEmail(normalizedEmail);
    if (existing != null) {
      throw const ValidationException('Email sudah terdaftar');
    }

    final hashedPassword = PasswordHasher.hash(password);
    final username = normalizedEmail.split('@').first;
    final newUser = User(
      id: '',
      username: username,
      name: name.trim(),
      email: normalizedEmail,
      password: hashedPassword,
      role: 'user',
      phone: phone?.trim(),
      address: address?.trim(),
    );

    final createdUser = await _userLocalDataSource.createUser(newUser);
    await _sessionLocalDataSource.persistUser(
      createdUser.copyWith(password: ''),
    );
    return createdUser;
  }
}

