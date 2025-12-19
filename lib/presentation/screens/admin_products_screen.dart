import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/utils/local_image_helper.dart';
import '../../domain/entities/product.dart';
import '../controllers/product_provider.dart';
import '../widgets/navbar.dart';
import '../widgets/product_image.dart';

class AdminProductsScreen extends StatefulWidget {
  const AdminProductsScreen({super.key});

  @override
  State<AdminProductsScreen> createState() => _AdminProductsScreenState();
}

class _AdminProductsScreenState extends State<AdminProductsScreen> {
  final NumberFormat currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );
  final TextEditingController _searchController = TextEditingController();
  String _stockFilter = 'all';
  bool _isBulkActionLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ProductProvider>(context, listen: false).loadProducts();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const Navbar(title: 'Kelola Produk', showCart: false),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showProductForm(context),
        backgroundColor: Colors.purple.shade700,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Produk'),
      ),
      body: Consumer<ProductProvider>(
        builder: (context, productProvider, _) {
          if (productProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final allProducts = productProvider.allProducts;
          final filteredProducts = allProducts.where((product) {
            final query = _searchController.text.trim().toLowerCase();
            final matchesSearch = query.isEmpty
                ? true
                : product.name.toLowerCase().contains(query) ||
                    product.category.toLowerCase().contains(query);
            final matchesFilter = _passesStockFilter(product);
            return matchesSearch && matchesFilter;
          }).toList();

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildStats(productProvider),
                const SizedBox(height: 16),
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Cari nama atau kategori produk',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              setState(() {
                                _searchController.clear();
                              });
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 12),
                _buildFilterChips(),
                const SizedBox(height: 12),
                _buildBulkActions(productProvider),
                const SizedBox(height: 16),
                Expanded(
                  child: filteredProducts.isEmpty
                      ? const Center(child: Text('Tidak ada produk'))
                      : ListView.builder(
                          itemCount: filteredProducts.length,
                          itemBuilder: (context, index) {
                            final product = filteredProducts[index];
                            return _ProductAdminTile(
                              product: product,
                              currencyFormat: currencyFormat,
                              onEditProduct: () => _showProductForm(
                                context,
                                existing: product,
                              ),
                              onEditStock: () =>
                                  _showEditStockDialog(context, product),
                              onDelete: () => _confirmDelete(product),
                              onDuplicate: () => _handleDuplicate(product),
                            );
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStats(ProductProvider provider) {
    final total = provider.allProducts.length;
    final lowStock = provider.lowStockProducts.length;
    final favorites = provider.favoriteProducts.length;

    Widget buildCard(
      String label,
      int value,
      Color color,
      IconData icon,
    ) {
      return Expanded(
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: color.withAlpha((0.15 * 255).round()),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color),
              const SizedBox(height: 12),
              Text(
                '$value',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              Text(
                label,
                style: TextStyle(color: color),
              ),
            ],
          ),
        ),
      );
    }

    return Row(
      children: [
        buildCard('Total Produk', total, Colors.purple.shade700, Icons.inventory),
        const SizedBox(width: 12),
        buildCard(
          'Stok Menipis',
          lowStock,
          Colors.orange.shade700,
          Icons.warning_amber,
        ),
        const SizedBox(width: 12),
        buildCard(
          'Difavoritkan',
          favorites,
          Colors.pink.shade600,
          Icons.favorite,
        ),
      ],
    );
  }

  Widget _buildFilterChips() {
    final filters = [
      ('all', 'Semua'),
      ('low', 'Stok < 10'),
      ('out', 'Habis'),
    ];
    return Align(
      alignment: Alignment.centerLeft,
      child: Wrap(
        spacing: 12,
        children: filters
            .map(
              (filter) => ChoiceChip(
                label: Text(filter.$2),
                selected: _stockFilter == filter.$1,
                onSelected: (_) {
                  setState(() {
                    _stockFilter = filter.$1;
                  });
                },
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _buildBulkActions(ProductProvider provider) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: provider.lowStockProducts.isEmpty
                ? null
                : () => _handleRestockLowStock(provider),
            icon: _isBulkActionLoading
                ? const SizedBox(
                    height: 16,
                    width: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh),
            label: const Text('Restok Otomatis'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => setState(() {
              _stockFilter = 'all';
              _searchController.clear();
            }),
            icon: const Icon(Icons.filter_alt_off),
            label: const Text('Reset Filter'),
          ),
        ),
      ],
    );
  }

  bool _passesStockFilter(Product product) {
    switch (_stockFilter) {
      case 'low':
        return product.stock > 0 && product.stock <= 10;
      case 'out':
        return product.stock == 0;
      default:
        return true;
    }
  }

  void _showEditStockDialog(BuildContext context, Product product) {
    final stockController = TextEditingController(text: product.stock.toString());

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Edit Stok: ${product.name}'),
        content: TextField(
          controller: stockController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Jumlah Stok',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              final newStock = int.tryParse(stockController.text);
              if (newStock == null || newStock < 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Masukkan jumlah stok yang valid'),
                    backgroundColor: Colors.orange,
                  ),
                );
                return;
              }

                final productProvider =
                    Provider.of<ProductProvider>(context, listen: false);
                final success = await productProvider.updateProductStock(
                  product.id,
                  newStock,
                );

                if (context.mounted) {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        success
                            ? 'Stok berhasil diperbarui'
                            : 'Gagal memperbarui stok',
                      ),
                    backgroundColor: success ? Colors.green : Colors.red,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.purple.shade700,
              foregroundColor: Colors.white,
            ),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  Future<void> _handleRestockLowStock(ProductProvider provider) async {
    setState(() {
      _isBulkActionLoading = true;
    });
    final affected = await provider.restockLowInventory();
    if (!mounted) return;
    setState(() {
      _isBulkActionLoading = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          affected > 0
              ? '$affected produk berhasil direstok'
              : 'Tidak ada produk yang direstok',
        ),
      ),
    );
  }

  Future<void> _handleDuplicate(Product product) async {
    final provider = Provider.of<ProductProvider>(context, listen: false);
    final duplicated = await provider.duplicateProduct(product);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          duplicated != null
              ? '${product.name} berhasil diduplikasi'
              : 'Gagal menduplikasi produk',
        ),
      ),
    );
  }

  Future<void> _showProductForm(
    BuildContext context, {
    Product? existing,
  }) async {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: existing?.name ?? '');
    final priceController = TextEditingController(
      text: existing != null ? existing.price.toInt().toString() : '',
    );
    final stockController = TextEditingController(
      text: existing != null ? existing.stock.toString() : '',
    );
    final categoryController =
        TextEditingController(text: existing?.category ?? '');
    final imageController =
        TextEditingController(text: existing?.imageUrl ?? '');
    final descriptionController =
        TextEditingController(text: existing?.description ?? '');
    String imagePath = existing?.imageUrl ?? '';

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 24,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: StatefulBuilder(
            builder: (context, setModalState) {
              Future<void> pickImage() async {
                final path = await LocalImageHelper.pickImageFromGallery();
                if (path != null) {
                  setModalState(() {
                    imagePath = path;
                    imageController.text = path;
                  });
                }
              }

              return SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        existing == null ? 'Tambah Produk' : 'Edit Produk',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      GestureDetector(
                        onTap: pickImage,
                        child: Container(
                          height: 180,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: imagePath.isEmpty
                              ? Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.add_photo_alternate,
                                      color: Colors.purple.shade400,
                                      size: 40,
                                    ),
                                    const SizedBox(height: 8),
                                    const Text('Tambahkan foto dari perangkat'),
                                  ],
                                )
                              : ProductImage(
                                  imageUrl: imagePath,
                                  borderRadius: BorderRadius.circular(16),
                                  fit: BoxFit.cover,
                                ),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: pickImage,
                        icon: const Icon(Icons.photo_library),
                        label: const Text('Pilih Foto dari Perangkat'),
                      ),
                      const SizedBox(height: 8),
                      _buildTextField(
                        controller: nameController,
                        label: 'Nama Produk',
                        validator: _requiredValidator,
                      ),
                      const SizedBox(height: 12),
                      _buildTextField(
                        controller: priceController,
                        label: 'Harga',
                        keyboardType: TextInputType.number,
                        validator: _requiredValidator,
                      ),
                      const SizedBox(height: 12),
                      _buildTextField(
                        controller: stockController,
                        label: 'Stok',
                        keyboardType: TextInputType.number,
                        validator: _requiredValidator,
                      ),
                      const SizedBox(height: 12),
                      _buildTextField(
                        controller: categoryController,
                        label: 'Kategori',
                        validator: _requiredValidator,
                      ),
                      const SizedBox(height: 12),
                      _buildTextField(
                        controller: imageController,
                        label: 'URL / Path Gambar',
                      ),
                      const SizedBox(height: 12),
                      _buildTextField(
                        controller: descriptionController,
                        label: 'Deskripsi',
                        maxLines: 3,
                        validator: _requiredValidator,
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () async {
                            if (!formKey.currentState!.validate()) return;
                            final productProvider =
                                Provider.of<ProductProvider>(
                              context,
                              listen: false,
                            );
                            final product = Product(
                              id: existing?.id ?? '',
                              name: nameController.text.trim(),
                              description: descriptionController.text.trim(),
                              price:
                                  double.tryParse(priceController.text.trim()) ??
                                      (existing?.price ?? 0),
                              stock: int.tryParse(stockController.text.trim()) ??
                                  (existing?.stock ?? 0),
                              imageUrl: imageController.text.trim(),
                              category: categoryController.text.trim(),
                            );
                            final success = existing == null
                                ? await productProvider.createProduct(product)
                                : await productProvider.updateProduct(product);

                            if (context.mounted) {
                              Navigator.of(context).pop();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    success
                                        ? 'Produk berhasil disimpan'
                                        : 'Gagal menyimpan produk',
                                  ),
                                  backgroundColor:
                                      success ? Colors.green : Colors.red,
                                ),
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.purple.shade700,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: Text(existing == null ? 'Simpan' : 'Perbarui'),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  String? _requiredValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Field ini wajib diisi';
    }
    return null;
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  void _confirmDelete(Product product) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Produk'),
        content: Text('Anda yakin ingin menghapus ${product.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              final provider =
                  Provider.of<ProductProvider>(context, listen: false);
              final success = await provider.deleteProduct(product.id);
              if (context.mounted) {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      success
                          ? 'Produk dihapus'
                          : 'Gagal menghapus produk',
                    ),
                    backgroundColor: success ? Colors.green : Colors.red,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }
}

class _ProductAdminTile extends StatelessWidget {
  const _ProductAdminTile({
    required this.product,
    required this.currencyFormat,
    required this.onEditProduct,
    required this.onEditStock,
    required this.onDelete,
    required this.onDuplicate,
  });

  final Product product;
  final NumberFormat currencyFormat;
  final VoidCallback onEditProduct;
  final VoidCallback onEditStock;
  final VoidCallback onDelete;
  final VoidCallback onDuplicate;

  @override
  Widget build(BuildContext context) {
    final isLowStock = product.stock <= 10;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            SizedBox(
              width: 70,
              height: 70,
              child: ProductImage(
                imageUrl: product.imageUrl,
                borderRadius: BorderRadius.circular(12),
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    currencyFormat.format(product.price),
                    style: TextStyle(
                      color: Colors.purple.shade700,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Chip(
                        label: Text(product.category),
                        backgroundColor: Colors.purple.shade50,
                      ),
                      const SizedBox(width: 8),
                      Chip(
                        label: Text('Stok ${product.stock}'),
                        backgroundColor: isLowStock
                            ? Colors.orange.shade100
                            : Colors.green.shade50,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Column(
              children: [
                IconButton(
                  tooltip: 'Edit Produk',
                  icon: const Icon(Icons.edit),
                  onPressed: onEditProduct,
                ),
                IconButton(
                  tooltip: 'Edit Stok',
                  icon: const Icon(Icons.inventory_2_outlined),
                  onPressed: onEditStock,
                ),
                IconButton(
                  tooltip: 'Duplikasi',
                  icon: const Icon(Icons.copy),
                  onPressed: onDuplicate,
                ),
                IconButton(
                  tooltip: 'Hapus Produk',
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: onDelete,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
