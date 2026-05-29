import 'package:cloud_firestore/cloud_firestore.dart';

class Address {
  final String id;
  final String? userId;
  final String name;
  final String streetAddress;
  final String? apartment;
  final String city;
  final String? stateRegion;
  final String postalCode;
  final String country;
  final String? phoneNumber;
  final bool isPrimary;
  final DateTime? createdAt;

  const Address({
    required this.id,
    this.userId,
    this.name = '',
    this.streetAddress = '',
    this.apartment,
    this.city = '',
    this.stateRegion,
    this.postalCode = '',
    this.country = '',
    this.phoneNumber,
    this.isPrimary = false,
    this.createdAt,
  });

  factory Address.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Address.fromMap(data, doc.id);
  }

  factory Address.fromMap(Map<String, dynamic> data, String id) {
    return Address(
      id: id,
      userId: data['userId'] as String?,
      name: data['name'] as String? ?? '',
      streetAddress: data['streetAddress'] as String? ?? '',
      apartment: data['apartment'] as String?,
      city: data['city'] as String? ?? '',
      stateRegion: data['stateRegion'] as String?,
      postalCode: data['postalCode'] as String? ?? '',
      country: data['country'] as String? ?? '',
      phoneNumber: data['phoneNumber'] as String?,
      isPrimary: data['isPrimary'] as bool? ?? false,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      if (userId != null) 'userId': userId,
      'name': name,
      'streetAddress': streetAddress,
      if (apartment != null) 'apartment': apartment,
      'city': city,
      if (stateRegion != null) 'stateRegion': stateRegion,
      'postalCode': postalCode,
      'country': country,
      if (phoneNumber != null) 'phoneNumber': phoneNumber,
      'isPrimary': isPrimary,
    };
  }

  String get formattedAddress {
    final parts = <String>[name, streetAddress];
    if (apartment != null && apartment!.isNotEmpty) {
      parts.add(apartment!);
    }
    parts.add(city);
    if (stateRegion != null && stateRegion!.isNotEmpty) {
      parts.add(stateRegion!);
    }
    parts.add('$postalCode $country');
    return parts.join(',\n');
  }
}
