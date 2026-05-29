import 'package:cloud_firestore/cloud_firestore.dart';

class Wishlist {
  final String id;
  final String userId;
  final String productId;
  final DateTime? addedAt;

  const Wishlist({
    required this.id,
    required this.userId,
    required this.productId,
    this.addedAt,
  });

  factory Wishlist.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Wishlist.fromMap(data, doc.id);
  }

  factory Wishlist.fromMap(Map<String, dynamic> data, String id) {
    return Wishlist(
      id: id,
      userId: data['userId'] as String? ?? '',
      productId: data['productId'] as String? ?? '',
      addedAt: (data['addedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'productId': productId,
    };
  }
}
