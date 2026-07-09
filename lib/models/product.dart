import 'package:cloud_firestore/cloud_firestore.dart';

class Product {
  final String id;
  final String name;
  final String? description;
  final String? category;
  final String? imageUrl;
  final double? mrp;
  final int? stock;
  final String? hsn;

  Product({
    required this.id,
    required this.name,
    this.description,
    this.category,
    this.imageUrl,
    this.mrp,
    this.stock,
    this.hsn,
  });

  factory Product.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return Product(
      id: doc.id,
      name: data['name'] ?? '',
      description: data['description'],
      category: data['category'],
      imageUrl: data['imageUrl'],
      mrp: data['mrp'] != null ? (data['mrp'] as num).toDouble() : null,
      stock: data['stock'] as int?,
      hsn: data['hsn'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      if (description != null) 'description': description,
      if (category != null) 'category': category,
      if (imageUrl != null) 'imageUrl': imageUrl,
      if (mrp != null) 'mrp': mrp,
      if (stock != null) 'stock': stock,
      if (hsn != null) 'hsn': hsn,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Product && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
