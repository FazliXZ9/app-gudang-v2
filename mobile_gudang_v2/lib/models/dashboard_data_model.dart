import 'package:mobile_gudang_v2/models/product_model.dart';

class DashboardData {
  final int totalProducts;
  final int lowStockProductsCount;
  final int todaysTransactions;
  final List<Product> lowStockProducts;

  DashboardData({
    required this.totalProducts,
    required this.lowStockProductsCount,
    required this.todaysTransactions,
    required this.lowStockProducts,
  });

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    var productList = json['low_stock_products'] as List;
    List<Product> products = productList.map((i) => Product.fromJson(i)).toList();

    return DashboardData(
      totalProducts: json['total_products'],
      lowStockProductsCount: json['low_stock_products_count'],
      todaysTransactions: json['todays_transactions'],
      lowStockProducts: products,
    );
  }
}