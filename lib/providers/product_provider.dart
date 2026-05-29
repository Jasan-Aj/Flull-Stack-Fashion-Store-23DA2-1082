import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/product.dart';
import '../services/firestore_service.dart';

/// All products stream
final allProductsProvider = StreamProvider<List<Product>>((ref) {
  return FirestoreService().getProductsStream().map(
    (snapshot) => snapshot.docs
        .map((doc) => Product.fromFirestore(doc))
        .toList(),
  );
});

/// Featured products stream
final featuredProductsProvider = StreamProvider<List<Product>>((ref) {
  return FirestoreService().getFeaturedProducts().map(
    (snapshot) => snapshot.docs
        .map((doc) => Product.fromFirestore(doc))
        .toList(),
  );
});

/// Products filtered by category
final productsByCategoryProvider = StreamProvider.family<List<Product>, String>((ref, category) {
  return FirestoreService().getProductsByCategory(category).map(
    (snapshot) => snapshot.docs
        .map((doc) => Product.fromFirestore(doc))
        .toList(),
  );
});

/// Single product by ID
final productProvider = FutureProvider.family<Product, String>((ref, productId) async {
  final doc = await FirestoreService().getProduct(productId);
  return Product.fromFirestore(doc);
});
