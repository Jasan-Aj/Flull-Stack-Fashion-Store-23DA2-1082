import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/wishlist_model.dart';
import '../providers/product_provider.dart';
import '../providers/wishlist_provider.dart';
import '../widgets/glass_card.dart';
import '../widgets/global_app_bar.dart';
import '../widgets/wishlist_button.dart';

class WishlistScreen extends ConsumerWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wishlistAsync = ref.watch(wishlistProvider);
    final wishlistItems = wishlistAsync.value;
    final isFirstLoad = wishlistAsync.isLoading && !wishlistAsync.hasValue;
    final hasError = wishlistAsync.hasError && !wishlistAsync.hasValue;

    return Scaffold(
      appBar: const GlobalAppBar(title: 'WISHLIST', showBack: true),
      extendBodyBehindAppBar: true,
      backgroundColor: const Color(0xFFFDF8F8),
      body: isFirstLoad
          ? const Center(child: CircularProgressIndicator())
          : hasError
              ? Center(
                  child: Text('Failed to load wishlist',
                      style: TextStyle(color: Colors.black45)),
                )
              : (wishlistItems == null || wishlistItems.isEmpty)
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.favorite_outline,
                              size: 64, color: Colors.black.withOpacity(0.2)),
                          const SizedBox(height: 16),
                          const Text('Your wishlist is empty',
                              style: TextStyle(
                                  color: Colors.black45, fontSize: 16)),
                          const SizedBox(height: 8),
                          const Text('Save items you love for later',
                              style: TextStyle(
                                  color: Colors.black26, fontSize: 14)),
                        ],
                      ),
                    )
                  : _buildWishlistGrid(context, ref, wishlistItems),
    );
  }

  Widget _buildWishlistGrid(
      BuildContext context, WidgetRef ref, List<Wishlist> wishlistItems) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, kToolbarHeight + 40, 24, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Your Wishlist',
            style: Theme.of(context).textTheme.displayLarge?.copyWith(
                  fontFamily: 'Noto Serif',
                  fontSize: 36,
                  fontWeight: FontWeight.w300,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            '${wishlistItems.length} item${wishlistItems.length == 1 ? '' : 's'}',
            style: const TextStyle(color: Colors.black45, fontSize: 14),
          ),
          const SizedBox(height: 24),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 0.7,
            ),
            itemCount: wishlistItems.length,
            itemBuilder: (context, index) {
              final wishlist = wishlistItems[index];
              return _WishlistProductCard(
                  productId: wishlist.productId, wishlistId: wishlist.id);
            },
          ),
        ],
      ),
    );
  }
}

class _WishlistProductCard extends ConsumerWidget {
  final String productId;
  final String wishlistId;

  const _WishlistProductCard(
      {required this.productId, required this.wishlistId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productAsync = ref.watch(productProvider(productId));
    final product = productAsync.value;

    if (product == null) {
      // Only show spinner if truly no cached data
      if (productAsync.isLoading) {
        return const Center(child: CircularProgressIndicator());
      }
      return const SizedBox.shrink();
    }

    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/product_details',
          arguments: productId),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: GlassCard(
              padding: const EdgeInsets.all(8),
              borderRadius: 24,
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: Image.network(
                      product.imageUrl,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
                      errorBuilder: (_, __, ___) => Container(
                        color: Colors.grey[200],
                        child: const Icon(Icons.image, color: Colors.grey),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: WishlistButton(
                      productId: productId,
                      size: 28,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 2),
                Text('Rs. ${product.price.toInt()}',
                    style: TextStyle(
                        color: Colors.black.withOpacity(0.5), fontSize: 14)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
