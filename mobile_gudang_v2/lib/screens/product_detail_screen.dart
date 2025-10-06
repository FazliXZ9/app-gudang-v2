import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shimmer/shimmer.dart';
// Ganti 'mobile_gudang_v2' dengan nama folder proyek Anda
import 'package:mobile_gudang_v2/models/product_model.dart';
import 'package:mobile_gudang_v2/services/api_service.dart';
import 'package:mobile_gudang_v2/widgets/future_handler.dart';
import 'package:mobile_gudang_v2/widgets/weekly_stock_chart.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product initialProduct;

  const ProductDetailScreen({super.key, required this.initialProduct});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late Future<Product> _productFuture;
  final ApiService _apiService = ApiService();

  @override
  void initState() {
    super.initState();
    _productFuture = _apiService.fetchProductDetail(widget.initialProduct.id);
  }

  @override
  Widget build(BuildContext context) {
    final Color primaryBlue = const Color(0xFF0077B6);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.initialProduct.name),
        backgroundColor: primaryBlue,
      ),
      body: FutureHandler<Product>(
        future: _productFuture,
        loadingWidget: const _DetailShimmer(),
        builder: (context, product) {
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: ListView(
              children: [
                _buildDetailCard(context, product),
                const SizedBox(height: 16),
                _buildStockInfoCard(context, product),
                const SizedBox(height: 16),
                _buildMovementChartCard(context, product),
                const SizedBox(height: 16),
                _buildQrCodeCard(context, product),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildDetailCard(BuildContext context, Product product) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Detail Informasi', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const Divider(height: 20),
            _buildInfoRow('Kode Barang', product.productCode),
            _buildInfoRow('Kategori', product.category),
            _buildInfoRow('Deskripsi', product.description),
            _buildInfoRow('Satuan', product.unit),
            _buildInfoRow('Harga', 'Rp ${product.price.toStringAsFixed(0)}'),
            _buildInfoRow('Lokasi Rak', product.rackLocation ?? '-'),
          ],
        ),
      ),
    );
  }
  
  Widget _buildStockInfoCard(BuildContext context, Product product) {
     return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Informasi Stok', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const Divider(height: 20),
            Center(
              child: Column(
                children: [
                  Text('Stok Saat Ini', style: TextStyle(fontSize: 16, color: Colors.grey.shade600)),
                  Text(
                    product.stock.toString(),
                    style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: Color(0xFF0077B6)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMovementChartCard(BuildContext context, Product product) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Grafik Pergerakan (7 Hari Terakhir)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            SizedBox(
              height: 200,
              // --- PENYESUAIAN DI SINI ---
              child: WeeklyStockChart(productId: product.id),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQrCodeCard(BuildContext context, Product product) {
    final String qrData = product.productCode;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text('Kode Produk', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            QrImageView(
              data: qrData,
              version: QrVersions.auto,
              size: 200.0,
            ),
            const SizedBox(height: 16),
            Text(qrData, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              icon: const Icon(Icons.print),
              label: const Text('Cetak Label'),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Fitur cetak belum tersedia.'))
                );
              },
            )
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          const Text(':  '),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}

class _DetailShimmer extends StatelessWidget {
  const _DetailShimmer();

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          Card(child: Container(height: 250, color: Colors.white)),
          const SizedBox(height: 16),
          Card(child: Container(height: 150, color: Colors.white)),
          const SizedBox(height: 16),
          Card(child: Container(height: 250, color: Colors.white)),
          const SizedBox(height: 16),
          Card(child: Container(height: 280, color: Colors.white)),
        ],
      ),
    );
  }
}