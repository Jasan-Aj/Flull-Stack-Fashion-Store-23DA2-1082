import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme.dart';
import '../providers/user_provider.dart';
import '../widgets/glass_card.dart';
import '../widgets/bottom_nav_dock.dart';
import '../widgets/global_app_bar.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    final firebaseUser = authState.value;
    final userAsync = ref.watch(userProvider);

    return Scaffold(
      appBar: const GlobalAppBar(title: 'PROFILE'),
      extendBodyBehindAppBar: true,
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFE6E1F9), Colors.white],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),

          SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: kToolbarHeight + 80),
                Hero(
                  tag: 'profile_image',
                  child: GestureDetector(
                    onTap: () => _showProfilePicModal(context),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.black12, width: 2),
                      ),
                      child: CircleAvatar(
                        radius: 60,
                        backgroundColor: Colors.white.withOpacity(0.3),
                        child: _buildInitials(firebaseUser?.displayName ?? userAsync.value?.name ?? 'U'),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                userAsync.when(
                  data: (user) => Column(
                    children: [
                      Text(
                        user?.name ?? firebaseUser?.displayName ?? 'User',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold, letterSpacing: 1),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user?.email ?? firebaseUser?.email ?? '',
                        style: const TextStyle(color: Colors.black45, fontSize: 14),
                      ),
                    ],
                  ),
                  loading: () => Column(
                    children: [
                      Text(
                        firebaseUser?.displayName ?? 'User',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold, letterSpacing: 1),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        firebaseUser?.email ?? '',
                        style: const TextStyle(color: Colors.black45, fontSize: 14),
                      ),
                    ],
                  ),
                  error: (_, __) => Column(
                    children: [
                      Text(
                        firebaseUser?.displayName ?? 'User',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold, letterSpacing: 1),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        firebaseUser?.email ?? '',
                        style: const TextStyle(color: Colors.black45, fontSize: 14),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 40),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: GlassCard(
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      children: [
                        _buildMenuItem(context, Icons.person_outline, 'Personal Info', () => Navigator.pushNamed(context, '/setup_personal')),
                        _buildMenuItem(context, Icons.favorite_outline, 'Wishlist', () => Navigator.pushNamed(context, '/wishlist')),
                        _buildMenuItem(context, Icons.shopping_bag_outlined, 'My Orders', () => Navigator.pushNamed(context, '/orders')),
                        _buildMenuItem(context, Icons.location_on_outlined, 'Shipping Address', () => Navigator.pushNamed(context, '/setup_shipping')),
                        _buildMenuItem(context, Icons.payment_outlined, 'Payment Details', () => Navigator.pushNamed(context, '/setup_payment')),
                        _buildMenuItem(context, Icons.settings_outlined, 'Settings', () {}),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16),
                          child: Divider(color: Colors.black12),
                        ),
                        _buildMenuItem(context, Icons.logout, 'Logout', () => _logout(context, ref), isDestructive: true),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 160),
              ],
            ),
          ),

          const BottomNavDock(activeIndex: 4),
        ],
      ),
    );
  }

  Widget _buildInitials(String name) {
    final parts = name.trim().split(' ');
    String initials;
    if (parts.length >= 2) {
      initials = '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    } else {
      initials = name.isNotEmpty ? name[0].toUpperCase() : 'U';
    }
    return Text(
      initials,
      style: const TextStyle(fontSize: 36, color: Colors.black45, fontWeight: FontWeight.w300),
    );
  }

  void _showProfilePicModal(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
        contentPadding: const EdgeInsets.all(32),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.05),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.camera_alt_outlined, size: 36, color: Colors.black45),
            ),
            const SizedBox(height: 24),
            const Text(
              'Edit Profile Picture',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            const Text(
              'this option not available',
              style: TextStyle(color: Colors.black45, fontSize: 14),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
                child: const Text('OK'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(authActionsProvider).signOut();
      if (context.mounted) {
        Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Failed to log out'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Widget _buildMenuItem(BuildContext context, IconData icon, String title, VoidCallback onTap, {bool isDestructive = false}) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isDestructive ? Colors.red.withOpacity(0.05) : Colors.black.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: isDestructive ? Colors.red : Colors.black87, size: 20),
      ),
      title: Text(title, style: TextStyle(color: isDestructive ? Colors.red : Colors.black87, fontWeight: FontWeight.w500, fontSize: 15)),
      trailing: const Icon(Icons.chevron_right, size: 20, color: Colors.black26),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    );
  }
}
