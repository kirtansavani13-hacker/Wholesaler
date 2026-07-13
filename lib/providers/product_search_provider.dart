import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/product.dart';
import '../models/price.dart';
import '../models/wholesaler.dart';

class ProductSearchProvider extends ChangeNotifier {
  Product? _selectedProduct;
  List<Product> _allProducts = [];
  List<Price> _allPrices = [];

  Product? get selectedProduct => _selectedProduct;
  List<Product> get allProducts => _allProducts;
  List<Price> get allPrices => _allPrices;

  ProductSearchProvider() {
    _loadInitialProducts();
  }

  Future<void> _loadInitialProducts() async {
    try {
      final supabase = Supabase.instance.client;
      
      final productsRes = await supabase.from('products').select('*');
      _allProducts = (productsRes as List).map((e) => Product.fromJson(e)).toList();

      final pricesRes = await supabase.from('prices').select('*, wholesalers(*)');
      _allPrices = (pricesRes as List).map((e) {
        final price = Price.fromJson(e);
        if (e['wholesalers'] != null) {
          price.wholesaler = Wholesaler.fromJson(e['wholesalers']);
        }
        return price;
      }).toList();
      
      notifyListeners();
    } catch (e) {
      print('Error loading products or prices: $e');
    }
  }

  void selectProduct(Product? product) {
    _selectedProduct = product;
    notifyListeners();
  }

  Future<void> search(String query) async {
    if (query.trim().isEmpty) {
      await _loadInitialProducts();
      return;
    }
    
    try {
      final supabase = Supabase.instance.client;
      final productsRes = await supabase
          .from('products')
          .select('*')
          .ilike('name', '%$query%');
          
      _allProducts = (productsRes as List).map((e) => Product.fromJson(e)).toList();
      notifyListeners();
    } catch (e) {
      print('Search error: $e');
    }
  }
}
