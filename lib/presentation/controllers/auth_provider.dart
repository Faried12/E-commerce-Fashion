import 'package:flutter/foundation.dart';

import '../../core/error/app_exception.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/get_all_users_usecase.dart';
import '../../domain/usecases/get_current_user_usecase.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../domain/usecases/register_user_usecase.dart';
import '../../domain/usecases/update_user_usecase.dart';

class AuthProvider with ChangeNotifier {
  AuthProvider({AuthRepository? repository})
      : _repository = repository ?? AuthRepositoryImpl() {
    _loginUseCase = LoginUseCase(_repository);
    _logoutUseCase = LogoutUseCase(_repository);
    _getCurrentUserUseCase = GetCurrentUserUseCase(_repository);
    _updateUserUseCase = UpdateUserUseCase(_repository);
    _getAllUsersUseCase = GetAllUsersUseCase(_repository);
    _registerUserUseCase = RegisterUserUseCase(_repository);
  }

  final AuthRepository _repository;
  late final LoginUseCase _loginUseCase;
  late final LogoutUseCase _logoutUseCase;
  late final GetCurrentUserUseCase _getCurrentUserUseCase;
  late final UpdateUserUseCase _updateUserUseCase;
  late final GetAllUsersUseCase _getAllUsersUseCase;
  late final RegisterUserUseCase _registerUserUseCase;

  User? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _currentUser != null;
  bool get isAdmin => _currentUser?.role == 'admin';
  String? get errorMessage => _errorMessage;

  Future<void> checkAuthStatus() async {
    _setLoading(true);
    final user = await _getCurrentUserUseCase();
    _currentUser = user;
    _setLoading(false);
  }

  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _setError(null);
    try {
      final sanitizedEmail = email.trim().toLowerCase();
      final result = await _loginUseCase(
        LoginParams(email: sanitizedEmail, password: password),
      );
      _currentUser = result;
      return result != null;
    } on AppException catch (e) {
      _setError(e.message);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    _setLoading(true);
    await _logoutUseCase();
    _currentUser = null;
    _setLoading(false);
  }

  Future<void> updateUser(User user) async {
    await _updateUserUseCase(user);
    _currentUser = user;
    notifyListeners();
  }

  Future<List<User>> getAllUsers() {
    return _getAllUsersUseCase();
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    String? phone,
    String? address,
  }) async {
    _setLoading(true);
    _setError(null);
    try {
      final user = await _registerUserUseCase(
        RegisterUserParams(
          name: name,
          email: email,
          password: password,
          phone: phone,
          address: address,
        ),
      );
      _currentUser = user;
      return true;
    } on AppException catch (e) {
      _setError(e.message);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  void clearError() {
    _setError(null);
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? value) {
    _errorMessage = value;
    notifyListeners();
  }
}

