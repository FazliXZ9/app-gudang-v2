import 'package:flutter/material.dart';
// import '../models/product_model.dart'; // Sesuaikan path jika berbeda

class LowStockAlertCard extends StatelessWidget {
  final Product product;
  // Anda bisa menambahkan callback seperti ini untuk aksi cepat
  final VoidCallback? onRestock; 

  const LowStockAlertCard({
    super.key,
    required this.product,
    this.onRestock,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2.0,
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      shape: RoundedRectangleBorder(
        side: BorderSide(color: Colors.amber.shade400, width: 1.5),
        borderRadius: BorderRadius.circular(10.0),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            // --- Ikon Peringatan ---
            Icon(Icons.warning_amber_rounded, color: Colors.amber.shade700, size: 40),
            const SizedBox(width: 16),
            
            // --- Info Produk & Stok ---
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Stok tersisa: ${product.stock} ${product.unit}',
                    style: TextStyle(
                      color: Colors.red.shade700,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                   Text(
                    '(Batas minimum: 10)', // Ganti dengan product.minimumStock nanti
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),

            // --- Tombol Aksi (Opsional) ---
            if (onRestock != null)
              TextButton(
                onPressed: onRestock,
                child: const Text('Restock'),
              ),
          ],
        ),
      ),
    );
  }
}

// NOTE: Pastikan class Product ini ada di proyek Anda
// (di file lib/models/product_model.dart)
class Product {
  final String id;
  final String productCode;
  final String name;
  final String description;
  final String unit;
  final String category;
  final double price;
  final String rackLocation;
  int stock;

  Product({
    required this.id,
    required this.productCode,
    required this.name,
    required this.description,
    required this.unit,
    required this.category,
    required this.price,
    required this.rackLocation,
    required this.stock,
  });
}