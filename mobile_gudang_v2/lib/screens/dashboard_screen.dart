import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
// Ganti 'mobile_gudang_v2' dengan nama folder proyek Anda
import 'package:mobile_gudang_v2/widgets/stock_pie_chart.dart';
import 'package:mobile_gudang_v2/widgets/future_handler.dart';
import 'package:mobile_gudang_v2/services/api_service.dart';
import 'package:mobile_gudang_v2/models/dashboard_data_model.dart';
import 'package:mobile_gudang_v2/models/product_model.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Future<DashboardData> _dashboardFuture;
  final ApiService _apiService = ApiService();

  @override
  void initState() {
    super.initState();
    _refreshDashboard();
  }

  void _refreshDashboard() {
    setState(() {
      _dashboardFuture = _apiService.fetchDashboardData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureHandler<DashboardData>(
        future: _dashboardFuture,
        loadingWidget: const _DashboardShimmer(),
        builder: (context, data) {
          return _buildDashboardContent(data);
        },
      ),
    );
  }

  Widget _buildDashboardContent(DashboardData data) {
    final Color primaryBlue = const Color(0xFF0077B6);

    return RefreshIndicator(
      onRefresh: () async {
        _refreshDashboard();
      },
      child: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          Row(
            children: [
              Expanded(child: _buildSummaryCard('Total Barang', data.totalProducts.toString(), Icons.inventory_2, primaryBlue)),
              const SizedBox(width: 16),
              Expanded(child: _buildSummaryCard('Stok Menipis', data.lowStockProductsCount.toString(), Icons.warning, Colors.red.shade700)),
              const SizedBox(width: 16),
              Expanded(child: _buildSummaryCard('Transaksi Hari Ini', data.todaysTransactions.toString(), Icons.sync_alt, Colors.green.shade700)),
            ],
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Ringkasan Stok', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 150,
                    // --- PENYESUAIAN DI SINI: Kirim data dari API ke PieChart ---
                    child: StockPieChart(
                      totalProducts: data.totalProducts,
                      lowStockCount: data.lowStockProductsCount,
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text('Peringatan Stok Menipis', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          
          if (data.lowStockProducts.isEmpty)
            const Card(child: ListTile(title: Text('Semua stok dalam kondisi aman.')))
          else
            ...data.lowStockProducts.map((product) {
              return Card(
                child: ListTile(
                  leading: Icon(Icons.warning_amber_rounded, color: Colors.red.shade700),
                  title: Text(product.name),
                  subtitle: Text('Stok tersisa: ${product.stock} ${product.unit}'),
                ),
              );
            }).toList(),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(String title, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 8),
            Text(title, style: const TextStyle(fontSize: 14, color: Colors.grey)),
            Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}

class _DashboardShimmer extends StatelessWidget {
  const _DashboardShimmer();

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          Row(
            children: [
              Expanded(child: Card(child: Container(height: 120, color: Colors.white))),
              const SizedBox(width: 16),
              Expanded(child: Card(child: Container(height: 120, color: Colors.white))),
              const SizedBox(width: 16),
              Expanded(child: Card(child: Container(height: 120, color: Colors.white))),
            ],
          ),
          const SizedBox(height: 24),
          Card(child: Container(height: 220, color: Colors.white)),
          const SizedBox(height: 24),
          Card(child: Container(height: 80, color: Colors.white)),
          const SizedBox(height: 12),
          Card(child: Container(height: 80, color: Colors.white)),
        ],
      ),
    );
  }
}