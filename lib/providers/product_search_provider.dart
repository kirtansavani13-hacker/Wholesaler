import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/firestore_service.dart';

class ProductSearchProvider extends ChangeNotifier {
  final FirestoreService _firestoreService;

  Product? _selectedProduct;
  List<Product> _allProducts = [];

  Product? get selectedProduct => _selectedProduct;
  List<Product> get allProducts => _allProducts;

  ProductSearchProvider({FirestoreService? firestoreService})
      : _firestoreService = firestoreService ?? FirestoreService() {
    // Keep local cache of products updated from Firestore stream
    _firestoreService.streamProducts().listen((products) {
      _allProducts = products;
      notifyListeners();
    });
  }

  /// Sets the currently selected product for searching wholesalers and prices
  void selectProduct(Product? product) {
    _selectedProduct = product;
    notifyListeners();
  }

  /// Fetches matching products matching query for TypeAhead fields
  Future<List<Product>> getSuggestions(String query) async {
    if (query.trim().isEmpty) {
      return _allProducts.take(10).toList();
    }
    return await _firestoreService.searchProducts(query);
  }
}
