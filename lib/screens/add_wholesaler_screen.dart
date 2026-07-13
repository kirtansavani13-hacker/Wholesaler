import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wholesale_price_finder/l10n/app_localizations.dart';
import '../models/product.dart';
import '../providers/add_wholesaler_provider.dart';
import '../providers/product_search_provider.dart';
import '../widgets/loading_indicator.dart';
import '../utils/format_util.dart';

class AddWholesalerScreen extends StatefulWidget {
  const AddWholesalerScreen({Key? key}) : super(key: key);

  @override
  State<AddWholesalerScreen> createState() => _AddWholesalerScreenState();
}

class _AddWholesalerScreenState extends State<AddWholesalerScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Clear any previous offerings state when opening fresh form
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AddWholesalerProvider>(context, listen: false).clearOfferings();
    });
  }

  final _telegramChannelController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _telegramChannelController.dispose();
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
          const SnackBar(content: Text("Wholesaler added successfully"), backgroundColor: Colors.green),
        );
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final provider = Provider.of<AddWholesalerProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.addWholesalerTitle),
        backgroundColor: const Color(0xFF1976D2),
        foregroundColor: Colors.white,
      ),
      body: provider.isLoading
          ? const LoadingIndicator(message: "Saving wholesaler details...")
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

// Dialog for adding a product offering
class AddOfferingDialog extends StatefulWidget {
  const AddOfferingDialog({Key? key}) : super(key: key);

  @override
  State<AddOfferingDialog> createState() => _AddOfferingDialogState();
}

class _AddOfferingDialogState extends State<AddOfferingDialog> {
  final _dialogFormKey = GlobalKey<FormState>();
  final _priceController = TextEditingController();
  final _unitController = TextEditingController();
  Product? _selectedProduct;

  @override
  void dispose() {
    _priceController.dispose();
    _unitController.dispose();
    super.dispose();
  }

  void _showNewProductDialog() {
    final nameController = TextEditingController();
    final descController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Create New Product"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: "Product Name"),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: descController,
              decoration: const InputDecoration(labelText: "Description (optional)"),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              if (nameController.text.trim().isEmpty) return;
              Navigator.pop(ctx);
              
              final addProvider = Provider.of<AddWholesalerProvider>(context, listen: false);
              try {
                final newProd = await addProvider.addNewProduct(
                  nameController.text.trim(),
                  descController.text.trim().isEmpty ? null : descController.text.trim(),
                );
                setState(() {
                  _selectedProduct = newProd;
                });
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
                  );
                }
              }
            },
            child: const Text("Create"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final products = Provider.of<ProductSearchProvider>(context).allProducts;
    final addProvider = Provider.of<AddWholesalerProvider>(context, listen: false);

    return AlertDialog(
      title: Text(l10n.addProductButton),
      content: Form(
        key: _dialogFormKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Product Dropdown
              DropdownButtonFormField<Product>(
                value: _selectedProduct,
                decoration: InputDecoration(
                  labelText: l10n.selectProductLabel,
                  border: const OutlineInputBorder(),
                ),
                items: products.map((product) {
                  return DropdownMenuItem<Product>(
                    value: product,
                    child: Text(product.name),
                  );
                }).toList(),
                onChanged: (val) {
                  setState(() {
                    _selectedProduct = val;
                  });
                },
                validator: (val) => val == null ? l10n.errorRequiredField : null,
              ),
              const SizedBox(height: 8),
              // Option to create a new product
              TextButton.icon(
                onPressed: _showNewProductDialog,
                icon: const Icon(Icons.add_circle_outline),
                label: const Text("Can't find product? Create New"),
                style: TextButton.styleFrom(
                  alignment: Alignment.centerLeft,
                  foregroundColor: const Color(0xFF1976D2),
                ),
              ),
              const SizedBox(height: 12),
              // Price field
              TextFormField(
                controller: _priceController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: l10n.priceLabel,
                  border: const OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) return l10n.errorRequiredField;
                  if (double.tryParse(value) == null) return l10n.errorInvalidPrice;
                  return null;
                },
              ),
              const SizedBox(height: 16),
              // Unit field
              TextFormField(
                controller: _unitController,
                decoration: InputDecoration(
                  labelText: l10n.unitLabel,
                  border: const OutlineInputBorder(),
                ),
                validator: (value) =>
                    value == null || value.trim().isEmpty ? l10n.errorRequiredField : null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        ElevatedButton(
          onPressed: () {
            if (!_dialogFormKey.currentState!.validate() || _selectedProduct == null) return;
            
            addProvider.addOffering(
              _selectedProduct!,
              double.parse(_priceController.text),
              _unitController.text.trim(),
            );
            Navigator.pop(context);
          },
          child: const Text("Add"),
        ),
      ],
    );
  }
}
