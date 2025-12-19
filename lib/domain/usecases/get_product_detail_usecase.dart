import '../entities/product.dart';
import '../repositories/product_repository.dart';

class GetProductDetailUseCase {
  final ProductRepository _repository;
  const GetProductDetailUseCase(this._repository);

  Future<Product?> call(String id) {
    return _repository.getProductById(id);
  }
}

