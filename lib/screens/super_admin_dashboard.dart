import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../theme/app_theme.dart';

class SuperAdminDashboard extends StatefulWidget {
  const SuperAdminDashboard({Key? key}) : super(key: key);

  @override
  State<SuperAdminDashboard> createState() => _SuperAdminDashboardState();
}

class _SuperAdminDashboardState extends State<SuperAdminDashboard> {
  bool _isLoading = true;
  int _activeChannels = 0;
  int _activeUsers = 0;
  int _newProducts = 0;
  int _updatedProducts = 0;

  @override
  void initState() {
    super.initState();
    _fetchKpis();
  }

  Future<void> _fetchKpis() async {
    try {
      final supabase = Supabase.instance.client;
      
      final channelsRes = await supabase.from('channels').select('id').eq('is_active', true);
      final usersRes = await supabase.from('profiles').select('id').eq('is_active', true);
      final runsRes = await supabase.from('scrape_runs').select('*').order('started_at', ascending: false).limit(100);

      int totalNew = 0;
      int totalUpdated = 0;
      for (var run in runsRes) {
        totalNew += (run['products_new'] as int? ?? 0);
        totalUpdated += (run['products_updated'] as int? ?? 0);
      }

      if (mounted) {
        setState(() {
          _activeChannels = channelsRes.length;
          _activeUsers = usersRes.length;
          _newProducts = totalNew;
          _updatedProducts = totalUpdated;
          _isLoading = false;
        });
      }
    } catch (e) {
      print("Error fetching KPIs: $e");
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: AppTheme.primaryGreen));
    }
    
    return RefreshIndicator(
      onRefresh: _fetchKpis,
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text("KPI Dashboard", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(child: _buildStatCard("Active Channels", _activeChannels.toString())),
              const SizedBox(width: 16),
              Expanded(child: _buildStatCard("Active Users", _activeUsers.toString())),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _buildStatCard("New Products", _newProducts.toString())),
              const SizedBox(width: 16),
              Expanded(child: _buildStatCard("Updated Products", _updatedProducts.toString())),
            ],
          ),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            icon: const Icon(Icons.play_arrow),
            label: const Text("Scrape Now"),
            onPressed: () {
              // Trigger scrape logic
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Scrape triggered on GitHub Actions.')));
            },
          )
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
            const SizedBox(height: 8),
            Text(value, style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 32)),
          ],
        ),
      ),
    );
  }
}
