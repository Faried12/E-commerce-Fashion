import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class RegisterUserParams {
  final String name;
  final String email;
  final String password;
  final String? phone;
  final String? address;

  const RegisterUserParams({
    required this.name,
    required this.email,
    required this.password,
    this.phone,
    this.address,
  });
}

class RegisterUserUseCase {
  final AuthRepository _repository;
  const RegisterUserUseCase(this._repository);

  Future<User> call(RegisterUserParams params) {
    return _repository.register(
      name: params.name,
      email: params.email,
      password: params.password,
      phone: params.phone,
      address: params.address,
    );
  }
}


