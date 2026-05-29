import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/cart_item.dart';
import '../services/firestore_service.dart';

/// Cart items stream for current user
final cartProvider = StreamProvider<List<CartItem>>((ref) {
  return FirestoreService().getCartItemsStream().map(
    (snapshot) => snapshot.docs
        .map((doc) => CartItem.fromFirestore(doc))
        .toList(),
  );
});

/// Cart total calculation
final cartTotalsProvider = Provider.family<CartTotals, List<CartItem>>((ref, items) {
  double subtotal = 0;
  for (final item in items) {
    subtotal += item.totalPrice;
  }
  const double shipping = 1500;
  final double tax = subtotal * 0.12;
  final double total = subtotal + shipping + tax;
  return CartTotals(subtotal: subtotal, shipping: shipping, tax: tax, total: total);
});

class CartTotals {
  final double subtotal;
  final double shipping;
  final double tax;
  final double total;

  const CartTotals({
    required this.subtotal,
    required this.shipping,
    required this.tax,
    required this.total,
  });
}

/// Mutation methods for cart operations
final cartActionsProvider = Provider<CartActions>((ref) {
  return CartActions(FirestoreService());
});

class CartActions {
  final FirestoreService _service;

  CartActions(this._service);

  Future<void> addToCart({
    required String productId,
    required String name,
    required double price,
    required String imageUrl,
    int quantity = 1,
  }) {
    return _service.addToCart(
      productId: productId,
      name: name,
      price: price,
      imageUrl: imageUrl,
      quantity: quantity,
    );
  }

  Future<void> removeFromCart(String cartId) {
    return _service.removeFromCart(cartId);
  }

  Future<void> updateQuantity(String cartId, int quantity) {
    return _service.updateCartItemQuantity(cartId, quantity);
  }

  Future<void> clearCart() {
    return _service.clearCart();
  }
}
