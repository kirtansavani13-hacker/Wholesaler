// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'E-Com Wholesaler Directory';

  @override
  String get searchHint =>
      'Search products (e.g. kurtis, sarees, electronics)...';

  @override
  String get sortByPriceLowToHigh => 'Price: Low to High';

  @override
  String get sortByPriceHighToLow => 'Price: High to Low';

  @override
  String get sortByNearest => 'Nearest First';

  @override
  String priceRange(String maxPrice) {
    return 'Price Range: Up to ₹$maxPrice';
  }

  @override
  String get viewOnMap => 'View on Map';

  @override
  String get offlineBanner => 'You are offline – showing cached data';

  @override
  String get adminLoginTitle => 'Admin Sign In';

  @override
  String get adminLoginSub =>
      'Only authorized admins can manage wholesale catalogs for Meesho, Amazon, and Flipkart sellers.';

  @override
  String get emailLabel => 'Email Address';

  @override
  String get passwordLabel => 'Password';

  @override
  String get loginButton => 'Log In';

  @override
  String get logoutButton => 'Log Out';

  @override
  String get addWholesalerTitle => 'Add Wholesaler';

  @override
  String get editWholesalerTitle => 'Edit Wholesaler';

  @override
  String get nameLabel => 'Wholesaler Name';

  @override
  String get phoneLabel => 'Phone Number';

  @override
  String get addressLabel => 'Address';

  @override
  String get saveButton => 'Save Wholesaler';

  @override
  String get deleteButton => 'Delete Wholesaler';

  @override
  String get productsOfferedSection => 'Products Offered';

  @override
  String get addProductButton => 'Add Product Offering';

  @override
  String get selectProductLabel => 'Select Product';

  @override
  String get priceLabel => 'Price (₹)';

  @override
  String get unitLabel => 'Unit (e.g. kg, piece, box)';

  @override
  String get errorRequiredField => 'This field is required';

  @override
  String get errorInvalidEmail => 'Enter a valid email';

  @override
  String get errorInvalidPhone => 'Enter a valid phone number';

  @override
  String get errorInvalidPrice => 'Enter a valid price';

  @override
  String get myLocation => 'My Location';

  @override
  String get wholesalerDetailsTitle => 'Wholesaler Details';

  @override
  String distanceKm(String distance) {
    return '$distance km';
  }

  @override
  String get locationPermissionDenied => 'Location permission denied';

  @override
  String get noProductsFound => 'No products match your search';

  @override
  String get noWholesalersFound => 'No wholesalers found for this product';

  @override
  String get deleteConfirmTitle => 'Delete Wholesaler?';

  @override
  String get deleteConfirmMessage =>
      'Are you sure you want to delete this wholesaler? All related prices will be removed.';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';
}
