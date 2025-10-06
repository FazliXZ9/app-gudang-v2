import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
// Ganti 'mobile_gudang_v2' dengan nama folder proyek Anda
import 'package:mobile_gudang_v2/models/transaction_model.dart';
import 'package:mobile_gudang_v2/services/api_service.dart';
import 'package:mobile_gudang_v2/widgets/future_handler.dart';
import 'package:mobile_gudang_v2/widgets/history_card_shimmer.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late Future<List<Transaction>> _transactionsFuture;
  final ApiService _apiService = ApiService(); // Tambahkan ApiService

  @override
  void initState() {
    super.initState();
    // Panggil data dari API
    _transactionsFuture = _apiService.fetchTransactions();
  }

  @override
  Widget build(BuildContext context) {
    final Color primaryBlue = const Color(0xFF0077B6);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Transaksi'),
        backgroundColor: primaryBlue,
      ),
      body: FutureHandler<List<Transaction>>(
        future: _transactionsFuture,
        loadingWidget: ListView.builder(
          itemCount: 8, // Tampilkan lebih banyak shimmer
          itemBuilder: (context, index) => const HistoryCardShimmer(),
        ),
        builder: (context, transactions) {
          if (transactions.isEmpty) {
            return const Center(child: Text('Belum ada riwayat transaksi.'));
          }
          return ListView.builder(
            itemCount: transactions.length,
            itemBuilder: (context, index) {
              final transaction = transactions[index];
              final bool isStockIn = transaction.type == 'in';
              
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: CircleAvatar(
                    backgroundColor: isStockIn ? Colors.green.shade100 : Colors.red.shade100,
                    child: Icon(
                      isStockIn ? Icons.arrow_downward : Icons.arrow_upward,
                      color: isStockIn ? Colors.green.shade800 : Colors.red.shade800,
                    ),
                  ),
                  title: Text(
                    // Ambil nama dari objek product
                    transaction.product.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    // 'user' dari API bisa jadi null, beri nilai default
                    'Oleh: ${transaction.user ?? 'System'} - ${DateFormat('dd MMM yyyy').format(transaction.date)}',
                  ),
                  trailing: Text(
                    '${isStockIn ? '+' : '-'} ${transaction.quantity}',
                    style: TextStyle(
                      color: isStockIn ? Colors.green.shade800 : Colors.red.shade800,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}