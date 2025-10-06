import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class StockPieChart extends StatelessWidget {
  // Tambahkan parameter untuk menerima data
  final int totalProducts;
  final int lowStockCount;

  const StockPieChart({
    super.key,
    required this.totalProducts,
    required this.lowStockCount,
  });

  @override
  Widget build(BuildContext context) {
    // Hindari pembagian dengan nol jika tidak ada produk
    if (totalProducts == 0) {
      return const Center(
        child: Text('Belum ada data stok.'),
      );
    }
    
    // Kalkulasi persentase secara dinamis
    final int safeStockCount = totalProducts - lowStockCount;
    final double safeStockPercentage = (safeStockCount / totalProducts) * 100;
    final double lowStockPercentage = (lowStockCount / totalProducts) * 100;
    final Color primaryBlue = const Color(0xFF0077B6);

    return PieChart(
      PieChartData(
        sectionsSpace: 4,
        centerSpaceRadius: 40,
        sections: [
          PieChartSectionData(
            color: primaryBlue,
            value: safeStockPercentage,
            title: '${safeStockPercentage.toStringAsFixed(0)}%', // Format tanpa desimal
            radius: 50,
            titleStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          PieChartSectionData(
            color: Colors.red.shade400,
            value: lowStockPercentage,
            title: '${lowStockPercentage.toStringAsFixed(0)}%',
            radius: 50,
            titleStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
          ),
        ],
      ),
    );
  }
}