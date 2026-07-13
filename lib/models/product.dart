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

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'],
      category: json['category'],
      imageUrl: json['image_url'] ?? json['imageUrl'],
      mrp: json['mrp'] != null ? (json['mrp'] as num).toDouble() : null,
      stock: json['stock'] as int?,
      hsn: json['hsn'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      if (description != null) 'description': description,
      if (category != null) 'category': category,
      if (imageUrl != null) 'image_url': imageUrl,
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
