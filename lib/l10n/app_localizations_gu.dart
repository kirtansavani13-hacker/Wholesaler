// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Gujarati (`gu`).
class AppLocalizationsGu extends AppLocalizations {
  AppLocalizationsGu([String locale = 'gu']) : super(locale);

  @override
  String get appTitle => 'ઈ-કોમર્સ હોલસેલર ડિરેક્ટરી';

  @override
  String get searchHint =>
      'ઉત્પાદનો શોધો (દા.ત. કુર્તી, સાડી, ઇલેક્ટ્રોનિક્સ)...';

  @override
  String get sortByPriceLowToHigh => 'કિંમત: નીચી થી ઉંચી';

  @override
  String get sortByPriceHighToLow => 'કિંમત: ઉંચી થી નીચી';

  @override
  String get sortByNearest => 'નજીકનું પ્રથમ';

  @override
  String priceRange(String maxPrice) {
    return 'કિંમત મર્યાદા: ₹$maxPrice સુધી';
  }

  @override
  String get viewOnMap => 'નકશા પર જુઓ';

  @override
  String get offlineBanner => 'તમે ઑફલાઇન છો – કેશ કરેલ ડેટા બતાવી રહ્યું છે';

  @override
  String get adminLoginTitle => 'એડમિન સાઇન ઇન';

  @override
  String get adminLoginSub =>
      'ફક્ત અધિકૃત એડમિનિસ્ટ્રેટર્સ જ Meesho, Amazon, Flipkart સેલર્સ માટે જથ્થાબંધ કેટલોગ મેનેજ કરી શકે છે.';

  @override
  String get emailLabel => 'ઇમેઇલ સરનામું';

  @override
  String get passwordLabel => 'પાસવર્ડ';

  @override
  String get loginButton => 'લૉગ ઇન';

  @override
  String get logoutButton => 'લૉગ આઉટ';

  @override
  String get addWholesalerTitle => 'વેપારી ઉમેરો';

  @override
  String get editWholesalerTitle => 'વેપારી સંપાદિત કરો';

  @override
  String get nameLabel => 'વેપારીનું નામ';

  @override
  String get phoneLabel => 'ફોન નંબર';

  @override
  String get addressLabel => 'સરનામું';

  @override
  String get saveButton => 'વેપારી સાચવો';

  @override
  String get deleteButton => 'વેપારી કાઢી નાખો';

  @override
  String get productsOfferedSection => 'ઑફર કરેલ ઉત્પાદનો';

  @override
  String get addProductButton => 'નવું ઉત્પાદન ઉમેરો';

  @override
  String get selectProductLabel => 'ઉત્પાદન પસંદ કરો';

  @override
  String get priceLabel => 'કિંમત (₹)';

  @override
  String get unitLabel => 'એકમ (દા.ત. કિલો, નંગ)';

  @override
  String get errorRequiredField => 'આ ફીલ્ડ જરૂરી છે';

  @override
  String get errorInvalidEmail => 'માન્ય ઇમેઇલ દાખલ કરો';

  @override
  String get errorInvalidPhone => 'માન્ય ફોન નંબર દાખલ કરો';

  @override
  String get errorInvalidPrice => 'માન્ય કિંમત દાખલ કરો';

  @override
  String get myLocation => 'મારું સ્થાન';

  @override
  String get wholesalerDetailsTitle => 'વેપારી વિગતો';

  @override
  String distanceKm(String distance) {
    return '$distance કિમી';
  }

  @override
  String get locationPermissionDenied => 'સ્થાન પરવાનગી નકારવામાં આવી છે';

  @override
  String get noProductsFound => 'કોઈ ઉત્પાદનો શોધ સાથે મેળ ખાતા નથી';

  @override
  String get noWholesalersFound => 'આ ઉત્પાદન માટે કોઈ વેપારી મળ્યા નથી';

  @override
  String get deleteConfirmTitle => 'વેપારીને કાઢી નાખવો છે?';

  @override
  String get deleteConfirmMessage =>
      'શું તમે ખરેખર આ વેપારીને કાઢી નાખવા માંગો છો? બધી કિંમતો દૂર કરવામાં આવશે.';

  @override
  String get cancel => 'રદ કરો';

  @override
  String get delete => 'કાઢી નાખો';
}
