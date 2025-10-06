import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
// Ganti 'mobile_gudang_v2' dengan nama folder proyek Anda
import 'package:mobile_gudang_v2/widgets/report_preview_shimmer.dart';
import 'package:mobile_gudang_v2/services/api_service.dart';
import 'package:mobile_gudang_v2/models/product_model.dart';
import 'package:mobile_gudang_v2/models/transaction_model.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  String _selectedReportType = 'Penerimaan Barang';
  DateTime _startDate = DateTime.now().subtract(const Duration(days: 30));
  DateTime _endDate = DateTime.now();

  bool _isPreviewLoading = false;
  List<dynamic> _previewData = [];
  final ApiService _apiService = ApiService();

  Future<void> _selectDate(BuildContext context, bool isStartDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isStartDate ? _startDate : _endDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      setState(() {
        if (isStartDate) {
          _startDate = picked;
        } else {
          _endDate = picked;
        }
      });
    }
  }

  Future<void> _fetchReportPreview() async {
    setState(() {
      _isPreviewLoading = true;
      _previewData = [];
    });

    final typeMap = {
      'Penerimaan Barang': 'in',
      'Pengeluaran Barang': 'out',
      'Stok Saat Ini': 'stock',
    };
    final apiType = typeMap[_selectedReportType]!;
    final formattedStartDate = DateFormat('yyyy-MM-dd').format(_startDate);
    final formattedEndDate = DateFormat('yyyy-MM-dd').format(_endDate);

    try {
      final data = await _apiService.fetchReportPreview(
        type: apiType,
        startDate: formattedStartDate,
        endDate: formattedEndDate,
      );
      setState(() {
        _previewData = data;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isPreviewLoading = false;
        });
      }
    }
  }

  Future<void> _exportReport(String format) async {
    final typeMap = {
      'Penerimaan Barang': 'in',
      'Pengeluaran Barang': 'out',
      'Stok Saat Ini': 'stock',
    };
    final apiType = typeMap[_selectedReportType]!;
    final formattedStartDate = DateFormat('yyyy-MM-dd').format(_startDate);
    final formattedEndDate = DateFormat('yyyy-MM-dd').format(_endDate);

    // Dapatkan base URL dari ApiService
    final String baseUrl = _apiService.getBaseUrl();
    
    // Bangun URL untuk export
    final uri = Uri.parse('${baseUrl}reports').replace(queryParameters: {
      'type': apiType,
      'start_date': formattedStartDate,
      'end_date': formattedEndDate,
      'export': format,
    });

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Tidak bisa membuka URL: $uri'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color primaryBlue = const Color(0xFF0077B6);

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          Card(
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Opsi Laporan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  DropdownButtonFormField<String>(
                    value: _selectedReportType,
                    items: ['Penerimaan Barang', 'Pengeluaran Barang', 'Stok Saat Ini']
                        .map((label) => DropdownMenuItem(value: label, child: Text(label)))
                        .toList(),
                    onChanged: (value) => setState(() => _selectedReportType = value!),
                    decoration: InputDecoration(
                      labelText: 'Jenis Laporan',
                      border: const OutlineInputBorder(),
                      prefixIcon: Icon(Icons.description, color: primaryBlue),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(child: _buildDatePickerField('Dari Tanggal', _startDate, true)),
                      const SizedBox(width: 16),
                      Expanded(child: _buildDatePickerField('Sampai Tanggal', _endDate, false)),
                    ],
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _fetchReportPreview,
                    style: ElevatedButton.styleFrom(
                        backgroundColor: primaryBlue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16)),
                    child: const Text('Tampilkan Pratinjau'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text('Pratinjau Laporan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          _isPreviewLoading
              ? const ReportPreviewShimmer()
              : Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: _buildPreviewContent(),
                ),
          const SizedBox(height: 24),
          const Text('Opsi Export', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.picture_as_pdf),
                  label: const Text('PDF'),
                  onPressed: () => _exportReport('pdf'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    side: BorderSide(color: Colors.red.shade700),
                    foregroundColor: Colors.red.shade700,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.table_chart),
                  label: const Text('Excel'),
                  onPressed: () => _exportReport('excel'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    backgroundColor: Colors.green.shade700,
                    foregroundColor: Colors.white,
                    elevation: 2,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDatePickerField(String label, DateTime date, bool isStartDate) {
    final Color primaryBlue = const Color(0xFF0077B6);

    return InkWell(
      onTap: () => _selectDate(context, isStartDate),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          suffixIcon: Icon(Icons.calendar_today, color: primaryBlue),
        ),
        child: Text(DateFormat('dd/MM/yyyy').format(date)),
      ),
    );
  }

  Widget _buildPreviewContent() {
    if (_previewData.isEmpty) {
      return Container(
        height: 200,
        child: Center(
          child: Text(
            'Tekan "Tampilkan Pratinjau" untuk memuat data...',
            style: TextStyle(color: Colors.grey.shade600),
          ),
        ),
      );
    }

    if (_selectedReportType == 'Stok Saat Ini') {
      final products = _previewData.map((item) => Product.fromJson(item)).toList();
      return ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: products.length,
        itemBuilder: (context, index) {
          final product = products[index];
          return ListTile(
            title: Text(product.name),
            subtitle: Text(product.productCode),
            trailing: Text('${product.stock} ${product.unit}'),
          );
        },
      );
    } else {
      final transactions = _previewData.map((item) => Transaction.fromJson(item)).toList();
      return ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: transactions.length,
        itemBuilder: (context, index) {
          final transaction = transactions[index];
          return ListTile(
            title: Text(transaction.product.name),
            subtitle: Text(DateFormat('dd MMM yyyy').format(transaction.date)),
            trailing: Text(
              '${transaction.type == 'in' ? '+' : '-'} ${transaction.quantity}',
              style: TextStyle(
                color: transaction.type == 'in' ? Colors.green : Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
          );
        },
      );
    }
  }
}