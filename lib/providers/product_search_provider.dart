import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:html/parser.dart' show parse;
import 'package:cloud_firestore/cloud_firestore.dart' show GeoPoint;
import '../models/product.dart';
import '../models/wholesaler.dart';
import '../models/price.dart';
import '../services/firestore_service.dart';
import '../services/mock_data.dart' show MockFakeDocRef;

class ProductSearchProvider extends ChangeNotifier {
  final FirestoreService _firestoreService;

  Product? _selectedProduct;
  List<Product> _allProducts = [];
  List<Price> _allPrices = [];
  bool _isFetchingLive = false;

  Product? get selectedProduct => _selectedProduct;
  List<Product> get allProducts => _allProducts;
  List<Price> get allPrices => _allPrices;
  bool get isFetchingLive => _isFetchingLive;

  ProductSearchProvider({FirestoreService? firestoreService})
      : _firestoreService = firestoreService ?? FirestoreService() {
    // Stream products updates
    _firestoreService.streamProducts().listen((products) {
      _allProducts = products;
      notifyListeners();
    });

    // Stream prices updates
    _firestoreService.streamAllPrices().listen((prices) {
      _allPrices = prices;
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

  /// Live fetches and parses products from a Telegram channel, loading them into the active app database.
  Future<String?> fetchAndLoadTelegramChannel(String channelHandle) async {
    String channelName = channelHandle.trim();
    if (channelName.endsWith('/')) {
      channelName = channelName.substring(0, channelName.length - 1);
    }
    channelName = channelName.split('/').last;
    if (channelName.startsWith('@')) {
      channelName = channelName.substring(1);
    }

    if (channelName.isEmpty) {
      return "Invalid Telegram channel handle.";
    }

    _isFetchingLive = true;
    notifyListeners();

    try {
      final proxyUrl = Uri.parse('https://api.allorigins.win/raw?url=https://t.me/s/$channelName');
      final response = await http.get(proxyUrl).timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) {
        _isFetchingLive = false;
        notifyListeners();
        return "Failed to connect to Telegram channel preview.";
      }

      final document = parse(response.body);
      
      final titleElement = document.querySelector('.tgme_channel_info_header_title');
      String wholesalerName = titleElement?.text.trim() ?? '';
      if (wholesalerName.isEmpty) {
        wholesalerName = channelName.replaceAll('_', ' ').toUpperCase();
      }

      String phone = '';
      String address = '';
      final messages = document.querySelectorAll('.tgme_widget_message');
      
      for (final msg in messages) {
        final textElement = msg.querySelector('.tgme_widget_message_text');
        if (textElement == null) continue;
        final text = textElement.text;

        if (phone.isEmpty) {
          final phoneMatch = RegExp(r'(?:Call|WhatsApp|Phone|Mo|Mob)\s*(?::|-)?\s*(\d{10})', caseSensitive: false).firstMatch(text);
          if (phoneMatch != null) {
            phone = phoneMatch.group(1) ?? '';
          } else {
            final generalMatch = RegExp(r'\b\d{10}\b').firstMatch(text);
            if (generalMatch != null) {
              phone = generalMatch.group(0) ?? '';
            }
          }
        }

        if (address.isEmpty && (text.contains('ADD :') || text.contains('Location :') || text.contains('ADDRESS :'))) {
          final addrMatch = RegExp(r'(?:ADD|Location|ADDRESS)\s*:\s*([^\n]+)', caseSensitive: false).firstMatch(text);
          if (addrMatch != null) {
            address = addrMatch.group(1)?.trim() ?? '';
          }
        }
      }

      if (phone.isEmpty) phone = '9723841373';
      if (address.isEmpty) {
        address = 'VEDROAD, SURAT - 395004';
      }

      final wholesalerId = 'w_live_${DateTime.now().millisecondsSinceEpoch}';
      final wholesaler = Wholesaler(
        id: wholesalerId,
        name: wholesalerName,
        phone: phone,
        email: '${channelName.toLowerCase()}@wholesaler.com',
        address: address,
        location: const GeoPoint(21.2266, 72.8252),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final List<Product> parsedProducts = [];
      final List<Price> parsedPrices = [];

      for (final msg in messages) {
        final textElement = msg.querySelector('.tgme_widget_message_text');
        if (textElement == null) continue;
        final text = textElement.text;

        final priceMatch = RegExp(r'(?:Price|PRICE)\s*(?::|-)?\s*₹?\s*(\d+)', caseSensitive: false).firstMatch(text);
        if (priceMatch == null) continue;

        final price = double.tryParse(priceMatch.group(1) ?? '') ?? 0.0;
        if (price <= 0) continue;

        final lines = text.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty).toList();
        if (lines.isEmpty) continue;

        String productName = lines[0];
        productName = productName.replaceAll(RegExp(r'[\u2700-\u27BF]|[\uE000-\uF8FF]|\uD83C[\uDC00-\uDFFF]|\uD83D[\uDC00-\uDFFF]|[\u2011-\u26FF]|\uD83E[\uDD10-\uDDFF]'), '').trim();
        productName = productName.replaceAll(RegExp(r'^[-\s•🟢🔴🔥⚡️✅✨🌟💥📞🛡️⭐📍]+'), '').trim();

        if (productName.isEmpty || productName.toUpperCase().contains('JOIN') || productName.toUpperCase().contains('INQUIRY')) {
          if (lines.length > 1) {
            productName = lines[1].replaceAll(RegExp(r'[\u2700-\u27BF]|[\uE000-\uF8FF]|\uD83C[\uDC00-\uDFFF]|\uD83D[\uDC00-\uDFFF]|[\u2011-\u26FF]|\uD83E[\uDD10-\uDDFF]'), '').trim();
            productName = productName.replaceAll(RegExp(r'^[-\s•🟢🔴🔥⚡️✅✨🌟💥📞🛡️⭐📍]+'), '').trim();
          }
        }

        if (productName.isEmpty || productName.length < 3) continue;

        String? imageUrl;
        final photoElement = msg.querySelector('.tgme_widget_message_photo_wrap');
        if (photoElement != null) {
          final style = photoElement.attributes['style'] ?? '';
          final imgMatch = RegExp(r"background-image:url\('([^']+)'\)").firstMatch(style);
          if (imgMatch != null) {
            imageUrl = imgMatch.group(1);
          }
        }

        String category = 'GENERAL MERCHANDISE';
        final titleUpper = productName.toUpperCase();
        if (titleUpper.contains('BAG') || titleUpper.contains('BACKPACK')) {
          category = 'BAGS & LUGGAGE';
        } else if (titleUpper.contains('KEY')) {
          category = 'CAR ACCESSORIES';
        } else if (titleUpper.contains('SAUCE') || titleUpper.contains('CONTAINER') || titleUpper.contains('ICE')) {
          category = 'HOME & KITCHEN PRODUCTS';
        } else if (titleUpper.contains('CLOTH') || titleUpper.contains('LINT')) {
          category = 'CLEANING TOOLS';
        } else if (titleUpper.contains('BELT')) {
          category = 'APPAREL ACCESSORIES';
        } else if (titleUpper.contains('COMB') || titleUpper.contains('BRUSH')) {
          category = 'PET GROOMING';
        }

        final productId = 'p_live_${parsedProducts.length + 1}';
        final product = Product(
          id: productId,
          name: productName,
          category: category,
          imageUrl: imageUrl,
          mrp: price * 1.5,
          stock: 50,
          hsn: 'HSN: 3924 - 18%',
        );

        if (parsedProducts.any((p) => p.name.toLowerCase() == productName.toLowerCase())) {
          continue;
        }

        parsedProducts.add(product);

        parsedPrices.add(Price(
          id: 'pr_live_${parsedPrices.length + 1}',
          wholesalerRef: MockFakeDocRef('wholesalers/$wholesalerId'),
          productRef: MockFakeDocRef('products/$productId'),
          price: price,
          unit: '1 piece',
          lastUpdated: DateTime.now(),
          wholesaler: wholesaler,
        ));
      }

      if (parsedProducts.isEmpty) {
        _isFetchingLive = false;
        notifyListeners();
        return "No products found in this channel preview page.";
      }

      _firestoreService.setMockData(
        products: parsedProducts,
        wholesalers: [wholesaler],
        prices: parsedPrices,
      );

      _isFetchingLive = false;
      notifyListeners();
      return null; // Success
    } catch (e) {
      _isFetchingLive = false;
      notifyListeners();
      return "Failed to parse Telegram channel: $e";
    }
  }
}
