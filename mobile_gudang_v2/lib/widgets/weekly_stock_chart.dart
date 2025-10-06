import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'dart:math';
// Ganti 'mobile_gudang_v2' dengan nama folder proyek Anda
import 'package:mobile_gudang_v2/models/chart_data_model.dart';
import 'package:mobile_gudang_v2/services/api_service.dart';
import 'package:mobile_gudang_v2/widgets/future_handler.dart';

class WeeklyStockChart extends StatefulWidget {
  final int productId;
  const WeeklyStockChart({super.key, required this.productId});

  @override
  State<WeeklyStockChart> createState() => _WeeklyStockChartState();
}

class _WeeklyStockChartState extends State<WeeklyStockChart> {
  late Future<List<ChartDataPoint>> _chartDataFuture;
  final ApiService _apiService = ApiService();

  @override
  void initState() {
    super.initState();
    _chartDataFuture = _apiService.fetchChartData(widget.productId);
  }

  @override
  Widget build(BuildContext context) {
    return FutureHandler<List<ChartDataPoint>>(
      future: _chartDataFuture,
      loadingWidget: const Center(child: CircularProgressIndicator()),
      builder: (context, data) {
        if (data.isEmpty) {
          return const Center(child: Text('Belum ada pergerakan stok dalam 7 hari terakhir.'));
        }

        // --- FIX #1: HITUNG maxY SECARA DINAMIS ---
        double maxY = 0;
        for (var point in data) {
          maxY = max(maxY, max(point.stockIn, point.stockOut));
        }
        // Beri sedikit ruang di atas bar tertinggi
        maxY = (maxY * 1.2).ceilToDouble(); 
        if (maxY < 10) maxY = 10; // Nilai minimum agar chart tidak terlalu pendek

        return BarChart(
          BarChartData(
            alignment: BarChartAlignment.spaceAround,
            maxY: maxY, // Gunakan maxY dinamis
            barTouchData: BarTouchData(enabled: true),
            titlesData: FlTitlesData(
              show: true,
              bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, getTitlesWidget: getBottomTitles, reservedSize: 38)),
              leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 35)),
              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            ),
            borderData: FlBorderData(show: false),
            barGroups: _generateBarGroups(data),
            gridData: const FlGridData(show: false),
          ),
        );
      },
    );
  }

  List<BarChartGroupData> _generateBarGroups(List<ChartDataPoint> apiData) {
    List<BarChartGroupData> barGroups = [];
    // Buat map dari tanggal yang diterima API untuk akses cepat
    Map<int, ChartDataPoint> dataMap = { for (var item in apiData) item.date.day : item };

    // Loop untuk 7 hari ke belakang dari hari ini
    for (int i = 6; i >= 0; i--) {
      final date = DateTime.now().subtract(Duration(days: i));
      double stockIn = 0;
      double stockOut = 0;

      // Cek apakah ada data untuk hari ini di map
      if (dataMap.containsKey(date.day)) {
        stockIn = dataMap[date.day]!.stockIn;
        stockOut = dataMap[date.day]!.stockOut;
      }
      
      // x: 0 (7 hari lalu) -> 6 (hari ini)
      barGroups.add(makeGroupData(6 - i, stockIn, stockOut));
    }
    return barGroups;
  }
  
  BarChartGroupData makeGroupData(int x, double y1, double y2) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(toY: y1, color: Colors.green, width: 7, borderRadius: BorderRadius.zero),
        BarChartRodData(toY: y2, color: Colors.red, width: 7, borderRadius: BorderRadius.zero),
      ],
    );
  }

  Widget getBottomTitles(double value, TitleMeta meta) {
    const style = TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 14);
    String text;
    // value: 0 (7 hari lalu) -> 6 (hari ini)
    final date = DateTime.now().subtract(Duration(days: 6 - value.toInt()));
    
    // Gunakan inisial hari dari data tanggal
    switch (date.weekday) {
      case DateTime.monday: text = 'S'; break;
      case DateTime.tuesday: text = 'S'; break;
      case DateTime.wednesday: text = 'R'; break;
      case DateTime.thursday: text = 'K'; break;
      case DateTime.friday: text = 'J'; break;
      case DateTime.saturday: text = 'S'; break;
      case DateTime.sunday: text = 'M'; break;
      default: text = ''; break;
    }
    return SideTitleWidget(axisSide: meta.axisSide, child: Text(text, style: style));
  }
}