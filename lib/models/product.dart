class Product {
  final String id;
  final String categoryId;
  final String nameBn;
  final String nameEn;
  final String unit; // e.g., "250 গ্রাম", "250 গ্রাম"
  final double price;
  final bool available;

  Product({
    required this.id,
    required this.categoryId,
    required this.nameBn,
    required this.nameEn,
    required this.unit,
    required this.price,
    this.available = true,
  });

  factory Product.fromMap(Map<String, dynamic> map, String id) {
    // Handle both old (Firebase) and new (REST API) field names
    final String name = map['name'] ?? map['nameBn'] ?? map['nameEn'] ?? '';

    return Product(
      id: id,
      categoryId: map['category'] ?? map['categoryId'] ?? '',
      nameBn: map['nameBn'] ?? name,
      nameEn: map['nameEn'] ?? name,
      unit: map['unit'] ?? '',
      price: (map['perUnitPrice'] ?? map['price'] ?? 0).toDouble(),
      available: map['isActive'] ?? map['available'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'categoryId': categoryId,
      'nameBn': nameBn,
      'nameEn': nameEn,
      'unit': unit,
      'price': price,
      'available': available,
    };
  }
}
