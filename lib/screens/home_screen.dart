import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../theme/app_theme.dart';
import '../providers/product_search_provider.dart';
import 'super_admin_dashboard.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  String _searchQuery = '';
  final _searchController = TextEditingController();
  
  String? _userRole;
  String? _displayName;

  @override
  void initState() {
    super.initState();
    _fetchProfile();
  }
  
  Future<void> _fetchProfile() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user != null) {
      final res = await Supabase.instance.client.from('profiles').select().eq('id', user.id).single();
      setState(() {
        _userRole = res['role'];
        _displayName = res['display_name'] ?? 'User';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final searchProvider = Provider.of<ProductSearchProvider>(context);

    // Main Content
    Widget body = _buildProductList(searchProvider);
    if (_currentIndex == 1) body = const Center(child: Text("Categories Coming Soon"));
    if (_currentIndex == 2 && _userRole == 'super_admin') {
      body = const SuperAdminDashboard();
    }

    return Scaffold(
      body: Column(
        children: [
          // Dark Green Header
          if (_currentIndex == 0) _buildHeader(),
          
          Expanded(child: body),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: [
          const BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          const BottomNavigationBarItem(icon: Icon(Icons.category), label: 'Categories'),
          if (_userRole == 'super_admin')
            const BottomNavigationBarItem(icon: Icon(Icons.admin_panel_settings), label: 'Admin'),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      color: AppTheme.primaryGreen,
      width: double.infinity,
      padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 24, bottom: 24, left: 24, right: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: AppTheme.primaryGreenLight,
                child: Text(_displayName != null ? _displayName![0].toUpperCase() : 'U', style: const TextStyle(color: AppTheme.surfaceWhite)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  "Good morning,\n${_displayName ?? ''}",
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(color: AppTheme.surfaceWhite, fontSize: 24),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.logout, color: AppTheme.surfaceWhite),
                onPressed: () {
                  Supabase.instance.client.auth.signOut();
                  Navigator.pushReplacementNamed(context, '/login');
                },
              )
            ],
          ),
          const SizedBox(height: 32),
          // Quick actions
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildActionItem(Icons.search, "Search"),
              _buildActionItem(Icons.filter_list, "Filter"),
              _buildActionItem(Icons.favorite, "Favorites"),
              if (_userRole == 'super_admin') _buildActionItem(Icons.radar, "Scan"),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildActionItem(IconData icon, String label) {
    return Column(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: const BoxDecoration(
            color: AppTheme.primaryGreenLight,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: AppTheme.surfaceWhite),
        ),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(color: AppTheme.surfaceWhite, fontSize: 12)),
      ],
    );
  }

  Widget _buildProductList(ProductSearchProvider searchProvider) {
    final products = searchProvider.allProducts;
    
    if (products.isEmpty) {
      return const Center(child: Text("No products found", style: TextStyle(color: AppTheme.textSecondary)));
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: products.length,
      separatorBuilder: (_, __) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        final product = products[index];
        final prices = searchProvider.allPrices.where((p) => p.productId == product.id).toList();
        final price = prices.isNotEmpty ? prices.first.price : 0;
        
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Product Image Container
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: AppTheme.backgroundOffWhite,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: product.imageUrl != null 
                      ? Image.network(product.imageUrl!, fit: BoxFit.contain)
                      : const Icon(Icons.image_not_supported, color: AppTheme.textSecondary),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        (product.category ?? 'Uncategorized').toUpperCase(),
                        style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary, letterSpacing: 0.5),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        product.name,
                        style: Theme.of(context).textTheme.bodyLarge,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Text(
                            "₹",
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontSize: 14),
                          ),
                          const SizedBox(width: 2),
                          Text(
                            "${price.toStringAsFixed(0)}",
                            style: Theme.of(context).textTheme.displayMedium?.copyWith(fontSize: 20),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
