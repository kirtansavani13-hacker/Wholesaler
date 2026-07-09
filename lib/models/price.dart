import 'package:cloud_firestore/cloud_firestore.dart';
import 'wholesaler.dart';

class Price {
  final String id;
  final DocumentReference wholesalerRef;
  final DocumentReference productRef;
  final double price;
  final String unit;
  final DateTime lastUpdated;

  // Optional joined data
  final Wholesaler? wholesaler;

  Price({
    required this.id,
    required this.wholesalerRef,
    required this.productRef,
    required this.price,
    required this.unit,
    required this.lastUpdated,
    this.wholesaler,
  });

  factory Price.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return Price(
      id: doc.id,
      wholesalerRef: data['wholesalerId'] as DocumentReference,
      productRef: data['productId'] as DocumentReference,
      price: (data['price'] as num?)?.toDouble() ?? 0.0,
      unit: data['unit'] ?? '',
      lastUpdated: (data['lastUpdated'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'wholesalerId': wholesalerRef,
      'productId': productRef,
      'price': price,
      'unit': unit,
      'lastUpdated': Timestamp.fromDate(lastUpdated),
    };
  }

  Price copyWith({
    String? id,
    DocumentReference? wholesalerRef,
    DocumentReference? productRef,
    double? price,
    String? unit,
    DateTime? lastUpdated,
    Wholesaler? wholesaler,
  }) {
    return Price(
      id: id ?? this.id,
      wholesalerRef: wholesalerRef ?? this.wholesalerRef,
      productRef: productRef ?? this.productRef,
      price: price ?? this.price,
      unit: unit ?? this.unit,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      wholesaler: wholesaler ?? this.wholesaler,
    );
  }
}
