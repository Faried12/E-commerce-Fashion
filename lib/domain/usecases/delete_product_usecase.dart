import '../repositories/product_repository.dart';

class DeleteProductUseCase {
  final ProductRepository _repository;
  const DeleteProductUseCase(this._repository);

  Future<bool> call(String productId) {
    return _repository.deleteProduct(productId);
  }
}


