import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class GetAllUsersUseCase {
  final AuthRepository _repository;
  const GetAllUsersUseCase(this._repository);

  Future<List<User>> call() {
    return _repository.getAllUsers();
  }
}

