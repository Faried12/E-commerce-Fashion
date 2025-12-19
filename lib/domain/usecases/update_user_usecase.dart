import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class UpdateUserUseCase {
  final AuthRepository _repository;
  const UpdateUserUseCase(this._repository);

  Future<void> call(User user) {
    return _repository.updateUser(user);
  }
}

