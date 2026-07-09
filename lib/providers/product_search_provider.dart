import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:html/parser.dart' show parse;
import 'package:html/dom.dart' as dom;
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
  int _fetchProgress = 0; // pages fetched so far

  Product? get selectedProduct => _selectedProduct;
  List<Product> get allProducts => _allProducts;
  List<Price> get allPrices => _allPrices;
  bool get isFetchingLive => _isFetchingLive;
  int get fetchProgress => _fetchProgress;

  ProductSearchProvider({FirestoreService? firestoreService})
      : _firestoreService = firestoreService ?? FirestoreService() {
    _firestoreService.streamProducts().listen((products) {
      _allProducts = products;
      notifyListeners();
    });
    _firestoreService.streamAllPrices().listen((prices) {
      _allPrices = prices;
      notifyListeners();
    });
  }

  void selectProduct(Product? product) {
    _selectedProduct = product;
    notifyListeners();
  }

  Future<List<Product>> getSuggestions(String query) async {
    if (query.trim().isEmpty) {
      return _allProducts.take(10).toList();
    }
    return await _firestoreService.searchProducts(query);
  }

  /// Parses product data from a list of message DOM elements.
  /// Returns parsed products, prices, and updated wholesaler contact info.
  _ParseResult _parseMessages(
    List<dom.Element> messages,
    String wholesalerId,
    Wholesaler wholesaler,
    Set<String> seenNames,
    int startIndex,
    String phone,
    String address,
  ) {
    final List<Product> products = [];
    final List<Price> prices = [];

    for (final msg in messages) {
      final textElement = msg.querySelector('.tgme_widget_message_text');
      if (textElement == null) continue;
      final text = textElement.text;

      // Extract phone/address
      if (phone.isEmpty) {
        final phoneMatch = RegExp(r'(?:Call|WhatsApp|Phone|Mo|Mob)[.\s]*(?:No)?[.\s:]*(\d{10})', caseSensitive: false).firstMatch(text);
        if (phoneMatch != null) {
          phone = phoneMatch.group(1) ?? '';
        } else {
          final generalMatch = RegExp(r'\b(\d{10})\b').firstMatch(text);
          if (generalMatch != null) phone = generalMatch.group(0) ?? '';
        }
      }
      if (address.isEmpty) {
        final addrMatch = RegExp(r'(?:ADD|ADDRESS|Location)\s*:\s*([^\n]+)', caseSensitive: false).firstMatch(text);
        if (addrMatch != null) address = addrMatch.group(1)?.trim() ?? '';
      }

      // Check for price
      RegExpMatch? priceMatch = RegExp(r'(?:Price|PRICE)\s*(?::|-)?\s*₹?\s*(\d+)', caseSensitive: false).firstMatch(text);
      priceMatch ??= RegExp(r'(?:Rs\.?|₹)\s*(\d+)', caseSensitive: false).firstMatch(text);
      if (priceMatch == null) continue;

      final priceVal = double.tryParse(priceMatch.group(1) ?? '') ?? 0.0;
      if (priceVal <= 0) continue;

      // Extract product name
      final lines = text.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty).toList();
      if (lines.isEmpty) continue;

      String productName = lines[0];
      productName = productName.replaceAll(RegExp(r'[\u2700-\u27BF]|[\uE000-\uF8FF]|\uD83C[\uDC00-\uDFFF]|\uD83D[\uDC00-\uDFFF]|[\u2011-\u26FF]|\uD83E[\uDD10-\uDDFF]'), '').trim();
      productName = productName.replaceAll(RegExp(r'^[-\s•]+'), '').trim();

      if (productName.isEmpty || productName.toUpperCase().contains('JOIN') || productName.toUpperCase().contains('INQUIRY')) {
        if (lines.length > 1) {
          productName = lines[1].replaceAll(RegExp(r'[\u2700-\u27BF]|[\uE000-\uF8FF]|\uD83C[\uDC00-\uDFFF]|\uD83D[\uDC00-\uDFFF]|[\u2011-\u26FF]|\uD83E[\uDD10-\uDDFF]'), '').trim();
          productName = productName.replaceAll(RegExp(r'^[-\s•]+'), '').trim();
        }
      }
      if (productName.isEmpty || productName.length < 3) continue;

      final nameKey = productName.toLowerCase();
      if (seenNames.contains(nameKey)) continue;
      seenNames.add(nameKey);

      // Extract image
      String? imageUrl;
      final photoElement = msg.querySelector('.tgme_widget_message_photo_wrap');
      if (photoElement != null) {
        final style = photoElement.attributes['style'] ?? '';
        final imgMatch = RegExp(r"background-image:url\('([^']+)'\)").firstMatch(style);
        if (imgMatch != null) imageUrl = imgMatch.group(1);
      }

      // Auto-categorize
      String category = 'GENERAL MERCHANDISE';
      final u = productName.toUpperCase();
      if (u.contains('BAG') || u.contains('BACKPACK') || u.contains('DUFFEL') || u.contains('SUITCASE') || u.contains('LUGGAGE')) {
        category = 'BAGS & LUGGAGE';
      } else if (u.contains('CAR') || u.contains('KEY CHAIN') || u.contains('VEHICLE') || u.contains('MOBILE HOLDER')) {
        category = 'CAR ACCESSORIES';
      } else if (u.contains('KITCHEN') || u.contains('CONTAINER') || u.contains('ICE') || u.contains('SAUCE') || u.contains('LUNCH') || u.contains('BOTTLE') || u.contains('CUTTER') || u.contains('SLICER') || u.contains('TRAY') || u.contains('LID') || u.contains('DISPENSER') || u.contains('TIMER')) {
        category = 'HOME & KITCHEN PRODUCTS';
      } else if (u.contains('CLEAN') || u.contains('CLOTH') || u.contains('MOP') || u.contains('LINT') || u.contains('MICROFIBER')) {
        category = 'CLEANING TOOLS';
      } else if (u.contains('BELT') || u.contains('WATCH') || u.contains('FASHION') || u.contains('SAREE')) {
        category = 'APPAREL ACCESSORIES';
      } else if (u.contains('PET') || u.contains('COMB') || u.contains('GROOMING') || u.contains('CAT') || u.contains('DOG') || u.contains('LEASH')) {
        category = 'PET GROOMING';
      } else if (u.contains('LIGHT') || u.contains('LAMP') || u.contains('LED') || u.contains('SOLAR')) {
        category = 'LIGHTING';
      } else if (u.contains('HOOK') || u.contains('RACK') || u.contains('ORGANIZER') || u.contains('SHELF')) {
        category = 'HARDWARE PRODUCTS';
      }

      // Extract MRP
      double? mrp;
      final mrpMatch = RegExp(r'(?:MRP|M\.R\.P)\s*(?::|-)?\s*₹?\s*(\d+)', caseSensitive: false).firstMatch(text);
      if (mrpMatch != null) {
        mrp = double.tryParse(mrpMatch.group(1) ?? '');
      }
      mrp ??= priceVal * 1.5;

      // Extract unit
      String unit = '1 piece';
      final unitMatch = RegExp(r'(\d+)\s*/\s*(?:cartoon|carton|box|pack)', caseSensitive: false).firstMatch(text);
      if (unitMatch != null) unit = unitMatch.group(0) ?? '1 piece';

      final productId = 'p_live_${startIndex + products.length + 1}';
      final product = Product(
        id: productId,
        name: productName,
        category: category,
        imageUrl: imageUrl,
        mrp: mrp,
        stock: 50,
        hsn: 'HSN: 3924 - 18%',
      );
      products.add(product);

      prices.add(Price(
        id: 'pr_live_${startIndex + prices.length + 1}',
        wholesalerRef: MockFakeDocRef('wholesalers/$wholesalerId'),
        productRef: MockFakeDocRef('products/$productId'),
        price: priceVal,
        unit: unit,
        lastUpdated: DateTime.now(),
        wholesaler: wholesaler,
      ));
    }

    return _ParseResult(products, prices, phone, address);
  }

  Future<http.Response> _fetchWithProxy(String targetUrl) async {
    final encoded = Uri.encodeComponent(targetUrl);
    final localProxyUrl = 'http://localhost:8081/proxy?url=$encoded';
    final publicProxyUrl = 'https://api.allorigins.win/raw?url=$encoded';

    try {
      final response = await http.get(Uri.parse(localProxyUrl)).timeout(const Duration(seconds: 5));
      if (response.statusCode == 200) {
        return response;
      }
    } catch (e) {
      debugPrint("Local proxy not running or failed, falling back to public: $e");
    }

    return await http.get(Uri.parse(publicProxyUrl)).timeout(const Duration(seconds: 12));
  }

  /// Fetches ALL products from a public Telegram channel using pagination.
  Future<String?> fetchAndLoadTelegramChannel(String channelHandle) async {
    String channelName = channelHandle.trim();
    if (channelName.endsWith('/')) channelName = channelName.substring(0, channelName.length - 1);
    channelName = channelName.split('/').last;
    if (channelName.startsWith('@')) channelName = channelName.substring(1);
    if (channelName.isEmpty) return "Invalid Telegram channel handle.";

    _isFetchingLive = true;
    _fetchProgress = 0;
    notifyListeners();

    try {
      final List<Product> allParsedProducts = [];
      final List<Price> allParsedPrices = [];
      final Set<String> seenNames = {};
      String wholesalerName = channelName.replaceAll('_', ' ').toUpperCase();
      String phone = '';
      String address = '';
      int? beforeId;
      const maxPages = 50;

      final wholesalerId = 'w_live_${DateTime.now().millisecondsSinceEpoch}';
      final wholesaler = Wholesaler(
        id: wholesalerId,
        name: wholesalerName,
        phone: '',
        email: '${channelName.toLowerCase()}@wholesaler.com',
        address: '',
        location: const GeoPoint(21.2266, 72.8252),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      for (int page = 0; page < maxPages; page++) {
        _fetchProgress = page + 1;
        notifyListeners();

        final urlStr = beforeId == null
            ? 'https://t.me/s/$channelName'
            : 'https://t.me/s/$channelName?before=$beforeId';

        http.Response response;
        try {
          response = await _fetchWithProxy(urlStr);
        } catch (e) {
          debugPrint("Page ${page + 1} fetch error: $e");
          break;
        }

        if (response.statusCode != 200) {
          debugPrint("Failed to fetch page ${page + 1} with status: ${response.statusCode}");
          break;
        }

        final document = parse(response.body);

        // Get channel title on first page
        if (page == 0) {
          final titleElement = document.querySelector('.tgme_channel_info_header_title');
          if (titleElement != null) {
            wholesalerName = titleElement.text.trim();
          }
        }

        final messages = document.querySelectorAll('.tgme_widget_message');
        if (messages.isEmpty) break;

        // Get oldest message ID for pagination
        final List<int> messageIds = [];
        for (final msg in messages) {
          final dataPost = msg.attributes['data-post'] ?? '';
          if (dataPost.contains('/')) {
            final idStr = dataPost.split('/').last;
            final id = int.tryParse(idStr);
            if (id != null) messageIds.add(id);
          }
        }
        if (messageIds.isEmpty) break;

        final oldestId = messageIds.reduce((a, b) => a < b ? a : b);
        if (beforeId != null && oldestId >= beforeId) break;
        beforeId = oldestId;

        // Parse messages
        final result = _parseMessages(
          messages, wholesalerId, wholesaler, seenNames,
          allParsedProducts.length, phone, address,
        );
        allParsedProducts.addAll(result.products);
        allParsedPrices.addAll(result.prices);
        if (result.phone.isNotEmpty) phone = result.phone;
        if (result.address.isNotEmpty) address = result.address;

        // Small delay to be polite
        await Future.delayed(const Duration(milliseconds: 300));
      }

      if (allParsedProducts.isEmpty) {
        _isFetchingLive = false;
        _fetchProgress = 0;
        notifyListeners();
        return "No products found in this channel.";
      }

      // Update wholesaler with scraped info
      if (phone.isEmpty) phone = '9723841373';
      if (address.isEmpty) address = 'VEDROAD, SURAT - 395004';

      final finalWholesaler = Wholesaler(
        id: wholesalerId,
        name: wholesalerName,
        phone: phone,
        email: '${channelName.toLowerCase()}@wholesaler.com',
        address: address,
        location: const GeoPoint(21.2266, 72.8252),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // Update all prices with corrected wholesaler
      final finalPrices = allParsedPrices.map((p) => Price(
        id: p.id,
        wholesalerRef: p.wholesalerRef,
        productRef: p.productRef,
        price: p.price,
        unit: p.unit,
        lastUpdated: p.lastUpdated,
        wholesaler: finalWholesaler,
      )).toList();

      _firestoreService.setMockData(
        products: allParsedProducts,
        wholesalers: [finalWholesaler],
        prices: finalPrices,
      );

      _isFetchingLive = false;
      _fetchProgress = 0;
      notifyListeners();
      return null; // Success
    } catch (e) {
      _isFetchingLive = false;
      _fetchProgress = 0;
      notifyListeners();
      return "Failed to parse Telegram channel: $e";
    }
  }
}

class _ParseResult {
  final List<Product> products;
  final List<Price> prices;
  final String phone;
  final String address;
  _ParseResult(this.products, this.prices, this.phone, this.address);
}
