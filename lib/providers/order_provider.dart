import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/order_model.dart';
import '../services/firestore_service.dart';

/// Orders stream for current user
final ordersProvider = StreamProvider<List<Order>>((ref) {
  return FirestoreService().getOrdersStream().map(
    (snapshot) => snapshot.docs
        .map((doc) => Order.fromFirestore(doc))
        .toList(),
  );
});

/// Single order by ID
final orderProvider = FutureProvider.family<Order, String>((ref, orderId) async {
  final doc = await FirestoreService().getOrder(orderId);
  return Order.fromFirestore(doc);
});

/// Mutation methods for order operations
final orderActionsProvider = Provider<OrderActions>((ref) {
  return OrderActions(FirestoreService());
});

class OrderActions {
  final FirestoreService _service;

  OrderActions(this._service);

  Future<String> placeOrder({
    required List<Map<String, dynamic>> items,
    required double subtotal,
    required double shipping,
    required double tax,
    required double total,
    required Map<String, dynamic> shippingAddress,
    required String paymentMethod,
  }) {
    return _service.placeOrder(
      items: items,
      subtotal: subtotal,
      shipping: shipping,
      tax: tax,
      total: total,
      shippingAddress: shippingAddress,
      paymentMethod: paymentMethod,
    );
  }

  Future<void> clearCart() {
    return _service.clearCart();
  }
}
