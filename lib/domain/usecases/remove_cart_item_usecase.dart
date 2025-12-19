import '../entities/cart_item.dart';
import '../repositories/cart_repository.dart';

class RemoveCartItemUseCase {
  final CartRepository _repository;
  const RemoveCartItemUseCase(this._repository);

  Future<List<CartItem>> call(String cartItemId) {
    return _repository.removeFromCart(cartItemId);
  }
}

