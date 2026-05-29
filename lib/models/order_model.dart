import 'package:cloud_firestore/cloud_firestore.dart';
import 'address_model.dart';

class OrderItem {
  final String productId;
  final String name;
  final double price;
  final int quantity;
  final String imageUrl;

  const OrderItem({
    required this.productId,
    required this.name,
    required this.price,
    required this.quantity,
    required this.imageUrl,
  });

  factory OrderItem.fromMap(Map<String, dynamic> data) {
    return OrderItem(
      productId: data['productId'] as String? ?? '',
      name: data['name'] as String? ?? '',
      price: (data['price'] as num?)?.toDouble() ?? 0.0,
      quantity: (data['quantity'] as num?)?.toInt() ?? 1,
      imageUrl: data['imageUrl'] as String? ?? '',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'productId': productId,
      'name': name,
      'price': price,
      'quantity': quantity,
      'imageUrl': imageUrl,
    };
  }
}

class Order {
  final String id;
  final String userId;
  final List<OrderItem> items;
  final double subtotal;
  final double shipping;
  final double tax;
  final double total;
  final Address shippingAddress;
  final String paymentMethod;
  final String status;
  final DateTime? createdAt;
  final String? estimatedDelivery;

  const Order({
    required this.id,
    required this.userId,
    required this.items,
    required this.subtotal,
    required this.shipping,
    required this.tax,
    required this.total,
    required this.shippingAddress,
    required this.paymentMethod,
    this.status = 'confirmed',
    this.createdAt,
    this.estimatedDelivery,
  });

  factory Order.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Order.fromMap(data, doc.id);
  }

  factory Order.fromMap(Map<String, dynamic> data, String id) {
    final itemsList = (data['items'] as List<dynamic>?)
            ?.map((e) => OrderItem.fromMap(e as Map<String, dynamic>))
            .toList() ??
        [];

    return Order(
      id: id,
      userId: data['userId'] as String? ?? '',
      items: itemsList,
      subtotal: (data['subtotal'] as num?)?.toDouble() ?? 0.0,
      shipping: (data['shipping'] as num?)?.toDouble() ?? 0.0,
      tax: (data['tax'] as num?)?.toDouble() ?? 0.0,
      total: (data['total'] as num?)?.toDouble() ?? 0.0,
      shippingAddress: Address.fromMap(
        data['shippingAddress'] as Map<String, dynamic>? ?? {},
        '',
      ),
      paymentMethod: data['paymentMethod'] as String? ?? '',
      status: data['status'] as String? ?? 'confirmed',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      estimatedDelivery: data['estimatedDelivery'] as String?,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'items': items.map((e) => e.toFirestore()).toList(),
      'subtotal': subtotal,
      'shipping': shipping,
      'tax': tax,
      'total': total,
      'shippingAddress': shippingAddress.toFirestore(),
      'paymentMethod': paymentMethod,
      'status': status,
      if (estimatedDelivery != null) 'estimatedDelivery': estimatedDelivery,
    };
  }

  bool get isDelivered => status == 'delivered';
  bool get isConfirmed => status == 'confirmed';
  bool get isShipped => status == 'shipped';
}
