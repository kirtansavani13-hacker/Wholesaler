import 'package:cloud_firestore/cloud_firestore.dart';

class Wholesaler {
  final String id;
  final String name;
  final String phone;
  final String email;
  final String address;
  final GeoPoint location;
  final DateTime createdAt;
  final DateTime updatedAt;

  Wholesaler({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.address,
    required this.location,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Wholesaler.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return Wholesaler(
      id: doc.id,
      name: data['name'] ?? '',
      phone: data['phone'] ?? '',
      email: data['email'] ?? '',
      address: data['address'] ?? '',
      location: data['location'] as GeoPoint? ?? const GeoPoint(22.3072, 70.8022), // Rajkot, Gujarat default
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'phone': phone,
      'email': email,
      'address': address,
      'location': location,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }
}
