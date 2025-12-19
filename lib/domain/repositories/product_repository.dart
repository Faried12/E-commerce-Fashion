import '../entities/product.dart';

abstract class ProductRepository {
  Future<List<Product>> getProducts();
  Future<Product?> getProductById(String id);
  Future<bool> updateProduct(Product product);
  Future<bool> updateProductStock(String id, int newStock);
  Future<Product> createProduct(Product product);
  Future<bool> deleteProduct(String id);
}

