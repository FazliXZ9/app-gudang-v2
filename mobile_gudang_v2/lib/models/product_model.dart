class Product {
  // ID dari database biasanya integer
  final int id;
  final String productCode;
  final String name;
  final String description;
  final String unit;
  final String category;
  final double price;
  final String? rackLocation; // Jadikan nullable jika bisa kosong
  int stock;

  Product({
    required this.id,
    required this.productCode,
    required this.name,
    required this.description,
    required this.unit,
    required this.category,
    required this.price,
    this.rackLocation,
    required this.stock,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      productCode: json['product_code'],
      name: json['name'],
      description: json['description'],
      unit: json['unit'],
      category: json['category'],
      // Konversi harga dari string atau number menjadi double
      price: double.parse(json['price'].toString()),
      rackLocation: json['rack_location'],
      stock: json['stock'],
    );
  }
}