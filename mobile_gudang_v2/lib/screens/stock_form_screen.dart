import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
// Ganti 'mobile_gudang_v2' dengan nama folder proyek Anda
import 'package:mobile_gudang_v2/services/api_service.dart';

enum TransactionType { stockIn, stockOut }

class StockFormScreen extends StatefulWidget {
  const StockFormScreen({super.key});

  @override
  State<StockFormScreen> createState() => _StockFormScreenState();
}

class _StockFormScreenState extends State<StockFormScreen> {
  final _formKey = GlobalKey<FormState>();
  TransactionType _transactionType = TransactionType.stockIn;
  String? _selectedProduct;
  DateTime _selectedDate = DateTime.now();

  final _quantityController = TextEditingController();
  final _sourceController = TextEditingController();
  final _notesController = TextEditingController();

  final ApiService _apiService = ApiService();
  bool _isSaving = false;

  final List<String> _products = ['Kopi Robusta 250g', 'Teh Hijau Celup', 'Indomie Goreng'];

  @override
  void dispose() {
    _quantityController.dispose();
    _sourceController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }
  
  void _submitForm() async {
    // Jalankan validasi form terlebih dahulu
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    // Konversi nama produk ke ID (solusi sementara)
    int productId = _products.indexOf(_selectedProduct!) + 1;

    // Panggil ApiService dengan semua data yang dibutuhkan
    final success = await _apiService.createTransaction(
      productId: productId,
      type: _transactionType == TransactionType.stockIn ? 'in' : 'out',
      quantity: int.parse(_quantityController.text),
      sourceDestination: _sourceController.text, // <-- PASTIKAN INI DIKIRIM
      notes: _notesController.text,
    );

    if (mounted) {
      setState(() {
        _isSaving = false;
      });

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Transaksi berhasil disimpan!'), backgroundColor: Colors.green),
        );
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal menyimpan transaksi. Cek kembali data atau stok.'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color primaryBlue = const Color(0xFF0077B6);

    return Scaffold(
      appBar: AppBar(
        title: Text(_transactionType == TransactionType.stockIn ? 'Form Penerimaan Barang' : 'Form Pengeluaran Barang'),
        backgroundColor: primaryBlue,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            SegmentedButton<TransactionType>(
              segments: const [
                ButtonSegment(value: TransactionType.stockIn, label: Text('Stok Masuk'), icon: Icon(Icons.arrow_downward)),
                ButtonSegment(value: TransactionType.stockOut, label: Text('Stok Keluar'), icon: Icon(Icons.arrow_upward)),
              ],
              selected: {_transactionType},
              onSelectionChanged: (Set<TransactionType> newSelection) {
                setState(() {
                  _transactionType = newSelection.first;
                });
              },
              style: SegmentedButton.styleFrom(
                selectedBackgroundColor: primaryBlue.withOpacity(0.2),
                selectedForegroundColor: primaryBlue,
              ),
            ),
            const SizedBox(height: 24),
            DropdownButtonFormField<String>(
              value: _selectedProduct,
              hint: const Text('Pilih Produk'),
              items: _products.map((String value) => DropdownMenuItem<String>(value: value, child: Text(value))).toList(),
              onChanged: (newValue) => setState(() => _selectedProduct = newValue),
              validator: (value) => value == null ? 'Produk harus dipilih' : null,
              decoration: const InputDecoration(labelText: 'Produk', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _quantityController,
              decoration: const InputDecoration(labelText: 'Jumlah', border: OutlineInputBorder(), suffixText: 'unit'),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: (value) {
                if (value == null || value.isEmpty) return 'Jumlah tidak boleh kosong';
                if (int.tryParse(value)! <= 0) return 'Jumlah harus lebih dari 0';
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _sourceController,
              decoration: InputDecoration(
                labelText: _transactionType == TransactionType.stockIn ? 'Sumber Barang' : 'Tujuan Barang',
                border: const OutlineInputBorder(),
              ),
              // Validasi tidak perlu karena di backend boleh null
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: () => _selectDate(context),
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Tanggal Transaksi',
                  border: OutlineInputBorder(),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(DateFormat('dd MMMM yyyy').format(_selectedDate)),
                    const Icon(Icons.calendar_today),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notesController,
              decoration: const InputDecoration(labelText: 'Catatan (Opsional)', border: OutlineInputBorder()),
              maxLines: 3,
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: _isSaving ? null : _submitForm,
              icon: _isSaving
                  ? Container(width: 24, height: 24, padding: const EdgeInsets.all(2.0), child: const CircularProgressIndicator(color: Colors.white, strokeWidth: 3))
                  : const Icon(Icons.save, color: Colors.white),
              label: Text(_isSaving ? 'Menyimpan...' : 'Simpan Transaksi', style: const TextStyle(color: Colors.white)),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryBlue,
                padding: const EdgeInsets.symmetric(vertical: 16.0),
                textStyle: const TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}