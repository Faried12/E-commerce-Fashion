import '../entities/product.dart';
import '../repositories/product_repository.dart';

class CreateProductUseCase {
  final ProductRepository _repository;
  const CreateProductUseCase(this._repository);

  Future<Product> call(Product product) {
    return _repository.createProduct(product);
  }
}


