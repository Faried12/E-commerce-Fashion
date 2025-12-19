import '../repositories/product_repository.dart';

class UpdateProductStockUseCase {
  final ProductRepository _repository;
  const UpdateProductStockUseCase(this._repository);

  Future<bool> call(String id, int newStock) {
    return _repository.updateProductStock(id, newStock);
  }
}

