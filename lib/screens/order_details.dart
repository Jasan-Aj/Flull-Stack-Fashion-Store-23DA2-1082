import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/order_model.dart';
import '../providers/order_provider.dart';
import '../widgets/glass_card.dart';
import '../widgets/global_app_bar.dart';

class OrderDetailsScreen extends ConsumerWidget {
  final String orderId;

  const OrderDetailsScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderAsync = ref.watch(orderProvider(orderId));

    return Scaffold(
      appBar: GlobalAppBar(
        showBack: true,
        title: 'ORDER DETAILS',
      ),
      extendBodyBehindAppBar: true,
      backgroundColor: const Color(0xFFFDF8F8),
      body: orderAsync.when(
        data: (order) => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, kToolbarHeight + 48, 24, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Order header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Order #${order.id.substring(0, 8).toUpperCase()}',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontFamily: 'Noto Serif',
                              fontWeight: FontWeight.w300,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _formatDate(order.createdAt),
                        style: const TextStyle(color: Colors.black45, fontSize: 14),
                      ),
                    ],
                  ),
                  _buildStatusBadge(order.status),
                ],
              ),
              const SizedBox(height: 32),

              // Status timeline
              GlassCard(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    _buildStatusRow(Icons.check_circle, 'Order Confirmed', order.isConfirmed || order.isShipped || order.isDelivered, order.createdAt),
                    const Padding(
                      padding: EdgeInsets.only(left: 12),
                      child: SizedBox(
                        height: 24,
                        child: VerticalDivider(width: 2, color: Colors.black12),
                      ),
                    ),
                    _buildStatusRow(Icons.local_shipping, 'Shipped', order.isShipped || order.isDelivered, null),
                    const Padding(
                      padding: EdgeInsets.only(left: 12),
                      child: SizedBox(
                        height: 24,
                        child: VerticalDivider(width: 2, color: Colors.black12),
                      ),
                    ),
                    _buildStatusRow(Icons.check_circle_outline, 'Delivered', order.isDelivered, null),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Items
              Text('ITEMS', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 2, color: Colors.black45)),
              const SizedBox(height: 16),
              ...order.items.map((item) => _buildOrderItem(context, item)),
              const SizedBox(height: 24),

              // Shipping address
              Text('SHIPPING ADDRESS', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 2, color: Colors.black45)),
              const SizedBox(height: 12),
              GlassCard(
                padding: const EdgeInsets.all(20),
                child: Text(
                  order.shippingAddress.formattedAddress,
                  style: const TextStyle(fontSize: 14, height: 1.5, color: Colors.black87),
                ),
              ),
              const SizedBox(height: 24),

              // Payment method
              Text('PAYMENT METHOD', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 2, color: Colors.black45)),
              const SizedBox(height: 12),
              GlassCard(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text('VISA', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 10)),
                    ),
                    const SizedBox(width: 12),
                    Text(order.paymentMethod, style: const TextStyle(color: Colors.black87, fontSize: 14)),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Order summary
              Text('ORDER SUMMARY', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 2, color: Colors.black45)),
              const SizedBox(height: 12),
              GlassCard(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    _buildSummaryRow('Subtotal', 'Rs. ${order.subtotal.toInt()}'),
                    const SizedBox(height: 12),
                    _buildSummaryRow('Shipping', 'Rs. ${order.shipping.toInt()}'),
                    const SizedBox(height: 12),
                    _buildSummaryRow('VAT/Tax', 'Rs. ${order.tax.toInt()}'),
                    const Divider(height: 32, color: Colors.black12),
                    _buildSummaryRow('Total', 'Rs. ${order.total.toInt()}', isBold: true),
                  ],
                ),
              ),

              // Estimated delivery
              if (order.estimatedDelivery != null) ...[
                const SizedBox(height: 24),
                GlassCard(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Icon(Icons.schedule, size: 20, color: Colors.black.withOpacity(0.4)),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('ESTIMATED DELIVERY', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1, color: Colors.black45)),
                          const SizedBox(height: 4),
                          Text(order.estimatedDelivery!.substring(0, 10),
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 40),
            ],
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 48, color: Colors.black.withOpacity(0.2)),
              const SizedBox(height: 16),
              const Text('Failed to load order details', style: TextStyle(color: Colors.black45)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    final isDelivered = status == 'delivered';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isDelivered ? Colors.green.shade50 : Colors.cyan.shade50,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDelivered ? Colors.green.shade200 : Colors.cyan.shade200),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: isDelivered ? Colors.green.shade700 : Colors.cyan.shade700,
          fontSize: 10,
          fontWeight: FontWeight.bold,
          letterSpacing: 1,
        ),
      ),
    );
  }

  Widget _buildStatusRow(IconData icon, String label, bool isActive, DateTime? date) {
    return Row(
      children: [
        Icon(icon, size: 24, color: isActive ? Colors.green : Colors.black12),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(fontWeight: FontWeight.w600, color: isActive ? Colors.black87 : Colors.black26)),
            if (date != null && isActive)
              Text(
                '${date.day}/${date.month}/${date.year}',
                style: const TextStyle(color: Colors.black45, fontSize: 12),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildOrderItem(BuildContext context, OrderItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                item.imageUrl,
                width: 60,
                height: 80,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 60, height: 80, color: Colors.grey[200],
                  child: const Icon(Icons.image, color: Colors.grey, size: 24),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  const SizedBox(height: 4),
                  Text('Qty: ${item.quantity}', style: const TextStyle(color: Colors.black45, fontSize: 12)),
                  const SizedBox(height: 4),
                  Text('Rs. ${(item.price * item.quantity).toInt()}',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: Colors.black54, fontWeight: isBold ? FontWeight.w600 : FontWeight.normal)),
        Text(value, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.w500, fontSize: isBold ? 18 : 14)),
      ],
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Pending';
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return '${date.day} ${months[date.month - 1]}, ${date.year}';
  }
}
