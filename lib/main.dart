import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'core/theme.dart';
import 'firebase_options.dart';
import 'screens/splash_onboarding.dart';
import 'screens/login.dart';
import 'screens/signup.dart';
import 'screens/setup_personal_info.dart';
import 'screens/setup_shipping_address.dart';
import 'screens/setup_payment.dart';
import 'screens/home.dart';
import 'screens/cart.dart';
import 'screens/checkout.dart';
import 'screens/shop.dart';
import 'screens/profile.dart';
import 'screens/orders.dart';
import 'screens/order_confirmation.dart';
import 'screens/order_details.dart';
import 'screens/wishlist.dart';
import 'screens/product_details.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const ProviderScope(child: StitchApp()));
}

class StitchApp extends StatelessWidget {
  const StitchApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LAVE',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashOnboardingScreen(),
        '/login': (context) => const LoginScreen(),
        '/signup': (context) => const SignupScreen(),
        '/setup_personal': (context) => const SetupPersonalInfoScreen(),
        '/setup_shipping': (context) {
          final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
          final isCheckoutFlow = args?['isCheckoutFlow'] as bool? ?? false;
          return SetupShippingAddressScreen(isCheckoutFlow: isCheckoutFlow);
        },
        '/setup_payment': (context) => const SetupPaymentScreen(),
        '/home': (context) => const HomeScreen(),
        '/cart': (context) => const CartScreen(),
        '/checkout': (context) => const CheckoutScreen(),
        '/shop': (context) => const ShopScreen(),
        '/profile': (context) => const ProfileScreen(),
        '/orders': (context) => const OrdersScreen(),
        '/order_confirmation': (context) => const OrderConfirmationScreen(),
        '/order_details': (context) => OrderDetailsScreen(
          orderId: ModalRoute.of(context)!.settings.arguments as String,
        ),
        '/wishlist': (context) => const WishlistScreen(),
        '/product_details': (context) => ProductDetailsScreen(
          productId: ModalRoute.of(context)!.settings.arguments as String,
        ),
      },
    );
  }
}
