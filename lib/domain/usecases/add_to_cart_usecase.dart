import '../entities/cart_item.dart';
import '../entities/product.dart';
import '../repositories/cart_repository.dart';

class AddToCartParams {
  final Product product;
  final int quantity;

  const AddToCartParams({required this.product, this.quantity = 1});
}

class AddToCartUseCase {
  final CartRepository _repository;
  const AddToCartUseCase(this._repository);

  Future<List<CartItem>> call(AddToCartParams params) {
    return _repository.addToCart(params.product, quantity: params.quantity);
  }
}

