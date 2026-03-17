class OrderItem {
  final String productId;
  final String productNameBn;
  final String productNameEn;
  final String unit;
  final double unitPrice;
  final int quantity;
  final double totalPrice;

  OrderItem({
    required this.productId,
    required this.productNameBn,
    required this.productNameEn,
    required this.unit,
    required this.unitPrice,
    required this.quantity,
    required this.totalPrice,
  });

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'productNameBn': productNameBn,
      'productNameEn': productNameEn,
      'unit': unit,
      'unitPrice': unitPrice,
      'quantity': quantity,
      'totalPrice': totalPrice,
    };
  }

  factory OrderItem.fromMap(Map<String, dynamic> map) {
    final String name = (map['name'] ?? map['productNameBn'] ?? map['productNameEn'] ?? '').toString();
    return OrderItem(
      productId: (map['productId'] ?? map['goodId'] ?? '').toString(),
      productNameBn: (map['productNameBn'] ?? name).toString(),
      productNameEn: (map['productNameEn'] ?? name).toString(),
      unit: (map['unit'] ?? '').toString(),
      unitPrice: (map['unitPrice'] ?? map['price'] ?? 0).toDouble(),
      quantity: map['quantity'] ?? 0,
      totalPrice: (map['totalPrice'] ?? map['total'] ?? 0).toDouble(),
    );
  }
}

class Order {
  final String id;
  final String userId;
  final String userEmail;
  final String userName;
  final String userPhone;
  final String deliveryLocation;
  final List<OrderItem> items;
  final double totalAmount;
  final DateTime createdAt;
  final String status; // 'pending', 'completed'

  Order({
    required this.id,
    required this.userId,
    required this.userEmail,
    required this.userName,
    required this.userPhone,
    required this.deliveryLocation,
    required this.items,
    required this.totalAmount,
    required this.createdAt,
    this.status = 'pending',
  });

  factory Order.fromMap(Map<String, dynamic> map, String id) {
    return Order(
      id: id,
      userId: map['userId'] ?? '',
      userEmail: map['userEmail'] ?? '',
      userName: map['userName'] ?? '',
      userPhone: map['userPhone'] ?? map['phone'] ?? '',
      deliveryLocation: map['deliveryLocation'] ?? map['deliveryAddress'] ?? '',
      items:
          (map['items'] as List<dynamic>?)
              ?.map((item) => OrderItem.fromMap(item))
              .toList() ??
          [],
      totalAmount: (map['totalAmount'] ?? 0).toDouble(),
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'] as String)
          : DateTime.now(),
      status: map['status'] ?? 'pending',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'userEmail': userEmail,
      'userName': userName,
      'userPhone': userPhone,
      'deliveryLocation': deliveryLocation,
      'items': items.map((item) => item.toMap()).toList(),
      'totalAmount': totalAmount,
      'createdAt': createdAt.toIso8601String(),
      'status': status,
    };
  }
}
