import '../entities/product.dart';
import '../repositories/product_repository.dart';

class UpdateProductUseCase {
  final ProductRepository _repository;
  const UpdateProductUseCase(this._repository);

  Future<bool> call(Product product) {
    return _repository.updateProduct(product);
  }
}

