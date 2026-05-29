import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // ==========================================
  // Products
  // ==========================================

  /// Fetch all products from Firestore (typed stream)
  Stream<QuerySnapshot> getProductsStream() {
    return _firestore.collection('products').snapshots();
  }

  /// Fetch featured products
  Stream<QuerySnapshot> getFeaturedProducts() {
    return _firestore
        .collection('products')
        .where('isFeatured', isEqualTo: true)
        .snapshots();
  }

  /// Fetch products by category
  Stream<QuerySnapshot> getProductsByCategory(String category) {
    return _firestore
        .collection('products')
        .where('category', isEqualTo: category)
        .snapshots();
  }

  /// Fetch a single product by ID
  Future<DocumentSnapshot> getProduct(String productId) {
    return _firestore.collection('products').doc(productId).get();
  }

  // ==========================================
  // Cart
  // ==========================================

  /// Fetch cart items for the current user (typed stream)
  Stream<QuerySnapshot> getCartItemsStream() {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return const Stream.empty();
    return _firestore
        .collection('carts')
        .where('userId', isEqualTo: userId)
        .snapshots();
  }

  /// Fetch cart items (raw stream for backward compat)
  Stream<QuerySnapshot> getCartItems() => getCartItemsStream();

  /// Add item to cart
  Future<void> addToCart({
    required String productId,
    required String name,
    required double price,
    required String imageUrl,
    int quantity = 1,
  }) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) throw Exception('User not authenticated');

    final existingQuery = await _firestore
        .collection('carts')
        .where('userId', isEqualTo: userId)
        .where('productId', isEqualTo: productId)
        .get();

    if (existingQuery.docs.isNotEmpty) {
      final doc = existingQuery.docs.first;
      await doc.reference.update({
        'quantity': (doc.data()['quantity'] ?? 1) + quantity,
      });
    } else {
      await _firestore.collection('carts').add({
        'userId': userId,
        'productId': productId,
        'name': name,
        'price': price,
        'imageUrl': imageUrl,
        'quantity': quantity,
        'addedAt': FieldValue.serverTimestamp(),
      });
    }
  }

  /// Update cart item quantity
  Future<void> updateCartItemQuantity(String cartId, int quantity) async {
    if (quantity <= 0) {
      await _firestore.collection('carts').doc(cartId).delete();
    } else {
      await _firestore.collection('carts').doc(cartId).update({
        'quantity': quantity,
      });
    }
  }

  /// Remove item from cart
  Future<void> removeFromCart(String cartId) async {
    await _firestore.collection('carts').doc(cartId).delete();
  }

  /// Clear all cart items for current user
  Future<void> clearCart() async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;

    final snapshot = await _firestore
        .collection('carts')
        .where('userId', isEqualTo: userId)
        .get();

    for (var doc in snapshot.docs) {
      await doc.reference.delete();
    }
  }

  // ==========================================
  // Orders
  // ==========================================

  /// Fetch orders for the current user (typed stream)
  Stream<QuerySnapshot> getOrdersStream() {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return const Stream.empty();
    return _firestore
        .collection('orders')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  /// Fetch orders (raw stream for backward compat)
  Stream<QuerySnapshot> getOrders() => getOrdersStream();

  /// Fetch a single order by ID
  Future<DocumentSnapshot> getOrder(String orderId) {
    return _firestore.collection('orders').doc(orderId).get();
  }

  /// Place a new order
  Future<String> placeOrder({
    required List<Map<String, dynamic>> items,
    required double subtotal,
    required double shipping,
    required double tax,
    required double total,
    required Map<String, dynamic> shippingAddress,
    required String paymentMethod,
  }) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) throw Exception('User not authenticated');

    final orderRef = await _firestore.collection('orders').add({
      'userId': userId,
      'items': items,
      'subtotal': subtotal,
      'shipping': shipping,
      'tax': tax,
      'total': total,
      'shippingAddress': shippingAddress,
      'paymentMethod': paymentMethod,
      'status': 'confirmed',
      'createdAt': FieldValue.serverTimestamp(),
      'estimatedDelivery': DateTime.now().add(const Duration(days: 5)).toIso8601String(),
    });

    return orderRef.id;
  }

  /// Update order status
  Future<void> updateOrderStatus(String orderId, String status) async {
    await _firestore.collection('orders').doc(orderId).update({
      'status': status,
    });
  }

  // ==========================================
  // Addresses (sub-collection under users/{userId})
  // ==========================================

  /// Fetch shipping addresses (from sub-collection)
  Stream<QuerySnapshot> getAddressesStream() {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return const Stream.empty();
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('addresses')
        .snapshots();
  }

  /// Fetch addresses (aliased for backward compat)
  Stream<QuerySnapshot> getAddresses() => getAddressesStream();

  /// Save a shipping address (sub-collection)
  Future<void> saveAddress(Map<String, dynamic> addressData) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) throw Exception('User not authenticated');

    // If setting as primary, unset others first
    if (addressData['isPrimary'] == true) {
      final existing = await _firestore
          .collection('users')
          .doc(userId)
          .collection('addresses')
          .where('isPrimary', isEqualTo: true)
          .get();
      for (var doc in existing.docs) {
        await doc.reference.update({'isPrimary': false});
      }
    }

    await _firestore.collection('users').doc(userId).collection('addresses').add({
      ...addressData,
      'userId': userId,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Update an address
  Future<void> updateAddress(String addressId, Map<String, dynamic> data) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) throw Exception('Not authenticated');

    // If setting as primary, unset others first
    if (data['isPrimary'] == true) {
      final existing = await _firestore
          .collection('users')
          .doc(userId)
          .collection('addresses')
          .where('isPrimary', isEqualTo: true)
          .get();
      for (var doc in existing.docs) {
        if (doc.id != addressId) {
          await doc.reference.update({'isPrimary': false});
        }
      }
    }

    await _firestore
        .collection('users')
        .doc(userId)
        .collection('addresses')
        .doc(addressId)
        .update(data);
  }

  /// Delete an address
  Future<void> deleteAddress(String addressId) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) throw Exception('Not authenticated');
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('addresses')
        .doc(addressId)
        .delete();
  }

  /// Set an address as primary
  Future<void> setPrimaryAddress(String addressId) async {
    await updateAddress(addressId, {'isPrimary': true});
  }

  // ==========================================
  // Wishlist
  // ==========================================

  /// Fetch wishlist items for current user
  Stream<QuerySnapshot> getWishlistStream() {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return const Stream.empty();
    return _firestore
        .collection('wishlists')
        .where('userId', isEqualTo: userId)
        .orderBy('addedAt', descending: true)
        .snapshots();
  }

  /// Check if a product is in the wishlist
  Future<bool> isInWishlist(String productId) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return false;

    final result = await _firestore
        .collection('wishlists')
        .where('userId', isEqualTo: userId)
        .where('productId', isEqualTo: productId)
        .get();

    return result.docs.isNotEmpty;
  }

  /// Toggle wishlist item (add if not exists, remove if exists)
  Future<void> toggleWishlist(String productId) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) throw Exception('User not authenticated');

    final existing = await _firestore
        .collection('wishlists')
        .where('userId', isEqualTo: userId)
        .where('productId', isEqualTo: productId)
        .get();

    if (existing.docs.isNotEmpty) {
      await existing.docs.first.reference.delete();
    } else {
      await _firestore.collection('wishlists').add({
        'userId': userId,
        'productId': productId,
        'addedAt': FieldValue.serverTimestamp(),
      });
    }
  }

  // ==========================================
  // User Profile (expandable fields)
  // ==========================================

  /// Update user profile fields
  Future<void> updateUserProfile({
    required String userId,
    required Map<String, dynamic> data,
  }) async {
    await _firestore.collection('users').doc(userId).update(data);
  }
}
