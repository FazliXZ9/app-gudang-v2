import 'package:flutter/material.dart';
// Ganti 'mobile_gudang_v2' dengan nama folder proyek Anda
import 'package:mobile_gudang_v2/models/product_model.dart';
import 'package:mobile_gudang_v2/screens/product_detail_screen.dart';
import 'package:mobile_gudang_v2/screens/stock_form_screen.dart';
import 'package:mobile_gudang_v2/screens/scanner_screen.dart';
import 'package:mobile_gudang_v2/widgets/product_card_shimmer.dart';
import 'package:mobile_gudang_v2/widgets/future_handler.dart';
import 'package:mobile_gudang_v2/services/api_service.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  late Future<List<Product>> _productsFuture;
  final ApiService _apiService = ApiService();
  String _searchQuery = '';
  String? _selectedCategory;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _refreshProducts();
  }

  void _refreshProducts() {
    setState(() {
      _productsFuture = _apiService.fetchProducts();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color primaryBlue = const Color(0xFF0077B6);

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12.0, 12.0, 12.0, 6.0),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _searchQuery = value),
              decoration: InputDecoration(
                labelText: 'Cari barang (nama atau kode)',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.qr_code_scanner),
                  // --- LOGIKA SCANNER DIPERBARUI DI SINI ---
                  onPressed: () async {
                    final scannedCode = await Navigator.push<String>(
                      context,
                      MaterialPageRoute(builder: (context) => const ScannerScreen()),
                    );

                    if (scannedCode == null || scannedCode.isEmpty) return;

                    showDialog(
                      context: context,
                      barrierDismissible: false,
                      builder: (context) => const Center(child: CircularProgressIndicator()),
                    );

                    final product = await _apiService.searchProductByCode(scannedCode);

                    Navigator.pop(context); // Tutup dialog loading

                    if (mounted) {
                      if (product != null) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ProductDetailScreen(initialProduct: product),
                          ),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Produk dengan kode tersebut tidak ditemukan.'),
                            backgroundColor: Colors.orange,
                          ),
                        );
                      }
                    }
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15.0),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            child: Wrap(
              spacing: 8.0,
              children: ['Makanan', 'Minuman', 'Perawatan Diri'].map((category) {
                return ChoiceChip(
                  label: Text(category),
                  selected: _selectedCategory == category,
                  onSelected: (selected) {
                    setState(() {
                      _selectedCategory = selected ? category : null;
                    });
                  },
                  selectedColor: primaryBlue.withOpacity(0.2),
                  labelStyle: TextStyle(
                    color: _selectedCategory == category ? primaryBlue : Colors.black87,
                  ),
                );
              }).toList(),
            ),
          ),
          const Divider(),
          Expanded(
            child: FutureHandler<List<Product>>(
              future: _productsFuture,
              loadingWidget: _buildLoadingShimmer(),
              builder: (context, products) {
                final filteredProducts = products.where((product) {
                  final matchesSearch = product.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                                        product.productCode.toLowerCase().contains(_searchQuery.toLowerCase());
                  final matchesCategory = _selectedCategory == null || product.category == _selectedCategory;
                  return matchesSearch && matchesCategory;
                }).toList();

                if (filteredProducts.isEmpty && !_searchQuery.isEmpty) {
                  return const Center(child: Text('Tidak ada produk yang ditemukan.'));
                } else if (filteredProducts.isEmpty) {
                  // Tambahkan Empty State di sini nanti
                  return const Center(child: Text('Belum ada produk.'));
                }
                return _buildProductList(filteredProducts);
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push<bool>(
            context,
            MaterialPageRoute(builder: (context) => const StockFormScreen()),
          );
          if (result == true) {
            _refreshProducts();
          }
        },
        backgroundColor: primaryBlue,
        child: const Icon(Icons.add_shopping_cart, color: Colors.white),
      ),
    );
  }

  Widget _buildLoadingShimmer() {
    return ListView.builder(
      itemCount: 5,
      itemBuilder: (context, index) {
        return const ProductCardShimmer();
      },
    );
  }

  Widget _buildProductList(List<Product> products) {
    final Color primaryBlue = const Color(0xFF0077B6);
    return ListView.builder(
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        final isLowStock = product.stock < 10;
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            leading: CircleAvatar(
              backgroundColor: isLowStock ? Colors.red.shade100 : primaryBlue.withOpacity(0.2),
              child: Text(
                product.stock.toString(),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isLowStock ? Colors.red.shade800 : primaryBlue,
                ),
              ),
            ),
            title: Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(product.productCode),
            trailing: isLowStock
                ? const Icon(Icons.warning_amber_rounded, color: Colors.red)
                : const Icon(Icons.chevron_right),
            onTap: () async {
              // Tambahkan 'async' dan 'await' untuk refresh setelah kembali
              final result = await Navigator.push<bool>(
                context,
                MaterialPageRoute(
                  builder: (context) => ProductDetailScreen(initialProduct: product),
                ),
              );
              // Jika halaman detail mungkin mengubah data, kita bisa refresh di sini
              // if (result == true) { _refreshProducts(); }
            },
          ),
        );
      },
    );
  }
}