import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme.dart';
import '../providers/user_provider.dart';
import '../utils/error_handler.dart';
import '../widgets/glass_card.dart';
import '../widgets/global_app_bar.dart';

class SetupPersonalInfoScreen extends ConsumerStatefulWidget {
  const SetupPersonalInfoScreen({super.key});

  @override
  ConsumerState<SetupPersonalInfoScreen> createState() => _SetupPersonalInfoScreenState();
}

class _SetupPersonalInfoScreenState extends ConsumerState<SetupPersonalInfoScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _dobController = TextEditingController();
  bool _isLoading = false;
  bool _initialized = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _dobController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _isLoading = true);
    try {
      final userId = ref.read(currentUserIdProvider);
      if (userId == null) throw Exception('Not authenticated');

      await ref.read(authActionsProvider).updateProfile(
        userId: userId,
        name: _nameController.text.trim(),
        phoneNumber: _phoneController.text.trim(),
        dateOfBirth: _dobController.text.trim(),
      );
      if (mounted) {
        ErrorHandler.showSuccessSnackBar(context, 'Profile updated successfully');
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) ErrorHandler.showSnackBar(context, e);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(userProvider);
    
    if (!_initialized && userAsync.value != null) {
      final user = userAsync.value!;
      _nameController.text = user.name;
      _phoneController.text = user.phoneNumber ?? '';
      _dobController.text = user.dateOfBirth ?? '';
      // Postpone setting _initialized to true to next frame to avoid state updates during build phase
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _initialized = true;
      });
    }

    return Scaffold(
      appBar: const GlobalAppBar(title: 'IDENTITY', showBack: true),
      extendBodyBehindAppBar: true,
      backgroundColor: const Color(0xFFFDF8F8),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 120),
            child: Column(
              children: [
                const SizedBox(height: 48),
                Text(
                  'Identity',
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                        fontFamily: 'Noto Serif',
                        fontSize: 48,
                        fontWeight: FontWeight.w300,
                      ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Update your personal details to maintain your curated experience.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black54, fontSize: 16),
                ),
                const SizedBox(height: 48),

                userAsync.when(
                  data: (user) => GlassCard(
                    padding: const EdgeInsets.all(32),
                    borderRadius: 40,
                    child: Column(
                      children: [
                        _buildInputField('FULL NAME', user?.name ?? '', Icons.person_outline,
                            controller: _nameController),
                        const SizedBox(height: 24),
                        _buildInputField('PHONE NUMBER', user?.phoneNumber ?? '', Icons.call_outlined,
                            controller: _phoneController),
                        const SizedBox(height: 24),
                        _buildInputField('DATE OF BIRTH', user?.dateOfBirth ?? '', Icons.calendar_today_outlined,
                            controller: _dobController,
                            readOnly: true,
                            onTap: () async {
                              final date = await showDatePicker(
                                context: context,
                                initialDate: DateTime(2000),
                                firstDate: DateTime(1900),
                                lastDate: DateTime.now(),
                              );
                              if (date != null) {
                                _dobController.text = "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
                              }
                            }),
                        const SizedBox(height: 40),

                        _buildSaveButton(context),
                      ],
                    ),
                  ),
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (err, _) => GlassCard(
                    padding: const EdgeInsets.all(32),
                    borderRadius: 40,
                    child: Column(
                      children: [
                        _buildInputField('FULL NAME', '', Icons.person_outline,
                            controller: _nameController),
                        const SizedBox(height: 24),
                        _buildInputField('PHONE NUMBER', '', Icons.call_outlined,
                            controller: _phoneController),
                        const SizedBox(height: 24),
                        _buildInputField('DATE OF BIRTH', '', Icons.calendar_today_outlined,
                            controller: _dobController,
                            readOnly: true,
                            onTap: () async {
                              final date = await showDatePicker(
                                context: context,
                                initialDate: DateTime(2000),
                                firstDate: DateTime(1900),
                                lastDate: DateTime.now(),
                              );
                              if (date != null) {
                                _dobController.text = "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
                              }
                            }),
                        const SizedBox(height: 40),
                        _buildSaveButton(context),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSaveButton(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 64,
      decoration: BoxDecoration(
        gradient: AppColors.iridescent,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF00F0FF).withOpacity(0.2),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: _isLoading ? null : _save,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
        ),
        child: _isLoading
            ? const SizedBox(
                width: 24, height: 24,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
              )
            : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('SAVE INFO', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 2)),
                  SizedBox(width: 8),
                  Icon(Icons.arrow_forward, color: Colors.white, size: 20),
                ],
              ),
      ),
    );
  }

  Widget _buildInputField(String label, String value, IconData icon,
      {required TextEditingController controller, VoidCallback? onTap, bool readOnly = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 16, bottom: 8),
          child: Text(
            label,
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 2, color: Colors.black45),
          ),
        ),
        TextField(
          controller: controller,
          onTap: onTap,
          readOnly: readOnly,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white.withOpacity(0.3),
            suffixIcon: Icon(icon, color: Colors.black26, size: 20),
            contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(32),
              borderSide: BorderSide(color: Colors.black.withOpacity(0.2)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(32),
              borderSide: BorderSide(color: Colors.black.withOpacity(0.2)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(32),
              borderSide: BorderSide(color: Colors.black.withOpacity(0.4)),
            ),
          ),
        ),
      ],
    );
  }
}
