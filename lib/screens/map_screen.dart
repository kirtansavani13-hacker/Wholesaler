import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:wholesale_price_finder/l10n/app_localizations.dart';
import '../models/price.dart';
import '../utils/format_util.dart';

class MapScreen extends StatefulWidget {
  final List<Price> prices;
  final String productName;
  final Position? userPosition;

  const MapScreen({
    Key? key,
    required this.prices,
    required this.productName,
    this.userPosition,
  }) : super(key: key);

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  GoogleMapController? _mapController;
  final Set<Marker> _markers = {};

  @override
  void initState() {
    super.initState();
    _buildMarkers();
  }

  @override
  void didUpdateWidget(MapScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    _buildMarkers();
  }

  void _buildMarkers() {
    _markers.clear();

    // User Location Marker
    if (widget.userPosition != null) {
      _markers.add(
        Marker(
          markerId: const MarkerId('user_location'),
          position: LatLng(widget.userPosition!.latitude, widget.userPosition!.longitude),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
          infoWindow: const InfoWindow(title: 'My Location'),
        ),
      );
    }

    // Wholesalers Markers
    for (final price in widget.prices) {
      final wholesaler = price.wholesaler;
      if (wholesaler == null) continue;

      _markers.add(
        Marker(
          markerId: MarkerId(price.id),
          position: LatLng(wholesaler.location.latitude, wholesaler.location.longitude),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
          infoWindow: InfoWindow(
            title: wholesaler.name,
            snippet: "${FormatUtil.formatPrice(price.price)}/${price.unit} • Tap window to Call",
            onTap: () => _callWholesaler(wholesaler.phone),
          ),
        ),
      );
    }
    setState(() {});
  }

  Future<void> _callWholesaler(String phone) async {
    final cleanPhone = phone.replaceAll(RegExp(r'\s+'), '');
    final Uri url = Uri.parse('tel:$cleanPhone');
    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url);
      }
    } catch (e) {
      debugPrint("Error calling from map info window: $e");
    }
  }

  void _recenterOnUser() {
    if (_mapController != null && widget.userPosition != null) {
      _mapController!.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: LatLng(widget.userPosition!.latitude, widget.userPosition!.longitude),
            zoom: 14.5,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    // Determine initial camera position
    LatLng initialTarget = const LatLng(22.3072, 70.8022); // Rajkot default
    if (widget.userPosition != null) {
      initialTarget = LatLng(widget.userPosition!.latitude, widget.userPosition!.longitude);
    } else if (widget.prices.isNotEmpty && widget.prices.first.wholesaler != null) {
      initialTarget = LatLng(
        widget.prices.first.wholesaler!.location.latitude,
        widget.prices.first.wholesaler!.location.longitude,
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text("${widget.productName} - ${l10n.appTitle}"),
        backgroundColor: const Color(0xFF1976D2),
        foregroundColor: Colors.white,
      ),
      body: GoogleMap(
        initialCameraPosition: CameraPosition(
          target: initialTarget,
          zoom: widget.userPosition != null ? 14.0 : 10.0,
        ),
        markers: _markers,
        myLocationEnabled: widget.userPosition != null,
        myLocationButtonEnabled: false, // Custom floating button styled instead
        onMapCreated: (GoogleMapController controller) {
          _mapController = controller;
        },
      ),
      floatingActionButton: widget.userPosition != null
          ? FloatingActionButton.extended(
              onPressed: _recenterOnUser,
              icon: const Icon(Icons.my_location),
              label: Text(l10n.myLocation),
              backgroundColor: const Color(0xFF1976D2),
              foregroundColor: Colors.white,
            )
          : null,
    );
  }
}
