import 'dart:convert';
import 'package:http/http.dart' as http;
// Ganti 'mobile_gudang_v2' dengan nama folder proyek Anda
import 'package:mobile_gudang_v2/models/product_model.dart';
import 'package:mobile_gudang_v2/models/transaction_model.dart';
import 'package:mobile_gudang_v2/models/dashboard_data_model.dart';
import 'package:mobile_gudang_v2/models/chart_data_model.dart';

class ApiService {
  final String _baseUrl = "http://10.0.2.2:8000/api/";
        String getBaseUrl() => _baseUrl;

  Future<List<Product>> fetchProducts() async {
    try {
      final response = await http.get(Uri.parse('${_baseUrl}products'));
      if (response.statusCode == 200) {
        List<dynamic> body = jsonDecode(response.body);
        return body.map((dynamic item) => Product.fromJson(item)).toList();
      } else {
        throw Exception('Gagal memuat produk dari API (Status Code: ${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Terjadi kesalahan: $e');
    }
  }

  Future<Product> fetchProductDetail(int id) async {
    try {
      final response = await http.get(Uri.parse('${_baseUrl}products/$id'));
      if (response.statusCode == 200) {
        return Product.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Gagal memuat detail produk');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  Future<Product?> searchProductByCode(String code) async {
    try {
      final response = await http.get(Uri.parse('${_baseUrl}products/search/$code'));
      if (response.statusCode == 200) {
        return Product.fromJson(jsonDecode(response.body));
      } else if (response.statusCode == 404) {
        return null;
      } else {
        throw Exception('Gagal mencari produk');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  Future<List<Transaction>> fetchTransactions() async {
    try {
      final response = await http.get(Uri.parse('${_baseUrl}transactions'));
      if (response.statusCode == 200) {
        List<dynamic> body = jsonDecode(response.body);
        return body.map((dynamic item) => Transaction.fromJson(item)).toList();
      } else {
        throw Exception('Gagal memuat riwayat transaksi');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  Future<bool> createTransaction({
    required int productId,
    required String type,
    required int quantity,
    String? sourceDestination,
    String? notes,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('${_baseUrl}transactions'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Accept': 'application/json',
        },
        body: jsonEncode(<String, dynamic>{
          'product_id': productId,
          'type': type,
          'quantity': quantity,
          'source_destination': sourceDestination,
          'notes': notes,
        }),
      );
      if (response.statusCode == 201) {
        return true;
      } else {
        print('Gagal menyimpan transaksi: ${response.body}');
        return false;
      }
    } catch (e) {
      print('Error saat membuat transaksi: $e');
      return false;
    }
  }

  Future<DashboardData> fetchDashboardData() async {
    try {
      final response = await http.get(Uri.parse('${_baseUrl}dashboard'));
      if (response.statusCode == 200) {
        return DashboardData.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Gagal memuat data dashboard');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  Future<List<ChartDataPoint>> fetchChartData(int productId) async {
    try {
      final response = await http.get(Uri.parse('${_baseUrl}products/$productId/chart-data'));
      if (response.statusCode == 200) {
        List<dynamic> body = jsonDecode(response.body);
        return body.map((dynamic item) => ChartDataPoint.fromJson(item)).toList();
      } else {
        throw Exception('Gagal memuat data chart');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  Future<List<dynamic>> fetchReportPreview({
    required String type,
    required String startDate,
    required String endDate,
  }) async {
    try {
      final uri = Uri.parse('${_baseUrl}reports').replace(queryParameters: {
        'type': type,
        'start_date': startDate,
        'end_date': endDate,
      });

      final response = await http.get(uri);

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as List<dynamic>;
      } else {
        throw Exception('Gagal memuat pratinjau laporan');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }
}