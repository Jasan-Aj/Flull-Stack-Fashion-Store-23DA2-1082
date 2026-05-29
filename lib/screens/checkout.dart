import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme.dart';
import '../models/address_model.dart';
import '../models/cart_item.dart';
import '../providers/address_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/order_provider.dart';
import '../providers/user_provider.dart';
import '../utils/error_handler.dart';
import '../widgets/glass_card.dart';
import '../widgets/global_app_bar.dart';

class CheckoutScreen extends ConsumerWidget {
  const CheckoutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartItemsAsync = ref.watch(cartProvider);
    final defaultAddress = ref.watch(defaultAddressProvider);
    final userAsync = ref.watch(userProvider);
    final userName = userAsync.value?.name ?? 'Card Holder';

    final cartItems = cartItemsAsync.value ?? [];
    final totals = cartItems.isEmpty
        ? const CartTotals(subtotal: 0, shipping: 1500, tax: 0, total: 1500)
        : ref.read(cartTotalsProvider(cartItems));

    return Scaffold(
      appBar: GlobalAppBar(
        showBack: true,
        onBack: () => Navigator.pushReplacementNamed(context, '/cart'),
      ),
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: AppColors.etherealBackground,
            ),
          ),
          Positioned(
            top: -100,
            left: -100,
            child: _buildBlob(384, AppColors.secondaryContainer.withOpacity(0.2)),
          ),
          Positioned(
            top: MediaQuery.of(context).size.height / 2,
            right: -100,
            child: _buildBlob(320, AppColors.surfaceVariant.withOpacity(0.3)),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding:
                  const EdgeInsets.only(left: 24, right: 24, top: 16, bottom: 120),
              child: Column(
                children: [
                  GlassCard(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      children: [
                        Text(
                          'Secure Checkout',
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                color: Colors.black,
                                fontStyle: FontStyle.italic,
                              ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'STEP 3 OF 3: PAYMENT & CONFIRMATION',
                          style: TextStyle(
                            fontSize: 12,
                            letterSpacing: 2,
                            fontWeight: FontWeight.bold,
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  _buildShippingAddressBento(context, defaultAddress),
                  const SizedBox(height: 16),

                  _buildPaymentMethodBento(context),
                  const SizedBox(height: 16),

                  _buildOrderSummaryBento(
                      context, totals.subtotal, totals.shipping, totals.tax, totals.total),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 32,
            left: 24,
            right: 24,
            child: _buildActionFooter(
              context,
              ref,
              cartItems,
              totals,
              defaultAddress,
              userName,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBlob(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }

  Widget _buildShippingAddressBento(
      BuildContext context, Address? defaultAddress) {
    final hasAddress = defaultAddress != null;
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/setup_shipping',
          arguments: {'isCheckoutFlow': true}),
      child: GlassCard(
        padding: const EdgeInsets.all(24),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.local_shipping_outlined,
                          size: 16, color: AppColors.onSurfaceVariant),
                      const SizedBox(width: 8),
                      Text(
                        'SHIPPING ADDRESS',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              letterSpacing: 2,
                              fontWeight: FontWeight.bold,
                              color: AppColors.onSurfaceVariant,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  hasAddress
                      ? Text(
                          '${defaultAddress.name},\n${defaultAddress.streetAddress}${defaultAddress.apartment?.isNotEmpty == true ? ', ${defaultAddress.apartment}' : ''},\n${defaultAddress.city}${defaultAddress.postalCode.isNotEmpty ? ', ${defaultAddress.postalCode}' : ''}',
                          style: const TextStyle(
                            fontSize: 16,
                            height: 1.5,
                            color: Colors.black87,
                          ),
                        )
                      : Row(
                          children: [
                            Icon(Icons.warning_amber_rounded,
                                size: 16, color: Colors.orange.shade400),
                            const SizedBox(width: 8),
                            const Text(
                              'No address found. Please add one.',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.black45,
                              ),
                            ),
                          ],
                        ),
                ],
              ),
            ),
            Icon(Icons.chevron_right,
                color: AppColors.onSurfaceVariant.withOpacity(0.4), size: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentMethodBento(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.payments_outlined,
                        size: 16, color: AppColors.onSurfaceVariant),
                    const SizedBox(width: 8),
                    Text(
                      'PAYMENT METHOD',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            letterSpacing: 2,
                            fontWeight: FontWeight.bold,
                            color: AppColors.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'VISA',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontStyle: FontStyle.italic,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Text(
                      '•••• 4421, Exp 05/26',
                      style: TextStyle(fontSize: 16, color: Colors.black87),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Icon(Icons.check_circle, color: Colors.cyan, size: 24),
        ],
      ),
    );
  }

  Widget _buildOrderSummaryBento(
      BuildContext context, double subtotal, double shipping, double tax, double total) {
    return GlassCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                _buildSummaryRow('Subtotal', 'Rs. ${subtotal.toInt().toString()}'),
                const SizedBox(height: 12),
                _buildSummaryRow('Shipping', 'Rs. ${shipping.toInt().toString()}'),
                const SizedBox(height: 12),
                _buildSummaryRow('VAT/Tax', 'Rs. ${tax.toInt().toString()}'),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              border: Border(
                top: BorderSide(color: Colors.white.withOpacity(0.2)),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontStyle: FontStyle.italic,
                        color: Colors.black87,
                      ),
                ),
                Text(
                  'Rs. ${total.toInt().toString()}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: const TextStyle(fontSize: 14, color: AppColors.onSurfaceVariant)),
        Text(value,
            style:
                const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.black87)),
      ],
    );
  }

  Widget _buildActionFooter(
    BuildContext context,
    WidgetRef ref,
    List<CartItem> cartItems,
    CartTotals totals,
    Address? defaultAddress,
    String userName,
  ) {
    final hasAddress = defaultAddress != null;
    final hasItems = cartItems.isNotEmpty;

    return Container(
      width: double.infinity,
      height: 60,
      decoration: BoxDecoration(
        gradient: hasAddress && hasItems ? AppColors.iridescent : LinearGradient(
          colors: [Colors.grey.shade300, Colors.grey.shade400],
        ),
        borderRadius: BorderRadius.circular(30),
        boxShadow: hasAddress && hasItems
            ? [
                BoxShadow(
                  color: Colors.cyan.withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ]
            : null,
      ),
      child: ElevatedButton(
        onPressed: () async {
          if (!hasAddress) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('Please add a shipping address first'),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
                backgroundColor: Colors.orange.shade400,
                action: SnackBarAction(
                  label: 'ADD',
                  textColor: Colors.white,
                  onPressed: () => Navigator.pushNamed(
                      context, '/setup_shipping',
                      arguments: {'isCheckoutFlow': true}),
                ),
              ),
            );
            return;
          }

          try {
            final items = cartItems
                .map((item) => {
                      'name': item.name,
                      'price': item.price,
                      'quantity': item.quantity,
                      'imageUrl': item.imageUrl,
                      'productId': item.productId,
                    })
                .toList();

            final orderActions = ref.read(orderActionsProvider);
            final orderId = await orderActions.placeOrder(
              items: items,
              subtotal: totals.subtotal,
              shipping: totals.shipping,
              tax: totals.tax,
              total: totals.total,
              shippingAddress: {
                'name': defaultAddress.name,
                'streetAddress':
                    '${defaultAddress.streetAddress}${defaultAddress.apartment?.isNotEmpty == true ? ', ${defaultAddress.apartment}' : ''}',
                'city': defaultAddress.city,
                'country': '',
              },
              paymentMethod: 'VISA **** 4421',
            );

            await orderActions.clearCart();

            if (context.mounted) {
              Navigator.pushReplacementNamed(
                context,
                '/order_confirmation',
                arguments: {
                  'orderId': orderId,
                  'total': totals.total,
                },
              );
            }
          } catch (e) {
            if (context.mounted) ErrorHandler.showSnackBar(context, e);
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
          disabledBackgroundColor: Colors.transparent,
        ),
        child: Text(
          hasAddress ? 'PLACE ORDER SECURELY' : 'ADD SHIPPING ADDRESS',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}
