import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wholesale_price_finder/l10n/app_localizations.dart';
import '../models/product.dart';
import '../models/price.dart';
import '../providers/auth_provider.dart';
import '../providers/product_search_provider.dart';
import '../providers/wholesaler_list_provider.dart';
import '../app.dart' show LocaleProvider;
import '../widgets/wholesaler_card.dart';
import '../widgets/loading_indicator.dart';
import '../services/mock_data.dart';
import 'map_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _searchQuery = '';
  String _selectedCategory = 'All Products';
  String _selectedLocation = 'Katargam (Surat)';
  final Set<String> _favoritedProductIds = {};
  final _searchController = TextEditingController();
  final _telegramHandleController = TextEditingController(text: 'SAHAJANANDSALESSURAT');

  final List<String> _categories = [
    'All Products',
    'BAGS & LUGGAGE',
    'CAR ACCESSORIES',
    'HOME & KITCHEN PRODUCTS',
    'CLEANING TOOLS',
    'APPAREL ACCESSORIES',
    'PET GROOMING',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    _telegramHandleController.dispose();
    super.dispose();
  }

  void _showWholesalerDetailsBottomSheet(Price price) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 8),
                  Center(
                    child: Container(
                      width: 40,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "Wholesaler Inquiry",
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  WholesalerCard(
                    price: price,
                    distance: -1,
                    onViewOnMap: () {
                      Navigator.pop(context);
                      final product = initialMockProducts.firstWhere(
                        (p) => p.id == price.productRef.id,
                        orElse: () => Product(id: price.productRef.id, name: 'Product'),
                      );
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => MapScreen(
                            prices: [price],
                            productName: product.name,
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final authProvider = Provider.of<AuthProvider>(context);
    final searchProvider = Provider.of<ProductSearchProvider>(context);
    final listProvider = Provider.of<WholesalerListProvider>(context);
    final localeProvider = Provider.of<LocaleProvider>(context);

    // Filter products locally by Category & Search query
    final filteredProducts = searchProvider.allProducts.where((product) {
      final matchesCategory = _selectedCategory == 'All Products' || product.category == _selectedCategory;
      final matchesQuery = product.name.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesQuery;
    }).toList();

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: const Icon(Icons.arrow_back_ios, color: Colors.black87, size: 20),
        title: Row(
          children: [
            const Text(
              "All ...",
              style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const Spacer(),
            DropdownButton<String>(
              value: _selectedLocation,
              icon: const Icon(Icons.arrow_drop_down, color: Colors.orange, size: 20),
              style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold, fontSize: 13),
              underline: const SizedBox(),
              items: ['Vedroad (Surat)', 'Katargam (Surat)', 'Varachha (Surat)'].map((String val) {
                return DropdownMenuItem<String>(
                  value: val,
                  child: Row(
                    children: [
                      const Icon(Icons.location_on, color: Colors.orange, size: 14),
                      const SizedBox(width: 4),
                      Text(val),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() {
                    _selectedLocation = val;
                  });
                }
              },
            ),
          ],
        ),
        actions: [
          // Admin Auth Status Actions
          if (authProvider.isAdmin) ...[
            IconButton(
              icon: const Icon(Icons.add_business, color: Colors.blue),
              tooltip: l10n.addWholesalerTitle,
              onPressed: () => Navigator.pushNamed(context, '/add-wholesaler'),
            ),
            IconButton(
              icon: const Icon(Icons.logout, color: Colors.red),
              tooltip: l10n.logoutButton,
              onPressed: () => authProvider.signOut(),
            ),
          ] else
            IconButton(
              icon: const Icon(Icons.admin_panel_settings, color: Colors.grey),
              tooltip: l10n.adminLoginTitle,
              onPressed: () => Navigator.pushNamed(context, '/admin-login'),
            ),
          // Language Switcher Icon
          IconButton(
            icon: const Icon(Icons.translate, color: Colors.black87),
            onPressed: () => localeProvider.toggleLocale(),
          ),
        ],
      ),
      body: Column(
        children: [
          // 1. Search Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (val) {
                  setState(() {
                    _searchQuery = val;
                  });
                },
                decoration: InputDecoration(
                  hintText: "Search in thousands products",
                  hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
                  prefixIcon: const Icon(Icons.search, color: Colors.black38),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, color: Colors.black38),
                          onPressed: () {
                            setState(() {
                              _searchController.clear();
                              _searchQuery = '';
                            });
                          },
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ),

          // Telegram channel handle fetch input
          Padding(
            padding: const EdgeInsets.only(left: 16.0, right: 16.0, bottom: 8.0),
            child: Card(
              color: Colors.blue[50],
              elevation: 0.5,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                child: Row(
                  children: [
                    const Icon(Icons.telegram, color: Colors.blue, size: 24),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _telegramHandleController,
                        style: const TextStyle(fontSize: 13),
                        decoration: const InputDecoration(
                          hintText: "Enter Telegram channel handle",
                          border: InputBorder.none,
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    searchProvider.isFetchingLive
                        ? Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                "p${searchProvider.fetchProgress}",
                                style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                              ),
                            ],
                          )
                        : TextButton(
                            onPressed: () async {
                              final handle = _telegramHandleController.text.trim();
                              if (handle.isEmpty) return;
                              final err = await searchProvider.fetchAndLoadTelegramChannel(handle);
                              if (err != null && mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(err),
                                    backgroundColor: Colors.red[800],
                                  ),
                                );
                              } else if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text("Channel products successfully loaded!"),
                                    backgroundColor: Colors.green,
                                  ),
                                );
                              }
                            },
                            child: const Text(
                              "FETCH",
                              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue),
                            ),
                          ),
                  ],
                ),
              ),
            ),
          ),

          // 2. Category Chips List
          SizedBox(
            height: 44,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12.0),
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final category = _categories[index];
                final isSelected = _selectedCategory == category;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: ChoiceChip(
                    label: Text(category),
                    selected: isSelected,
                    onSelected: (val) {
                      setState(() {
                        _selectedCategory = category;
                      });
                    },
                    selectedColor: const Color(0xFF1976D2).withOpacity(0.12),
                    backgroundColor: Colors.white,
                    labelStyle: TextStyle(
                      color: isSelected ? const Color(0xFF1976D2) : Colors.black87,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      fontSize: 13,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(color: isSelected ? const Color(0xFF1976D2) : Colors.grey[300]!),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),

          // 3. Product Catalog List
          Expanded(
            child: filteredProducts.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.search, size: 64, color: Colors.grey[300]),
                          const SizedBox(height: 16),
                          Text(
                            "No products found",
                            style: TextStyle(color: Colors.grey[500], fontSize: 16),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                    itemCount: filteredProducts.length,
                    separatorBuilder: (context, index) => const Divider(height: 24),
                    itemBuilder: (context, index) {
                      final product = filteredProducts[index];
                      final isFavorited = _favoritedProductIds.contains(product.id);

                      // Fetch price and wholesaler details
                      final matchingPrices = searchProvider.allPrices.where((p) => p.productRef.id == product.id).toList();
                      final priceItem = matchingPrices.isNotEmpty ? matchingPrices.first : null;
                      final wholesaler = priceItem?.wholesaler;

                      return InkWell(
                        onTap: () {
                          if (priceItem != null) {
                            _showWholesalerDetailsBottomSheet(priceItem);
                          }
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Product Image (with border & rounded corners)
                                Container(
                                  width: 90,
                                  height: 90,
                                  decoration: BoxDecoration(
                                    border: Border.all(color: Colors.grey[300]!),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(9),
                                    child: product.imageUrl != null
                                        ? Image.network(
                                            product.imageUrl!,
                                            fit: BoxFit.cover,
                                            errorBuilder: (context, error, stackTrace) =>
                                                const Icon(Icons.shopping_bag_outlined, color: Colors.grey, size: 30),
                                          )
                                        : const Icon(Icons.shopping_bag_outlined, color: Colors.grey, size: 30),
                                  ),
                                ),
                                const SizedBox(width: 14),

                                // Product Info
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        product.name.toUpperCase(),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                          color: Colors.black87,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        (product.category ?? 'GENERAL MERCHANDISE').toUpperCase(),
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: Colors.grey[500],
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        "1/cartoon  |  ${product.stock ?? 0} in Stock",
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey[800],
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      if (priceItem != null)
                                        Row(
                                          children: [
                                            Text(
                                              "Rs. ${priceItem.price.toStringAsFixed(0)}",
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 16,
                                                color: Colors.black87,
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            if (product.mrp != null) ...[
                                              Text(
                                                "Rs. ${product.mrp!.toStringAsFixed(0)}",
                                                style: TextStyle(
                                                  decoration: TextDecoration.lineThrough,
                                                  fontSize: 12,
                                                  color: Colors.grey[500],
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Text(
                                                "${(((product.mrp! - priceItem.price) / product.mrp!) * 100).toStringAsFixed(0)}% OFF",
                                                style: const TextStyle(
                                                  color: Colors.teal,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      const SizedBox(height: 4),
                                      Text(
                                        product.hsn ?? "HSN: 4202 - 18%",
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.grey[400],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                // Favorite Heart Button
                                IconButton(
                                  icon: Icon(
                                    isFavorited ? Icons.favorite : Icons.favorite_border,
                                    color: isFavorited ? Colors.red : Colors.black45,
                                    size: 22,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      if (isFavorited) {
                                        _favoritedProductIds.remove(product.id);
                                      } else {
                                        _favoritedProductIds.add(product.id);
                                      }
                                    });
                                  },
                                ),
                              ],
                            ),
                            // Wholesaler attribution label
                            if (wholesaler != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 8.0, left: 104.0),
                                child: Row(
                                  children: [
                                    const Icon(Icons.storefront, size: 13, color: Colors.blueGrey),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        "Sold by: ${wholesaler.name} (${wholesaler.address.split(',').last.trim()})",
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
