import '../../../core/database/app_database.dart';
import '../../../domain/entities/product.dart';

class ProductLocalDataSource {
  ProductLocalDataSource({AppDatabase? database})
      : _database = database ?? AppDatabase();

  final AppDatabase _database;

  Future<List<Product>> fetchAll() {
    return _database.getAllProducts();
  }

  Future<Product?> findById(String id) {
    return _database.getProductById(id);
  }

  Future<bool> updateProduct(Product product) async {
    final rows = await _database.updateProduct(product);
    return rows > 0;
  }

  Future<bool> updateProductStock(String id, int stock) async {
    final rows = await _database.updateProductStock(id, stock);
    return rows > 0;
  }

  Future<Product> createProduct(Product product) async {
    final productId =
        product.id.isNotEmpty ? product.id : 'prd-${DateTime.now().millisecondsSinceEpoch}';
    final entity = product.copyWith(id: productId);
    await _database.upsertProduct(entity);
    return entity;
  }

  Future<bool> deleteProduct(String id) async {
    final rows = await _database.deleteProduct(id);
    return rows > 0;
  }
}
