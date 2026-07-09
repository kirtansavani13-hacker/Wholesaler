import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../models/product.dart';
import '../models/wholesaler.dart';
import '../models/price.dart';
import 'mock_data.dart';

class FirestoreService {
  FirebaseFirestore? get _db => Firebase.apps.isNotEmpty ? FirebaseFirestore.instance : null;

  static List<Product> _mockProducts = initialMockProducts;
  static List<Wholesaler> _mockWholesalers = initialMockWholesalers;
  static List<Price> _mockPrices = initialMockPrices;

  static final StreamController<List<Product>> _productsController = StreamController<List<Product>>.broadcast();
  static final StreamController<List<Price>> _pricesController = StreamController<List<Price>>.broadcast();

  // Cache list of products to allow fast type-ahead search
  Stream<List<Product>> streamProducts() {
    if (Firebase.apps.isEmpty) {
      Timer.run(() => _productsController.add(_mockProducts));
      return _productsController.stream;
    }
    return _db!.collection('products').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => Product.fromFirestore(doc)).toList();
    });
  }

  Stream<List<Price>> streamAllPrices() {
    if (Firebase.apps.isEmpty) {
      Timer.run(() => _pricesController.add(_mockPrices));
      return _pricesController.stream;
    }
    return _db!.collection('prices').snapshots().asyncMap((pricesSnapshot) async {
      final List<Price> joinedPrices = [];
      for (final doc in pricesSnapshot.docs) {
        try {
          final price = Price.fromFirestore(doc);
          final wholesalerDoc = await price.wholesalerRef.get();
          if (wholesalerDoc.exists) {
            final wholesaler = Wholesaler.fromFirestore(wholesalerDoc);
            joinedPrices.add(price.copyWith(wholesaler: wholesaler));
          }
        } catch (e) {
          print("Error fetching wholesaler for price: $e");
        }
      }
      return joinedPrices;
    });
  }

  void setMockData({
    required List<Product> products,
    required List<Wholesaler> wholesalers,
    required List<Price> prices,
  }) {
    _mockProducts = products;
    _mockWholesalers = wholesalers;
    _mockPrices = prices;
    _productsController.add(_mockProducts);
    _pricesController.add(_mockPrices);
  }

  /// Searches products in Firestore that start with the query text (case-insensitive simulation)
  Future<List<Product>> searchProducts(String query) async {
    if (Firebase.apps.isEmpty) {
      if (query.trim().isEmpty) return [];
      final searchKey = query.toLowerCase().trim();
      return _mockProducts
          .where((product) => product.name.toLowerCase().contains(searchKey))
          .toList();
    }

    if (query.trim().isEmpty) return [];

    final searchKey = query.toLowerCase().trim();
    final snapshot = await _db!.collection('products').get();
    
    // Perform in-memory filter to support case-insensitive and substring search
    return snapshot.docs
        .map((doc) => Product.fromFirestore(doc))
        .where((product) => product.name.toLowerCase().contains(searchKey))
        .toList();
  }

  /// Streams prices for a specific product and joins each price with its wholesaler details
  Stream<List<Price>> streamPricesForProduct(String productId) {
    if (Firebase.apps.isEmpty) {
      Timer.run(() => _pricesController.add(_mockPrices));
      return _pricesController.stream.map((list) => list.where((p) => p.productRef.id == productId).toList());
    }

    final productRef = _db!.collection('products').doc(productId);
    
    return _db!
        .collection('prices')
        .where('productId', isEqualTo: productRef)
        .snapshots()
        .asyncMap((pricesSnapshot) async {
          final List<Price> joinedPrices = [];
          
          for (final doc in pricesSnapshot.docs) {
            try {
              final price = Price.fromFirestore(doc);
              // Fetch wholesaler referenced document (automatic cache lookup if offline)
              final wholesalerDoc = await price.wholesalerRef.get();
              if (wholesalerDoc.exists) {
                final wholesaler = Wholesaler.fromFirestore(wholesalerDoc);
                joinedPrices.add(price.copyWith(wholesaler: wholesaler));
              }
            } catch (e) {
              // Gracefully handle or log parsing/fetch issues for a single record
              print("Error fetching wholesaler for price ${doc.id}: $e");
            }
          }
          return joinedPrices;
        });
  }

  /// Checks if a given user UID exists in the /admins collection
  Future<bool> checkIfAdmin(String uid) async {
    if (Firebase.apps.isEmpty) {
      return true;
    }
    try {
      final doc = await _db!.collection('admins').doc(uid).get();
      return doc.exists;
    } catch (e) {
      return false;
    }
  }

  /// Adds a new product to the global products collection (for convenience in admin form)
  Future<Product> addProduct(String name, String? description) async {
    final cleanedName = name.trim();
    if (Firebase.apps.isEmpty) {
      final existingIndex = _mockProducts.indexWhere(
        (p) => p.name.trim().toLowerCase() == cleanedName.toLowerCase(),
      );
      if (existingIndex != -1) {
        return _mockProducts[existingIndex];
      }
      final product = Product(id: 'p${_mockProducts.length + 1}', name: cleanedName, description: description);
      _mockProducts.add(product);
      _productsController.add(_mockProducts);
      return product;
    }
    
    final querySnapshot = await _db!
        .collection('products')
        .where('name', isEqualTo: cleanedName)
        .get();
    if (querySnapshot.docs.isNotEmpty) {
      return Product.fromFirestore(querySnapshot.docs.first);
    }

    final docRef = _db!.collection('products').doc();
    final product = Product(id: docRef.id, name: cleanedName, description: description);
    await docRef.set(product.toFirestore());
    return product;
  }

  /// Adds a new Wholesaler and its associated product prices in a batch
  Future<void> addWholesaler({
    required String name,
    required String phone,
    required String email,
    required String address,
    required GeoPoint location,
    required List<Map<String, dynamic>> productOfferings, // contains 'productId', 'price', 'unit'
  }) async {
    if (Firebase.apps.isEmpty) {
      final wId = 'w${_mockWholesalers.length + 1}';
      final wholesaler = Wholesaler(
        id: wId,
        name: name,
        phone: phone,
        email: email,
        address: address,
        location: location,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      _mockWholesalers.add(wholesaler);

      for (final offering in productOfferings) {
        final price = Price(
          id: 'pr${_mockPrices.length + 1}',
          wholesalerRef: _FakeDocRef('wholesalers/$wId'),
          productRef: _FakeDocRef('products/${offering['productId']}'),
          price: offering['price'],
          unit: offering['unit'],
          lastUpdated: DateTime.now(),
          wholesaler: wholesaler,
        );
        _mockPrices.add(price);
      }
      _pricesController.add(_mockPrices);
      return;
    }

    final batch = _db!.batch();

    // Create wholesaler doc
    final wholesalerRef = _db!.collection('wholesalers').doc();
    final now = DateTime.now();
    
    final wholesalerData = {
      'name': name,
      'phone': phone,
      'email': email,
      'address': address,
      'location': location,
      'createdAt': Timestamp.fromDate(now),
      'updatedAt': Timestamp.fromDate(now),
    };
    batch.set(wholesalerRef, wholesalerData);

    // Create price docs
    for (final offering in productOfferings) {
      final priceRef = _db!.collection('prices').doc();
      final productRef = _db!.collection('products').doc(offering['productId']);
      
      final priceData = {
        'wholesalerId': wholesalerRef,
        'productId': productRef,
        'price': offering['price'],
        'unit': offering['unit'],
        'lastUpdated': Timestamp.fromDate(now),
      };
      batch.set(priceRef, priceData);
    }

    await batch.commit();
  }

  /// Updates an existing Wholesaler and updates/replaces its price offerings
  Future<void> updateWholesaler({
    required String wholesalerId,
    required String name,
    required String phone,
    required String email,
    required String address,
    required GeoPoint location,
    required List<Map<String, dynamic>> productOfferings,
  }) async {
    if (Firebase.apps.isEmpty) {
      final index = _mockWholesalers.indexWhere((w) => w.id == wholesalerId);
      if (index != -1) {
        final wholesaler = Wholesaler(
          id: wholesalerId,
          name: name,
          phone: phone,
          email: email,
          address: address,
          location: location,
          createdAt: _mockWholesalers[index].createdAt,
          updatedAt: DateTime.now(),
        );
        _mockWholesalers[index] = wholesaler;

        // Remove old prices for this wholesaler
        _mockPrices.removeWhere((p) => p.wholesalerRef.id == wholesalerId);

        // Add new prices
        for (final offering in productOfferings) {
          final price = Price(
            id: 'pr${_mockPrices.length + 1}',
            wholesalerRef: _FakeDocRef('wholesalers/$wholesalerId'),
            productRef: _FakeDocRef('products/${offering['productId']}'),
            price: offering['price'],
            unit: offering['unit'],
            lastUpdated: DateTime.now(),
            wholesaler: wholesaler,
          );
          _mockPrices.add(price);
        }
        _pricesController.add(_mockPrices);
      }
      return;
    }

    final batch = _db!.batch();
    final now = DateTime.now();

    // Update wholesaler doc
    final wholesalerRef = _db!.collection('wholesalers').doc(wholesalerId);
    final wholesalerData = {
      'name': name,
      'phone': phone,
      'email': email,
      'address': address,
      'location': location,
      'updatedAt': Timestamp.fromDate(now),
    };
    batch.update(wholesalerRef, wholesalerData);

    // Delete existing prices for this wholesaler
    final pricesSnapshot = await _db!
        .collection('prices')
        .where('wholesalerId', isEqualTo: wholesalerRef)
        .get();
        
    for (final doc in pricesSnapshot.docs) {
      batch.delete(doc.reference);
    }

    // Insert new price offerings
    for (final offering in productOfferings) {
      final priceRef = _db!.collection('prices').doc();
      final productRef = _db!.collection('products').doc(offering['productId']);
      
      final priceData = {
        'wholesalerId': wholesalerRef,
        'productId': productRef,
        'price': offering['price'],
        'unit': offering['unit'],
        'lastUpdated': Timestamp.fromDate(now),
      };
      batch.set(priceRef, priceData);
    }

    await batch.commit();
  }

  /// Deletes a wholesaler and all associated prices
  Future<void> deleteWholesaler(String wholesalerId) async {
    if (Firebase.apps.isEmpty) {
      _mockWholesalers.removeWhere((w) => w.id == wholesalerId);
      _mockPrices.removeWhere((p) => p.wholesalerRef.id == wholesalerId);
      _pricesController.add(_mockPrices);
      return;
    }

    final batch = _db!.batch();
    final wholesalerRef = _db!.collection('wholesalers').doc(wholesalerId);

    // Delete wholesaler
    batch.delete(wholesalerRef);

    // Delete prices
    final pricesSnapshot = await _db!
        .collection('prices')
        .where('wholesalerId', isEqualTo: wholesalerRef)
        .get();

    for (final doc in pricesSnapshot.docs) {
      batch.delete(doc.reference);
    }

    await batch.commit();
  }

  /// Fetches all price offerings for a single wholesaler (useful when pre-filling edits)
  Future<List<Price>> fetchPricesForWholesaler(String wholesalerId) async {
    if (Firebase.apps.isEmpty) {
      return _mockPrices.where((p) => p.wholesalerRef.id == wholesalerId).toList();
    }

    final wholesalerRef = _db!.collection('wholesalers').doc(wholesalerId);
    final snapshot = await _db!
        .collection('prices')
        .where('wholesalerId', isEqualTo: wholesalerRef)
        .get();
    return snapshot.docs.map((doc) => Price.fromFirestore(doc)).toList();
  }
}

class _FakeDocRef implements DocumentReference<Map<String, dynamic>> {
  @override
  final String path;
  _FakeDocRef(this.path);

  @override
  String get id => path.split('/').last;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
