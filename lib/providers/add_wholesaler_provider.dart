import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/wholesaler.dart';
import '../models/price.dart';
import '../models/product.dart';
import '../services/geocoding_service.dart';

class AddWholesalerProvider extends ChangeNotifier {
  bool _isLoading = false;
  List<Map<String, dynamic>> _offerings = [];

  bool get isLoading => _isLoading;
  List<Map<String, dynamic>> get offerings => _offerings;

  void clearOfferings() {
    _offerings = [];
    notifyListeners();
  }

  void prefillFromWholesaler(Wholesaler wholesaler, List<Price> prices, List<Product> allProducts) {
    _offerings = [];
    for (final price in prices) {
      final productId = price.productId;
      final product = allProducts.firstWhere(
        (p) => p.id == productId,
        orElse: () => Product(id: productId, name: 'Unknown Product'),
      );
      _offerings.add({
        'productId': productId,
        'productName': product.name,
        'price': price.price,
        'unit': price.unit,
      });
    }
    notifyListeners();
  }

  void addOffering(Product product, double price, String unit) {
    _offerings.removeWhere((item) => item['productId'] == product.id);
    _offerings.add({
      'productId': product.id,
      'productName': product.name,
      'price': price,
      'unit': unit,
    });
    notifyListeners();
  }

  void removeOffering(String productId) {
    _offerings.removeWhere((item) => item['productId'] == productId);
    notifyListeners();
  }

  Future<Product> addNewProduct(String name, String? description) async {
    _isLoading = true;
    notifyListeners();
    try {
      final res = await Supabase.instance.client.from('products').insert({
        'name': name,
        'normalized_name': name.toLowerCase().trim(),
        'description': description,
        'category': 'General',
      }).select().single();
      
      final product = Product.fromJson(res);
      _isLoading = false;
      notifyListeners();
      return product;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<String?> saveWholesaler({
    String? wholesalerId,
    required String name,
    required String phone,
    required String email,
    required String address,
  }) async {
    if (_offerings.isEmpty) {
      return "Please offer at least one product price.";
    }

    _isLoading = true;
    notifyListeners();

    try {
      final location = await GeocodingService.geocodeAddress(address);
      final supabase = Supabase.instance.client;

      String finalWholesalerId;

      if (wholesalerId != null) {
        await supabase.from('wholesalers').update({
          'name': name,
          'phone': phone,
          'email': email,
          'address': address,
          'latitude': location.latitude,
          'longitude': location.longitude,
        }).eq('id', wholesalerId);
        finalWholesalerId = wholesalerId;
      } else {
        final res = await supabase.from('wholesalers').insert({
          'name': name,
          'phone': phone,
          'email': email,
          'address': address,
          'latitude': location.latitude,
          'longitude': location.longitude,
        }).select().single();
        finalWholesalerId = res['id'];
      }

      for (var offering in _offerings) {
        await supabase.from('prices').upsert({
          'product_id': offering['productId'],
          'wholesaler_id': finalWholesalerId,
          'price': offering['price'],
          'unit': offering['unit'],
        }, onConflict: 'product_id, wholesaler_id');
      }

      _isLoading = false;
      clearOfferings();
      return null;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return e.toString();
    }
  }

  Future<String?> deleteWholesaler(String wholesalerId) async {
    _isLoading = true;
    notifyListeners();
    try {
      await Supabase.instance.client.from('wholesalers').delete().eq('id', wholesalerId);
      _isLoading = false;
      clearOfferings();
      notifyListeners();
      return null;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return e.toString();
    }
  }
}
