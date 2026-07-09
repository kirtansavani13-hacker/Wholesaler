import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../models/price.dart';
import '../services/firestore_service.dart';
import '../utils/distance_util.dart';

enum SortOption { priceLowToHigh, priceHighToLow, nearest }

class WholesalerListProvider extends ChangeNotifier {
  final FirestoreService _firestoreService;
  StreamSubscription? _pricesSubscription;
  StreamSubscription? _connectivitySubscription;

  List<Price> _rawPrices = [];
  List<Price> _filteredPrices = [];

  Position? _currentPosition;
  bool _locationPermissionGranted = false;
  bool _isOffline = false;
  bool _isLoading = false;

  SortOption _sortOption = SortOption.priceLowToHigh;
  double _maxPriceFilter = 2000.0;
  String? _activeProductId;

  List<Price> get filteredPrices => _filteredPrices;
  Position? get currentPosition => _currentPosition;
  bool get locationPermissionGranted => _locationPermissionGranted;
  bool get isOffline => _isOffline;
  bool get isLoading => _isLoading;
  SortOption get sortOption => _sortOption;
  double get maxPriceFilter => _maxPriceFilter;

  WholesalerListProvider({FirestoreService? firestoreService})
      : _firestoreService = firestoreService ?? FirestoreService() {
    _initConnectivity();
    _initLocation();
  }

  /// Check and listen to network connectivity changes to display offline banner.
  void _initConnectivity() {
    Connectivity().checkConnectivity().then((results) {
      _updateOfflineStatus(results);
    });

    Connectivity().onConnectivityChanged.listen((results) {
      _updateOfflineStatus(results);
    });
  }

  void _updateOfflineStatus(dynamic results) {
    if (results is List) {
      _isOffline = results.isEmpty || results.contains(ConnectivityResult.none);
    } else if (results is ConnectivityResult) {
      _isOffline = results == ConnectivityResult.none;
    } else {
      _isOffline = false;
    }
    notifyListeners();
  }

  /// Request GPS permission and fetch the device's current location.
  Future<void> _initLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _locationPermissionGranted = false;
        notifyListeners();
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.always || permission == LocationPermission.whileInUse) {
        _locationPermissionGranted = true;
        _currentPosition = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.medium,
        );
        _applySortingAndFiltering();
      } else {
        _locationPermissionGranted = false;
      }
      notifyListeners();
    } catch (e) {
      print("Error getting location: $e");
    }
  }

  /// Streams the list of joined price documents for a product and updates the view.
  void loadWholesalersForProduct(String productId) {
    _isLoading = true;
    _activeProductId = productId;
    notifyListeners();

    _pricesSubscription?.cancel();
    _pricesSubscription = _firestoreService.streamPricesForProduct(productId).listen((prices) {
      _rawPrices = prices;
      _isLoading = false;
      _applySortingAndFiltering();
    });
  }

  /// Updates the active sort selection and triggers sorting.
  void setSortOption(SortOption option) {
    _sortOption = option;
    _applySortingAndFiltering();
  }

  /// Updates the price ceiling range filter and triggers filtering.
  void setMaxPriceFilter(double maxPrice) {
    _maxPriceFilter = maxPrice;
    _applySortingAndFiltering();
  }

  /// Processes local filtering and sorting based on user selections.
  void _applySortingAndFiltering() {
    List<Price> list = List.from(_rawPrices);

    // Apply Price Slider Filter
    list = list.where((price) => price.price <= _maxPriceFilter).toList();

    // Apply Sorting Options
    if (_sortOption == SortOption.priceLowToHigh) {
      list.sort((a, b) => a.price.compareTo(b.price));
    } else if (_sortOption == SortOption.priceHighToLow) {
      list.sort((a, b) => b.price.compareTo(a.price));
    } else if (_sortOption == SortOption.nearest && _currentPosition != null) {
      list.sort((a, b) {
        if (a.wholesaler == null || b.wholesaler == null) return 0;
        final distA = DistanceUtil.calculateDistanceInKm(
          _currentPosition!.latitude,
          _currentPosition!.longitude,
          a.wholesaler!.location.latitude,
          a.wholesaler!.location.longitude,
        );
        final distB = DistanceUtil.calculateDistanceInKm(
          _currentPosition!.latitude,
          _currentPosition!.longitude,
          b.wholesaler!.location.latitude,
          b.wholesaler!.location.longitude,
        );
        return distA.compareTo(distB);
      });
    }

    _filteredPrices = list;
    notifyListeners();
  }

  /// Computes distance from current location to wholesaler for a price offering.
  double getDistanceForPrice(Price price) {
    if (_currentPosition == null || price.wholesaler == null) return -1;
    return DistanceUtil.calculateDistanceInKm(
      _currentPosition!.latitude,
      _currentPosition!.longitude,
      price.wholesaler!.location.latitude,
      price.wholesaler!.location.longitude,
    );
  }

  @override
  void dispose() {
    _pricesSubscription?.cancel();
    _connectivitySubscription?.cancel();
    super.dispose();
  }
}
