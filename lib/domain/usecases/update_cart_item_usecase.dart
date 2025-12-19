import '../entities/cart_item.dart';
import '../repositories/cart_repository.dart';

class UpdateCartItemParams {
  final String cartItemId;
  final int quantity;

  const UpdateCartItemParams({required this.cartItemId, required this.quantity});
}

class UpdateCartItemUseCase {
  final CartRepository _repository;
  const UpdateCartItemUseCase(this._repository);

  Future<List<CartItem>> call(UpdateCartItemParams params) {
    return _repository.updateQuantity(params.cartItemId, params.quantity);
  }
}

