import 'wholesaler.dart';

class Price {
  final String id;
  final String wholesalerId;
  final String productId;
  final double price;
  final String unit;
  final DateTime lastUpdated;

  // Optional joined data
  Wholesaler? wholesaler;

  Price({
    required this.id,
    required this.wholesalerId,
    required this.productId,
    required this.price,
    required this.unit,
    required this.lastUpdated,
    this.wholesaler,
  });

  factory Price.fromJson(Map<String, dynamic> json) {
    return Price(
      id: json['id'] ?? '',
      wholesalerId: json['wholesaler_id'] ?? '',
      productId: json['product_id'] ?? '',
      price: json['price'] != null ? (json['price'] as num).toDouble() : 0.0,
      unit: json['unit'] ?? '',
      lastUpdated: json['updated_at'] != null ? DateTime.tryParse(json['updated_at']) ?? DateTime.now() : DateTime.now(),
      wholesaler: json['wholesaler'] != null ? Wholesaler.fromJson(json['wholesaler']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'wholesaler_id': wholesalerId,
      'product_id': productId,
      'price': price,
      'unit': unit,
      'updated_at': lastUpdated.toIso8601String(),
    };
  }

  Price copyWith({
    String? id,
    String? wholesalerId,
    String? productId,
    double? price,
    String? unit,
    DateTime? lastUpdated,
    Wholesaler? wholesaler,
  }) {
    return Price(
      id: id ?? this.id,
      wholesalerId: wholesalerId ?? this.wholesalerId,
      productId: productId ?? this.productId,
      price: price ?? this.price,
      unit: unit ?? this.unit,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      wholesaler: wholesaler ?? this.wholesaler,
    );
  }
}
