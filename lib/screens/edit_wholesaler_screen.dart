import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wholesale_price_finder/l10n/app_localizations.dart';
import '../models/wholesaler.dart';
import '../providers/add_wholesaler_provider.dart';
import '../providers/product_search_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/price.dart';
import '../widgets/loading_indicator.dart';
import '../utils/format_util.dart';
import 'add_wholesaler_screen.dart'; // import the AddOfferingDialog

class EditWholesalerScreen extends StatefulWidget {
  final Wholesaler wholesaler;

  const EditWholesalerScreen({Key? key, required this.wholesaler}) : super(key: key);

  @override
  State<EditWholesalerScreen> createState() => _EditWholesalerScreenState();
}

class _EditWholesalerScreenState extends State<EditWholesalerScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();
  
  bool _isInitLoading = true;

  @override
  void initState() {
    super.initState();
    _nameController.text = widget.wholesaler.name;
    _phoneController.text = widget.wholesaler.phone;
    _emailController.text = widget.wholesaler.email;
    _addressController.text = widget.wholesaler.address;
    
    _loadWholesalerPrices();
  }

  Future<void> _loadWholesalerPrices() async {
    final addProvider = Provider.of<AddWholesalerProvider>(context, listen: false);
    final searchProvider = Provider.of<ProductSearchProvider>(context, listen: false);

    try {
      final res = await Supabase.instance.client
          .from('prices')
          .select('*')
          .eq('wholesaler_id', widget.wholesaler.id);
      final prices = (res as List).map((e) => Price.fromJson(e)).toList();
      
      if (mounted) {
        addProvider.prefillFromWholesaler(widget.wholesaler, prices, searchProvider.allProducts);
        setState(() {
          _isInitLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error fetching prices: $e"), backgroundColor: Colors.red),
        );
        setState(() {
          _isInitLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  void _showAddOfferingDialog() {
    showDialog(
      context: context,
      builder: (context) => const AddOfferingDialog(),
    );
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = Provider.of<AddWholesalerProvider>(context, listen: false);
    final error = await provider.saveWholesaler(
      wholesalerId: widget.wholesaler.id,
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      email: _emailController.text.trim(),
      address: _addressController.text.trim(),
    );

    if (mounted) {
      if (error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error), backgroundColor: Colors.red[800]),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Wholesaler updated successfully"), backgroundColor: Colors.green),
        );
        Navigator.pop(context);
      }
    }
  }

  void _confirmDelete() {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteConfirmTitle),
        content: Text(l10n.deleteConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red[800],
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              Navigator.pop(ctx); // Close dialog
              final provider = Provider.of<AddWholesalerProvider>(context, listen: false);
              final error = await provider.deleteWholesaler(widget.wholesaler.id);
              if (mounted) {
                if (error != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(error), backgroundColor: Colors.red[800]),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Wholesaler deleted successfully"), backgroundColor: Colors.green),
                  );
                  Navigator.pop(context); // Go back from Edit Screen
                }
              }
            },
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final provider = Provider.of<AddWholesalerProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.editWholesalerTitle),
        backgroundColor: const Color(0xFF1976D2),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_forever),
            tooltip: l10n.deleteButton,
            onPressed: _confirmDelete,
          )
        ],
      ),
      body: _isInitLoading || provider.isLoading
          ? const LoadingIndicator(message: "Processing wholesaler data...")
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        labelText: l10n.nameLabel,
                        prefixIcon: const Icon(Icons.business),
                        border: const OutlineInputBorder(),
                      ),
                      validator: (value) =>
                          value == null || value.trim().isEmpty ? l10n.errorRequiredField : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        labelText: l10n.phoneLabel,
                        prefixIcon: const Icon(Icons.phone),
                        border: const OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) return l10n.errorRequiredField;
                        if (value.trim().length < 8) return l10n.errorInvalidPhone;
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        labelText: l10n.emailLabel,
                        prefixIcon: const Icon(Icons.email),
                        border: const OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) return l10n.errorRequiredField;
                        if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                          return l10n.errorInvalidEmail;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _addressController,
                      maxLines: 2,
                      decoration: InputDecoration(
                        labelText: l10n.addressLabel,
                        prefixIcon: const Icon(Icons.location_on),
                        border: const OutlineInputBorder(),
                      ),
                      validator: (value) =>
                          value == null || value.trim().isEmpty ? l10n.errorRequiredField : null,
                    ),
                    const SizedBox(height: 24),
                    
                    // Offerings Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l10n.productsOfferedSection,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        ElevatedButton.icon(
                          onPressed: _showAddOfferingDialog,
                          icon: const Icon(Icons.add),
                          label: Text(l10n.addProductButton),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green[800],
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 24),

                    // Offerings List
                    if (provider.offerings.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        child: Text(
                          "No product offerings added yet.",
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey[600], fontStyle: FontStyle.italic),
                        ),
                      )
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: provider.offerings.length,
                        itemBuilder: (context, index) {
                          final offering = provider.offerings[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 6),
                            child: ListTile(
                              title: Text(
                                offering['productName'],
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              subtitle: Text(
                                "${FormatUtil.formatPrice(offering['price'])} per ${offering['unit']}",
                                style: TextStyle(color: Colors.green[800]),
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () {
                                  provider.removeOffering(offering['productId']);
                                },
                              ),
                            ),
                          );
                        },
                      ),

                    const SizedBox(height: 32),
                    ElevatedButton(
                      onPressed: _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1976D2),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: Text(
                        l10n.saveButton,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
