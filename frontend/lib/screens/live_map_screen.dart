import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:travo_flutter/utils/map_utils.dart';

class LiveMapScreen extends StatefulWidget {
  const LiveMapScreen({super.key});

  @override
  State<LiveMapScreen> createState() => _LiveMapScreenState();
}

class _LiveMapScreenState extends State<LiveMapScreen> {
  GoogleMapController? mapController;

  // Initial Location: Dankaur, UP
  final LatLng _pickupLocation = const LatLng(28.4744, 77.5030);

  // Dummy drop location nearby
  final LatLng _dropLocation = const LatLng(28.4680, 77.5100);

  final Set<Marker> _markers = {};
  final Set<Polyline> _polylines = {};

  @override
  void initState() {
    super.initState();
    _setupMapData();
  }

  void _setupMapData() async {
    // 1. Setup Markers
    setState(() {
      _markers.add(
        Marker(
          markerId: const MarkerId("pickup"),
          position: _pickupLocation,
          infoWindow: const InfoWindow(title: "Pickup: Dankaur"),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        ),
      );

      _markers.add(
        Marker(
          markerId: const MarkerId("drop"),
          position: _dropLocation,
          infoWindow: const InfoWindow(title: "Drop Location"),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        ),
      );
    });

    // Fetch dynamic route points
    final polylineCoordinates = await MapUtils.getRoutePolyline(_pickupLocation, _dropLocation);
    
    if (!mounted) return;

    setState(() {
      if (polylineCoordinates.isNotEmpty) {
        _polylines.add(
          Polyline(
            polylineId: const PolylineId("route"),
            color: Colors.blue,
            width: 4,
            points: polylineCoordinates,
          ),
        );
      } else {
        _polylines.add(
          Polyline(
            polylineId: const PolylineId("route"),
            color: Colors.blue,
            width: 4,
            points: [_pickupLocation, _dropLocation],
          ),
        );
      }
    });

    _adjustCameraToFitRoute();
  }

  void _adjustCameraToFitRoute() {
    if (_pickupLocation != null && _dropLocation != null) {
      LatLngBounds bounds = LatLngBounds(
        southwest: LatLng(
          _pickupLocation.latitude < _dropLocation.latitude
              ? _pickupLocation.latitude
              : _dropLocation.latitude,
          _pickupLocation.longitude < _dropLocation.longitude
              ? _pickupLocation.longitude
              : _dropLocation.longitude,
        ),
        northeast: LatLng(
          _pickupLocation.latitude > _dropLocation.latitude
              ? _pickupLocation.latitude
              : _dropLocation.latitude,
          _pickupLocation.longitude > _dropLocation.longitude
              ? _pickupLocation.longitude
              : _dropLocation.longitude,
        ),
      );
      // Delay to ensure the map widget is fully rendered before animation
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted && mapController != null) {
            mapController!.animateCamera(CameraUpdate.newLatLngBounds(bounds, 50));
        }
      });
    }
  }

  void _onMapCreated(GoogleMapController controller) {
    mapController = controller;
    _adjustCameraToFitRoute();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Full Screen Google Map
          GoogleMap(
            onMapCreated: _onMapCreated,
            initialCameraPosition: CameraPosition(
              target: _pickupLocation,
              zoom: 14.0,
            ),
            markers: _markers,
            polylines: _polylines,
            myLocationEnabled: false,
            myLocationButtonEnabled: true,
            zoomControlsEnabled: false,
            mapToolbarEnabled: false,
          ),

          // Custom Back Button for mobile-first layout
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Align(
                alignment: Alignment.topLeft,
                child: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 6,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.arrow_back, color: Colors.black),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
