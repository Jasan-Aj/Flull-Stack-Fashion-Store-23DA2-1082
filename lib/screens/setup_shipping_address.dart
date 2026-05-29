import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme.dart';
import '../models/address_model.dart';
import '../providers/address_provider.dart';
import '../utils/error_handler.dart';
import '../widgets/glass_card.dart';
import '../widgets/global_app_bar.dart';

class SetupShippingAddressScreen extends ConsumerStatefulWidget {
  final bool isCheckoutFlow;

  const SetupShippingAddressScreen({super.key, this.isCheckoutFlow = false});

  @override
  ConsumerState<SetupShippingAddressScreen> createState() =>
      _SetupShippingAddressScreenState();
}

class _SetupShippingAddressScreenState
    extends ConsumerState<SetupShippingAddressScreen> {
  final _nameController = TextEditingController();
  final _streetController = TextEditingController();
  final _apartmentController = TextEditingController();
  final _cityController = TextEditingController();
  final _postalController = TextEditingController();
  final _phoneController = TextEditingController();
  bool _isPrimary = false;
  bool _isAdding = false;
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _streetController.dispose();
    _apartmentController.dispose();
    _cityController.dispose();
    _postalController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _saveAddress() async {
    if (_nameController.text.trim().isEmpty ||
        _streetController.text.trim().isEmpty ||
        _cityController.text.trim().isEmpty) {
      if (mounted) {
        ErrorHandler.showSnackBarMessage(
          context,
          'Please fill in all required fields',
        );
      }
      return;
    }

    setState(() => _isSaving = true);
    try {
      await ref.read(addressActionsProvider).saveAddress({
        'name': _nameController.text.trim(),
        'streetAddress': _streetController.text.trim(),
        'apartment': _apartmentController.text.trim(),
        'city': _cityController.text.trim(),
        'postalCode': _postalController.text.trim(),
        'phoneNumber': _phoneController.text.trim(),
        'isPrimary': _isPrimary,
      });

      if (mounted) {
        ErrorHandler.showSuccessSnackBar(context, 'Address saved successfully');
        setState(() => _isAdding = false);
        _nameController.clear();
        _streetController.clear();
        _apartmentController.clear();
        _cityController.clear();
        _postalController.clear();
        _phoneController.clear();
        _isPrimary = false;
      }
    } catch (e) {
      if (mounted) ErrorHandler.showSnackBar(context, e);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _setPrimary(String addressId) async {
    try {
      await ref.read(addressActionsProvider).setPrimaryAddress(addressId);
    } catch (e) {
      if (mounted) ErrorHandler.showSnackBar(context, e);
    }
  }

  Future<void> _deleteAddress(String addressId) async {
    try {
      await ref.read(addressActionsProvider).deleteAddress(addressId);
    } catch (e) {
      if (mounted) ErrorHandler.showSnackBar(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final addressesAsync = ref.watch(addressesProvider);

    return Scaffold(
      appBar: GlobalAppBar(
        title: 'SHIPPING ADDRESS',
        showBack: true,
        onBack: widget.isCheckoutFlow
            ? () => Navigator.pushReplacementNamed(context, '/checkout')
            : null,
      ),
      extendBodyBehindAppBar: true,
      backgroundColor: const Color(0xFFFDF8F8),
      body: Stack(
        children: [
          Positioned(
            top: -100,
            right: -100,
            child: _buildAmbientCircle(300, const Color(0xFFCFFAFE)),
          ),
          Positioned(
            bottom: -100,
            left: -100,
            child: _buildAmbientCircle(250, const Color(0xFFE0E7FF)),
          ),

          SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Shipping Address',
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                        fontFamily: 'Noto Serif',
                        fontSize: 48,
                        fontWeight: FontWeight.w300,
                      ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Manage your shipping destinations for seamless delivery.',
                  style: TextStyle(color: Colors.black54, fontSize: 16, height: 1.6),
                ),
                const SizedBox(height: 32),

                // Saved addresses list
                addressesAsync.when(
                  data: (addresses) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (addresses.isNotEmpty) ...[
                        Text(
                          'SAVED ADDRESSES (${addresses.length})',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2,
                            color: Colors.black45,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ...addresses.map((address) =>
                            _buildAddressCard(context, address)),
                        const SizedBox(height: 24),
                      ],
                    ],
                  ),
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (err, _) => const SizedBox.shrink(),
                ),

                // Add new address form
                if (_isAdding) _buildAddAddressForm(context),

                // Add new address button
                if (!_isAdding)
                  GestureDetector(
                    onTap: () => setState(() => _isAdding = true),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: Colors.black.withOpacity(0.1),
                          style: BorderStyle.solid,
                        ),
                        borderRadius: BorderRadius.circular(32),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add, color: Colors.black.withOpacity(0.4)),
                          const SizedBox(width: 8),
                          Text(
                            'ADD NEW ADDRESS',
                            style: TextStyle(
                              color: Colors.black.withOpacity(0.4),
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                              letterSpacing: 2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                const SizedBox(height: 48),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddressCard(BuildContext context, Address address) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Text(
                      address.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    if (address.isPrimary) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.cyan.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.cyan.shade200),
                        ),
                        child: Text(
                          'DEFAULT',
                          style: TextStyle(
                            fontSize: 8,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                            color: Colors.cyan.shade700,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                Row(
                  children: [
                    if (!address.isPrimary)
                      GestureDetector(
                        onTap: () => _setPrimary(address.id),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.radio_button_unchecked,
                            size: 18,
                            color: Colors.black.withOpacity(0.3),
                          ),
                        ),
                      ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () => _deleteAddress(address.id),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.delete_outline,
                          size: 18,
                          color: Colors.red,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              address.streetAddress,
              style: const TextStyle(color: Colors.black54, fontSize: 14),
            ),
            if (address.apartment != null && address.apartment!.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                address.apartment!,
                style: const TextStyle(color: Colors.black45, fontSize: 13),
              ),
            ],
            Text(
              '${address.city}${address.postalCode.isNotEmpty ? ', ${address.postalCode}' : ''}',
              style: const TextStyle(color: Colors.black54, fontSize: 14),
            ),
            if (address.phoneNumber != null && address.phoneNumber!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                address.phoneNumber!,
                style: const TextStyle(color: Colors.black45, fontSize: 13),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAddAddressForm(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(24),
      borderRadius: 24,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'NEW ADDRESS',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                  color: Colors.black45,
                ),
              ),
              GestureDetector(
                onTap: () => setState(() => _isAdding = false),
                child: const Icon(Icons.close, size: 20, color: Colors.black38),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildInputField('FULL NAME', _nameController),
          const SizedBox(height: 16),
          _buildInputField('STREET ADDRESS', _streetController),
          const SizedBox(height: 16),
          _buildInputField('APARTMENT, SUITE, ETC. (OPTIONAL)', _apartmentController),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _buildInputField('CITY', _cityController)),
              const SizedBox(width: 12),
              Expanded(
                child: _buildInputField('POSTAL CODE', _postalController),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildInputField('PHONE NUMBER', _phoneController),
          const SizedBox(height: 16),
          Row(
            children: [
              GestureDetector(
                onTap: () => setState(() => _isPrimary = !_isPrimary),
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    gradient: _isPrimary ? AppColors.iridescent : null,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _isPrimary
                          ? Colors.transparent
                          : Colors.black.withOpacity(0.2),
                    ),
                  ),
                  child: _isPrimary
                      ? const Icon(Icons.check, color: Colors.white, size: 14)
                      : null,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Set as primary shipping address',
                style: TextStyle(color: Colors.black54, fontSize: 14),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Container(
            width: double.infinity,
            height: 56,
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
              onPressed: _isSaving ? null : _saveAddress,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(32),
                ),
              ),
              child: _isSaving
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text(
                      'SAVE ADDRESS',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputField(String label, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 16, bottom: 8),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
              color: Colors.black45,
            ),
          ),
        ),
        TextField(
          controller: controller,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white.withOpacity(0.3),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(32),
              borderSide:
                  BorderSide(color: Colors.black.withOpacity(0.2)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(32),
              borderSide:
                  BorderSide(color: Colors.black.withOpacity(0.2)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(32),
              borderSide:
                  BorderSide(color: Colors.black.withOpacity(0.4)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAmbientCircle(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }
}
