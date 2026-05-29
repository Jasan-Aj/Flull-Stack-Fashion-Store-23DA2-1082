import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/address_model.dart';
import '../services/firestore_service.dart';

/// Addresses stream for current user (from sub-collection)
final addressesProvider = StreamProvider<List<Address>>((ref) {
  return FirestoreService().getAddressesStream().map(
    (snapshot) => snapshot.docs
        .map((doc) => Address.fromFirestore(doc))
        .toList(),
  );
});

/// Default address (primary or first)
final defaultAddressProvider = Provider<Address?>((ref) {
  final addresses = ref.watch(addressesProvider).value ?? [];
  try {
    return addresses.firstWhere((a) => a.isPrimary);
  } catch (_) {
    return addresses.isNotEmpty ? addresses.first : null;
  }
});

/// Mutation methods for address operations
final addressActionsProvider = Provider<AddressActions>((ref) {
  return AddressActions(FirestoreService());
});

class AddressActions {
  final FirestoreService _service;

  AddressActions(this._service);

  Future<void> saveAddress(Map<String, dynamic> addressData) {
    return _service.saveAddress(addressData);
  }

  Future<void> deleteAddress(String addressId) {
    return _service.deleteAddress(addressId);
  }

  Future<void> setPrimaryAddress(String addressId) {
    return _service.setPrimaryAddress(addressId);
  }
}
