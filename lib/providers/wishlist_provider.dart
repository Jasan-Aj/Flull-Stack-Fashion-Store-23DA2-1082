import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/wishlist_model.dart';
import '../services/firestore_service.dart';

/// Wishlist items stream for current user
final wishlistProvider = StreamProvider<List<Wishlist>>((ref) {
  return FirestoreService().getWishlistStream().map(
    (snapshot) => snapshot.docs
        .map((doc) => Wishlist.fromFirestore(doc))
        .toList(),
  );
});

/// Check if a product is in the wishlist
final isInWishlistProvider = FutureProvider.family<bool, String>((ref, productId) async {
  final wishlist = await FirestoreService().isInWishlist(productId);
  return wishlist;
});

/// Mutation methods for wishlist operations
final wishlistActionsProvider = Provider<WishlistActions>((ref) {
  return WishlistActions(FirestoreService());
});

class WishlistActions {
  final FirestoreService _service;

  WishlistActions(this._service);

  Future<void> toggleWishlist(String productId) {
    return _service.toggleWishlist(productId);
  }

  Future<bool> isInWishlist(String productId) {
    return _service.isInWishlist(productId);
  }
}
