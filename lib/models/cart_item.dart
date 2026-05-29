import 'package:cloud_firestore/cloud_firestore.dart';

class CartItem {
  final String id;
  final String userId;
  final String productId;
  final String name;
  final double price;
  final String imageUrl;
  final int quantity;
  final DateTime? addedAt;

  const CartItem({
    required this.id,
    required this.userId,
    required this.productId,
    required this.name,
    required this.price,
    required this.imageUrl,
    this.quantity = 1,
    this.addedAt,
  });

  factory CartItem.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return CartItem.fromMap(data, doc.id);
  }

  factory CartItem.fromMap(Map<String, dynamic> data, String id) {
    return CartItem(
      id: id,
      userId: data['userId'] as String? ?? '',
      productId: data['productId'] as String? ?? '',
      name: data['name'] as String? ?? '',
      price: (data['price'] as num?)?.toDouble() ?? 0.0,
      imageUrl: data['imageUrl'] as String? ?? '',
      quantity: (data['quantity'] as num?)?.toInt() ?? 1,
      addedAt: (data['addedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'productId': productId,
      'name': name,
      'price': price,
      'imageUrl': imageUrl,
      'quantity': quantity,
    };
  }

  double get totalPrice => price * quantity;
}
