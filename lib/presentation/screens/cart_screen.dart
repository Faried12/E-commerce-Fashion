import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../controllers/cart_provider.dart';
import '../widgets/navbar.dart';
import '../widgets/product_image.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final NumberFormat currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );
  final List<_ShippingOption> _shippingOptions = const [
    _ShippingOption(
      label: 'Same Day',
      fee: 20000,
      description: 'Sampai dalam 2-3 jam',
    ),
    _ShippingOption(
      label: 'Reguler',
      fee: 12000,
      description: 'Estimasi 2-3 hari kerja',
    ),
    _ShippingOption(
      label: 'Hemat',
      fee: 8000,
      description: 'Estimasi 4-5 hari kerja',
    ),
  ];
  late _ShippingOption _selectedShipping;
  final TextEditingController _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectedShipping = _shippingOptions.first;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<CartProvider>(context, listen: false).loadCart();
    });
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const Navbar(title: 'Keranjang', showCart: false),
      body: Consumer<CartProvider>(
        builder: (context, cartProvider, _) {
          if (cartProvider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (cartProvider.cartItems.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.shopping_cart_outlined,
                    size: 100,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Keranjang Anda Kosong',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pushReplacementNamed('/home');
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.purple.shade700,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Mulai Belanja'),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: cartProvider.cartItems.length,
                  itemBuilder: (context, index) {
                    final cartItem = cartProvider.cartItems[index];
                    return CartItemCard(
                      cartItem: cartItem,
                      currencyFormat: currencyFormat,
                    );
                  },
                ),
              ),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.shade300,
                      blurRadius: 4,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    _buildShippingSelector(),
                    const SizedBox(height: 16),
                    _buildNotesField(),
                    const SizedBox(height: 16),
                    _buildSummary(cartProvider.totalPrice),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              _showCheckoutDialog(
                                context,
                                cartProvider.totalPrice,
                                _selectedShipping,
                                _notesController.text.trim(),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.purple.shade700,
                              foregroundColor: Colors.white,
                              padding:
                                  const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'Checkout',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildShippingSelector() {
    return InputDecorator(
      decoration: InputDecoration(
        labelText: 'Metode Pengiriman',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<_ShippingOption>(
          value: _selectedShipping,
          isExpanded: true,
          items: _shippingOptions
              .map(
                (option) => DropdownMenuItem(
                  value: option,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(option.label),
                          Text(
                            option.description,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                      Text(currencyFormat.format(option.fee)),
                    ],
                  ),
                ),
              )
              .toList(),
          onChanged: (value) {
            if (value != null) {
              setState(() {
                _selectedShipping = value;
              });
            }
          },
        ),
      ),
    );
  }

  Widget _buildNotesField() {
    return TextField(
      controller: _notesController,
      maxLines: 2,
      decoration: InputDecoration(
        labelText: 'Catatan untuk penjual (opsional)',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  Widget _buildSummary(double subtotal) {
    final grandTotal = subtotal + _selectedShipping.fee;
    return Column(
      children: [
        _summaryRow('Subtotal', currencyFormat.format(subtotal)),
        const SizedBox(height: 4),
        _summaryRow('Ongkir (${_selectedShipping.label})',
            currencyFormat.format(_selectedShipping.fee)),
        const Divider(height: 24),
        _summaryRow(
          'Total Pembayaran',
          currencyFormat.format(grandTotal),
          isEmphasis: true,
        ),
      ],
    );
  }

  Widget _summaryRow(String label, String value, {bool isEmphasis = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontWeight: isEmphasis ? FontWeight.bold : FontWeight.w500,
            fontSize: isEmphasis ? 16 : 14,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontWeight: isEmphasis ? FontWeight.bold : FontWeight.w600,
            fontSize: isEmphasis ? 18 : 14,
            color: isEmphasis ? Colors.purple.shade700 : Colors.black87,
          ),
        ),
      ],
    );
  }

  void _showCheckoutDialog(
    BuildContext context,
    double totalPrice,
    _ShippingOption shippingOption,
    String? note,
  ) {
    final grandTotal = totalPrice + shippingOption.fee;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Checkout'),
        content: Text(
          'Subtotal: ${currencyFormat.format(totalPrice)}\n'
          'Pengiriman (${shippingOption.label}): '
          '${currencyFormat.format(shippingOption.fee)}\n'
          'Catatan: ${note?.isEmpty ?? true ? '-' : note}\n\n'
          'Total pembayaran: ${currencyFormat.format(grandTotal)}\n\n'
          'Fitur checkout belum tersedia. Ini adalah aplikasi demo.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }
}

class _ShippingOption {
  final String label;
  final double fee;
  final String description;
  const _ShippingOption({
    required this.label,
    required this.fee,
    required this.description,
  });
}

class CartItemCard extends StatelessWidget {
  final dynamic cartItem;
  final NumberFormat currencyFormat;

  const CartItemCard({
    super.key,
    required this.cartItem,
    required this.currencyFormat,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            SizedBox(
              width: 80,
              height: 80,
              child: ProductImage(
                imageUrl: cartItem.product.imageUrl,
                borderRadius: BorderRadius.circular(8),
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    cartItem.product.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    currencyFormat.format(cartItem.product.price),
                    style: TextStyle(
                      color: Colors.purple.shade700,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline),
                        iconSize: 20,
                        onPressed: () {
                          if (cartItem.quantity > 1) {
                            Provider.of<CartProvider>(context, listen: false)
                                .updateCartItemQuantity(
                              cartItem.id,
                              cartItem.quantity - 1,
                            );
                          }
                        },
                      ),
                      Text(
                        '${cartItem.quantity}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline),
                        iconSize: 20,
                        onPressed: () {
                          if (cartItem.quantity < cartItem.product.stock) {
                            Provider.of<CartProvider>(context, listen: false)
                                .updateCartItemQuantity(
                              cartItem.id,
                              cartItem.quantity + 1,
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Stok tidak mencukupi'),
                                backgroundColor: Colors.orange,
                              ),
                            );
                          }
                        },
                      ),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.delete_outline),
                        color: Colors.red,
                        onPressed: () {
                          _showDeleteDialog(context, cartItem.id);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, String cartItemId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Item'),
        content: const Text('Apakah Anda yakin ingin menghapus item ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Provider.of<CartProvider>(context, listen: false)
                  .removeFromCart(cartItemId);
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Item dihapus dari keranjang'),
                  backgroundColor: Colors.green,
                ),
              );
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







