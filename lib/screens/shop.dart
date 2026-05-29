import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme.dart';
import '../models/product.dart';
import '../providers/product_provider.dart';
import '../widgets/glass_card.dart';
import '../widgets/bottom_nav_dock.dart';
import '../widgets/global_app_bar.dart';
import '../widgets/wishlist_button.dart';

class ShopScreen extends ConsumerStatefulWidget {
  const ShopScreen({super.key});

  @override
  ConsumerState<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends ConsumerState<ShopScreen> {
  String _activeFilter = 'All Products';
  String? _selectedCategory;

  final List<Map<String, String?>> _filters = [
    {'label': 'All Products', 'category': null},
    {'label': 'T-Shirts', 'category': 'T-Shirts'},
    {'label': 'Pants', 'category': 'Pants'},
    {'label': 'Dresses', 'category': 'Dresses'},
  ];

  @override
  Widget build(BuildContext context) {
    // Watch products based on selected category
    final productsAsync = _selectedCategory != null
        ? ref.watch(productsByCategoryProvider(_selectedCategory!))
        : ref.watch(allProductsProvider);

    return Scaffold(
      appBar: const GlobalAppBar(title: 'SHOP'),
      extendBodyBehindAppBar: true,
      backgroundColor: const Color(0xFFF4F1FD),
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              const SliverToBoxAdapter(child: SizedBox(height: kToolbarHeight + 40)),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: _filters.map((filter) {
                        final isActive = _activeFilter == filter['label'];
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _activeFilter = filter['label']!;
                              _selectedCategory = filter['category'];
                            });
                          },
                          child: Container(
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: isActive
                                  ? Colors.black
                                  : Colors.white.withOpacity(0.5),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                  color: Colors.black.withOpacity(0.05)),
                            ),
                            child: Text(
                              filter['label']!,
                              style: TextStyle(
                                color: isActive ? Colors.white : Colors.black87,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ),

              // Products from provider
              productsAsync.when(
                data: (products) {
                  if (products.isEmpty) {
                    return SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(48),
                        child: Center(
                          child: Text(
                            _selectedCategory != null
                                ? 'No products in ${_selectedCategory}'
                                : 'No products available yet',
                            style: TextStyle(
                                color: Colors.black.withOpacity(0.4)),
                          ),
                        ),
                      ),
                    );
                  }

                  final firstHalf =
                      products.length > 4 ? products.sublist(0, 4) : products;
                  final secondHalf =
                      products.length > 4 ? products.sublist(4) : <Product>[];

                  return SliverToBoxAdapter(
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(24),
                          child: GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 24,
                              crossAxisSpacing: 16,
                              childAspectRatio: 0.7,
                            ),
                            itemCount: firstHalf.length,
                            itemBuilder: (context, index) =>
                                _buildProductCard(context, firstHalf[index]),
                          ),
                        ),
                        if (products.length > 4)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24.0),
                            child: _buildSmallBanner(),
                          ),
                        if (secondHalf.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.all(24),
                            child: GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                mainAxisSpacing: 24,
                                crossAxisSpacing: 16,
                                childAspectRatio: 0.7,
                              ),
                              itemCount: secondHalf.length,
                              itemBuilder: (context, index) =>
                                  _buildProductCard(context, secondHalf[index]),
                            ),
                          ),
                      ],
                    ),
                  );
                },
                loading: () => const SliverToBoxAdapter(
                  child: SizedBox(
                    height: 300,
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ),
                error: (_, __) => SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(48),
                    child: Center(
                      child: Text(
                        'Failed to load products',
                        style:
                            TextStyle(color: Colors.black.withOpacity(0.4)),
                      ),
                    ),
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 120)),
            ],
          ),
          const BottomNavDock(activeIndex: 1),
        ],
      ),
    );
  }

  Widget _buildSmallBanner() {
    return Container(
      width: double.infinity,
      height: 100,
      decoration: BoxDecoration(
        gradient: AppColors.iridescent,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF00F0FF).withOpacity(0.2),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -20,
            top: -20,
            child: CircleAvatar(
              radius: 50,
              backgroundColor: Colors.white.withOpacity(0.1),
            ),
          ),
          Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('FLASH SALE',
                        style: TextStyle(
                            color: Colors.white70,
                            fontSize: 10,
                            letterSpacing: 2,
                            fontWeight: FontWeight.bold)),
                    Text('30% OFF ALL ITEMS',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(width: 24),
                ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                    shape: const StadiumBorder(),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  ),
                  child: const Text('SHOP NOW',
                      style: TextStyle(
                          fontSize: 10, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(BuildContext context, Product product) {
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(context, '/product_details',
            arguments: product.id);
      },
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
                      errorBuilder: (context, error, stackTrace) => Container(
                        color: Colors.grey[200],
                        child: const Icon(Icons.image, color: Colors.grey),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: WishlistButton(
                      productId: product.id,
                      size: 28,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            product.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          ),
          Text(
            'Rs. ${product.price.toInt()}',
            style:
                TextStyle(color: Colors.black.withOpacity(0.5), fontSize: 14),
          ),
        ],
      ),
    );
  }
}
