import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/wishlist_provider.dart';
import '../utils/error_handler.dart';

class WishlistButton extends ConsumerWidget {
  final String productId;
  final double size;
  final Color backgroundColor;
  final Color inactiveColor;

  const WishlistButton({
    super.key,
    required this.productId,
    this.size = 28,
    this.backgroundColor = Colors.white,
    this.inactiveColor = Colors.black,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wishlistAsync = ref.watch(isInWishlistProvider(productId));

    return GestureDetector(
      onTap: () async {
        try {
          await ref.read(wishlistActionsProvider).toggleWishlist(productId);
          ref.invalidate(isInWishlistProvider(productId));
        } catch (e) {
          if (context.mounted) ErrorHandler.showSnackBar(context, e);
        }
      },
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: backgroundColor.withOpacity(0.8),
          shape: BoxShape.circle,
        ),
        child: wishlistAsync.when(
          data: (isInWishlist) => Icon(
            isInWishlist ? Icons.favorite : Icons.favorite_border,
            color: isInWishlist ? Colors.red : inactiveColor,
            size: size * 0.6,
          ),
          loading: () => Center(
            child: SizedBox(
              width: size * 0.4,
              height: size * 0.4,
              child: const CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
          error: (_, __) => Icon(
            Icons.favorite_border,
            color: inactiveColor,
            size: size * 0.6,
          ),
        ),
      ),
    );
  }
}
