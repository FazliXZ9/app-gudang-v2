import 'package:mobile_gudang_v2/models/product_model.dart'; // Import Product model

class Transaction {
  final Product product; // Ganti dari productName menjadi objek Product
  final int quantity;
  final String type;
  final DateTime date;
  final String user;
  final String? notes;

  Transaction({
    required this.product,
    required this.quantity,
    required this.type,
    required this.date,
    required this.user,
    this.notes,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      // Buat objek Product dari data 'product' yang bersarang di JSON
      product: Product.fromJson(json['product']),
      quantity: json['quantity'],
      type: json['type'],
      date: DateTime.parse(json['created_at']), // Gunakan created_at dari Laravel
      user: json['user'] ?? 'System', // Beri nilai default jika user null
      notes: json['notes'],
    );
  }
}