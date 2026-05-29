import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme.dart';
import '../models/order_model.dart';
import '../providers/order_provider.dart';
import '../widgets/glass_card.dart';
import '../widgets/global_app_bar.dart';
import '../widgets/bottom_nav_dock.dart';

class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(ordersProvider);
    final orders = ordersAsync.value;
    final isFirstLoad = ordersAsync.isLoading && !ordersAsync.hasValue;
    final hasError = ordersAsync.hasError && !ordersAsync.hasValue;

    return Scaffold(
      appBar: GlobalAppBar(
        showBack: true,
        onBack: () => Navigator.pushReplacementNamed(context, '/profile'),
      ),
      extendBodyBehindAppBar: true,
      backgroundColor: const Color(0xFFFDF8F8),
      body: Stack(
        children: [
          Positioned.fill(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                const SizedBox(height: kToolbarHeight + 48),
                Text(
                  'Your Orders',
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                        fontFamily: 'Noto Serif',
                        fontSize: 48,
                        fontWeight: FontWeight.w300,
                      ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Track your current pieces and revisit past acquisitions from our seasonal archives.',
                  style: TextStyle(color: Colors.black54, fontSize: 16, height: 1.5),
                ),
                const SizedBox(height: 32),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterButton('All Orders', isActive: true),
                      const SizedBox(width: 16),
                      _buildFilterButton('Active'),
                      const SizedBox(width: 16),
                      _buildFilterButton('Delivered'),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // Orders content
                if (isFirstLoad)
                  const SizedBox(
                    height: 300,
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (hasError)
                  SizedBox(
                    height: 300,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.receipt_long_outlined,
                              size: 48, color: Colors.black.withOpacity(0.2)),
                          const SizedBox(height: 16),
                          const Text('Could not load orders',
                              style: TextStyle(color: Colors.black45, fontSize: 16)),
                        ],
                      ),
                    ),
                  )
                else if (orders == null || orders.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 48),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(Icons.receipt_long_outlined,
                              size: 48, color: Colors.black.withOpacity(0.2)),
                          const SizedBox(height: 16),
                          const Text('No orders yet',
                              style: TextStyle(color: Colors.black45, fontSize: 16)),
                        ],
                      ),
                    ),
                  )
                else
                  Column(
                    children: orders.map((order) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 24),
                        child: GestureDetector(
                          onTap: () => Navigator.pushNamed(
                            context, '/order_details',
                            arguments: order.id),
                          child: _buildOrderCard(
                            context: context,
                            order: order,
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                const SizedBox(height: 140),
              ],
            ),
          ),
          ),
          const BottomNavDock(activeIndex: 3),
        ],
      ),
    );
  }

  Widget _buildFilterButton(String text, {bool isActive = false}) {
    if (isActive) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          gradient: AppColors.iridescent,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF00F0FF).withOpacity(0.2),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Text(text,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
      );
    }

    return GlassCard(
      borderRadius: 24,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Text(text,
          style: const TextStyle(
              color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 14)),
    );
  }

  Widget _buildOrderCard({
    required BuildContext context,
    required Order order,
  }) {
    final isDelivered = order.status == 'delivered';
    final items = order.items;
    final dateStr = order.createdAt != null
        ? '${order.createdAt!.day}/${order.createdAt!.month}/${order.createdAt!.year}'
        : 'Pending';

    return GlassCard(
      padding: const EdgeInsets.all(24),
      borderRadius: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (!isDelivered)
                Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(
                    gradient: AppColors.iridescent,
                    shape: BoxShape.circle,
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Icon(Icons.check_circle_outline,
                      size: 16, color: Colors.black54),
                ),
              Text(
                order.status.toUpperCase(),
                style: TextStyle(
                  color: isDelivered ? Colors.black54 : const Color(0xFF0891B2),
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Text('•', style: TextStyle(color: Colors.black26)),
              ),
              Text(
                order.estimatedDelivery != null
                    ? 'EST. ${order.estimatedDelivery!.substring(0, 10)}'
                    : dateStr,
                style: const TextStyle(
                  color: Colors.black45,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '#${order.id.substring(0, 8).toUpperCase()}',
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontFamily: 'Noto Serif'),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${items.length} item(s)',
                      style:
                          const TextStyle(color: Colors.black54, fontSize: 14),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Rs. ${order.total.toInt()}',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 20),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                      border: Border(
                          bottom: BorderSide(
                              color: Colors.black, width: 1)),
                    ),
                    child: const Text(
                      'VIEW DETAILS',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          if (items.isNotEmpty)
            Row(
              children: [
                for (var i = 0; i < items.length && i < 3; i++)
                  Container(
                    margin: const EdgeInsets.only(right: 12),
                    width: 64,
                    height: 80,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      image: DecorationImage(
                        image: NetworkImage(items[i].imageUrl),
                        fit: BoxFit.cover,
                        onError: (exception, stackTrace) {},
                      ),
                    ),
                  ),
                if (items.length > 3)
                  Container(
                    width: 64,
                    height: 80,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.4),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.white.withOpacity(0.3)),
                    ),
                    child: Center(
                      child: Text(
                        '+${items.length - 3}',
                        style: const TextStyle(
                          color: Colors.black54,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
