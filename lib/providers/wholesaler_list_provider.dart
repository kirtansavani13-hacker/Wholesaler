import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/price.dart';
import '../models/wholesaler.dart';
import '../utils/distance_util.dart';

enum SortOption { priceLowToHigh, priceHighToLow, nearest }

class WholesalerListProvider extends ChangeNotifier {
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

  WholesalerListProvider() {
    _initConnectivity();
    _initLocation();
  }

  void _initConnectivity() {
    Connectivity().checkConnectivity().then((results) {
      _updateOfflineStatus(results);
    });

    _connectivitySubscription = Connectivity().onConnectivityChanged.listen((results) {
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

  Future<void> loadWholesalersForProduct(String productId) async {
    _isLoading = true;
    _activeProductId = productId;
    notifyListeners();

    try {
      final res = await Supabase.instance.client
          .from('prices')
          .select('*, wholesalers(*)')
          .eq('product_id', productId);
          
      _rawPrices = (res as List).map((e) {
        final price = Price.fromJson(e);
        if (e['wholesalers'] != null) {
          price.wholesaler = Wholesaler.fromJson(e['wholesalers']);
        }
        return price;
      }).toList();
    } catch (e) {
      print('Error loading wholesalers: $e');
    }

    _isLoading = false;
    _applySortingAndFiltering();
  }

  void setSortOption(SortOption option) {
    _sortOption = option;
    _applySortingAndFiltering();
  }

  void setMaxPriceFilter(double maxPrice) {
    _maxPriceFilter = maxPrice;
    _applySortingAndFiltering();
  }

  void _applySortingAndFiltering() {
    List<Price> list = List.from(_rawPrices);

    list = list.where((price) => price.price <= _maxPriceFilter).toList();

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
          a.wholesaler!.latitude,
          a.wholesaler!.longitude,
        );
        final distB = DistanceUtil.calculateDistanceInKm(
          _currentPosition!.latitude,
          _currentPosition!.longitude,
          b.wholesaler!.latitude,
          b.wholesaler!.longitude,
        );
        return distA.compareTo(distB);
      });
    }

    _filteredPrices = list;
    notifyListeners();
  }

  double getDistanceForPrice(Price price) {
    if (_currentPosition == null || price.wholesaler == null) return -1;
    return DistanceUtil.calculateDistanceInKm(
      _currentPosition!.latitude,
      _currentPosition!.longitude,
      price.wholesaler!.latitude,
      price.wholesaler!.longitude,
    );
  }

  @override
  void dispose() {
    _connectivitySubscription?.cancel();
    super.dispose();
  }
}
