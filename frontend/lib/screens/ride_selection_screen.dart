import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:travo_flutter/screens/ride_tracking_screen.dart';
import 'package:travo_flutter/utils/map_utils.dart';
import 'package:travo_flutter/utils/marker_generator.dart';

class RideSelectionScreen extends StatefulWidget {
  final String pickup;
  final String drop;
  final String? selectedRideType;

  const RideSelectionScreen({
    super.key,
    required this.pickup,
    required this.drop,
    this.selectedRideType,
  });

  @override
  State<RideSelectionScreen> createState() => _RideSelectionScreenState();
}

enum SelectionStep { confirmPickup, routePreview, vehicleSelection }

class _RideSelectionScreenState extends State<RideSelectionScreen> {
  SelectionStep _currentStep = SelectionStep.confirmPickup;
  String? _selectedRide;
  bool _isSearching = false;
  bool _isMapGestureEnabled = true;

  GoogleMapController? mapController;
  LatLng? _pickupLocation;
  LatLng? _dropLocation;
  final Set<Marker> _markers = {};
  final Set<Polyline> _polylines = {};

  Timer? _mockDriverTimer;
  Map<String, BitmapDescriptor> _customIcons = {};
  
  // Animation variables for the vehicle preview along the route
  List<LatLng> _routePoints = [];
  int _currentRouteIndex = 0;
  Set<Marker> _nearbyDrivers = {};

  @override
  void initState() {
    super.initState();
    _loadCustomIcons();
    _selectedRide = widget.selectedRideType;
    _setupMapData();
  }

  void _loadCustomIcons() async {
    for (var ride in _rideOptions) {
      final String rideId = ride["id"].toString().toLowerCase();
      String assetPath = 'assets/bike_marker.png';
      if (rideId.contains('bike')) {
        assetPath = 'assets/bike_marker.png';
      } else if (rideId.contains('auto') || rideId.contains('rickshaw')) {
        assetPath = 'assets/auto_marker.png';
      } else if (rideId.contains('car')) {
        assetPath = 'assets/car_marker.png';
      }

      try {
        _customIcons[ride["id"]] = await MarkerGenerator.createMarkerFromAsset(assetPath, 90);
      } catch (e) {
        _customIcons[ride["id"]] = await MarkerGenerator.createVehicleMarker(ride["icon"], ride["color"]);
      }
    }
    if (mounted) setState(() {});
  }

  void _setupMapData() {
    if (widget.pickup.isEmpty || widget.drop.isEmpty) return;

    Future.delayed(const Duration(milliseconds: 600), () async {
      if (!mounted) return;
      
      // Setting primary coordinates
      final pickupLatlng = const LatLng(28.4744, 77.5030);
      final dropLatlng = const LatLng(28.4680, 77.5100);

      setState(() {
        _pickupLocation = pickupLatlng;
        _dropLocation = dropLatlng;
      });

      // Fetch dynamic route points via Google Maps Directions API using our util
      final polylineCoordinates = await MapUtils.getRoutePolyline(pickupLatlng, dropLatlng);

      if (!mounted) return;

      setState(() {
        _routePoints = polylineCoordinates;
      });

      setState(() {
        _markers.add(
          Marker(
            markerId: const MarkerId("pickup"),
            position: _pickupLocation!,
            icon: BitmapDescriptor.defaultMarkerWithHue(
              BitmapDescriptor.hueGreen,
            ),
          ),
        );
        _markers.add(
          Marker(
            markerId: const MarkerId("drop"),
            position: _dropLocation!,
            icon: BitmapDescriptor.defaultMarkerWithHue(
              BitmapDescriptor.hueRed,
            ),
          ),
        );
        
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
            // Fallback straight line
            _polylines.add(
              Polyline(
                polylineId: const PolylineId("route"),
                color: Colors.blue,
                width: 4,
                points: [_pickupLocation!, _dropLocation!],
              ),
            );
        }
      });
      
      _adjustCameraToFitRoute();
      _startRoutePreviewAnimation();
    });
  }

  void _startRoutePreviewAnimation() {
    // Animate a single marker smoothly along the fetched route AND multiple roaming drivers near pickup
    _mockDriverTimer = Timer.periodic(const Duration(milliseconds: 300), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      
      if (_routePoints.isEmpty || _selectedRide == null || !_customIcons.containsKey(_selectedRide) || _pickupLocation == null) return;

      setState(() {
        _currentRouteIndex = (_currentRouteIndex + 1) % _routePoints.length;
        
        final t = DateTime.now().millisecondsSinceEpoch / 1000.0;
        final currentIcon = _customIcons[_selectedRide]!;
        
        _nearbyDrivers = {
          Marker(
            markerId: const MarkerId("mock_driver_1"),
            position: LatLng(
              _pickupLocation!.latitude + 0.003 * sin(t + 1),
              _pickupLocation!.longitude + 0.003 * cos(t + 1),
            ),
            rotation: (t * 20) % 360,
            icon: currentIcon,
          ),
          Marker(
            markerId: const MarkerId("mock_driver_2"),
            position: LatLng(
              _pickupLocation!.latitude + 0.004 * cos(t + 2),
              _pickupLocation!.longitude + 0.004 * sin(t + 2),
            ),
            rotation: (t * 30 + 90) % 360,
            icon: currentIcon,
          ),
          Marker(
            markerId: const MarkerId("mock_driver_3"),
            position: LatLng(
              _pickupLocation!.latitude - 0.002 * sin(t),
              _pickupLocation!.longitude - 0.003 * cos(t),
            ),
            rotation: (t * 15 + 180) % 360,
            icon: currentIcon,
          )
        };
      });
    });
  }

  void _adjustCameraToFitRoute() {
      if (mapController != null && _pickupLocation != null && _dropLocation != null) {
          LatLngBounds bounds = LatLngBounds(
            southwest: LatLng(
              _pickupLocation!.latitude < _dropLocation!.latitude
                  ? _pickupLocation!.latitude
                  : _dropLocation!.latitude,
              _pickupLocation!.longitude < _dropLocation!.longitude
                  ? _pickupLocation!.longitude
                  : _dropLocation!.longitude,
            ),
            northeast: LatLng(
              _pickupLocation!.latitude > _dropLocation!.latitude
                  ? _pickupLocation!.latitude
                  : _dropLocation!.latitude,
              _pickupLocation!.longitude > _dropLocation!.longitude
                  ? _pickupLocation!.longitude
                  : _dropLocation!.longitude,
            ),
          );
          mapController!.animateCamera(CameraUpdate.newLatLngBounds(bounds, 50));
      }
  }

  Set<Marker> get _activeMarkers {
    Set<Marker> markers = Set.from(_markers);
    
    // Add the animated vehicle marker if a ride is selected and route is available
    if (_currentStep != SelectionStep.confirmPickup && _selectedRide != null && _routePoints.isNotEmpty && _customIcons.containsKey(_selectedRide)) {
      
      // Add multiple roaming drivers around pickup
      markers.addAll(_nearbyDrivers);

      LatLng currentPos = _routePoints[_currentRouteIndex];
      
      // Calculate rotation angle to make icon face the path direction
      double rotation = 0;
      if (_currentRouteIndex < _routePoints.length - 1) {
        LatLng nextPos = _routePoints[_currentRouteIndex + 1];
        rotation = atan2(
          nextPos.longitude - currentPos.longitude,
          nextPos.latitude - currentPos.latitude,
        ) * 180 / pi;
      }
      
      markers.add(
        Marker(
          markerId: const MarkerId("animated_vehicle"),
          position: currentPos,
          rotation: rotation,
          anchor: const Offset(0.5, 0.5),
          zIndex: 2, // render above the pickup and route
          icon: _customIcons[_selectedRide]!,
        )
      );
    }
    
    return markers;
  }

  Set<Polyline> get _activePolylines {
    if (_currentStep == SelectionStep.confirmPickup) return {};
    return _polylines;
  }

  final List<Map<String, dynamic>> _rideOptions = [
    {
      "id": "Bike",
      "name": "Bike",
      "time": "2 mins away",
      "dropTime": "Drop 6:25 pm",
      "price": "₹141",
      "icon": Icons.two_wheeler,
      "color": Colors.blue,
      "recommended": true,
    },
    {
      "id": "Bike Lite",
      "name": "Bike Lite",
      "time": "4 mins away",
      "dropTime": "Drop 6:30 pm",
      "price": "₹129",
      "icon": Icons.electric_bike,
      "color": Colors.lightBlue,
      "recommended": false,
    },
    {
      "id": "Auto",
      "name": "Auto",
      "time": "3 mins away",
      "dropTime": "Drop 6:35 pm",
      "price": "₹193",
      "icon": Icons.electric_rickshaw,
      "color": Colors.orange,
      "recommended": false,
    },
    {
      "id": "E-Rickshaw",
      "name": "E-Rickshaw",
      "time": "4 mins away",
      "dropTime": "Drop 6:40 pm",
      "price": "₹150",
      "icon": Icons.electric_rickshaw,
      "color": Colors.green,
      "recommended": false,
    },
    {
      "id": "Auto Priority",
      "name": "Auto Priority",
      "time": "1 min away",
      "dropTime": "Drop 6:30 pm",
      "price": "₹213",
      "icon": Icons.electric_rickshaw,
      "color": Colors.deepOrange,
      "recommended": false,
    },
    {
      "id": "Car",
      "name": "Car",
      "time": "5 mins away",
      "dropTime": "Drop 6:40 pm",
      "price": "₹299",
      "icon": Icons.directions_car,
      "color": Colors.grey.shade700,
      "recommended": false,
    },
  ];

  void _bookRide() {
    if (_selectedRide == null) return;

    // Find basefare from current selection (extract integer from like "₹141")
    final selectedOption = _rideOptions.firstWhere((ride) => ride["id"] == _selectedRide);
    int baseFare = 0;
    try {
      baseFare = int.parse(selectedOption["price"].replaceAll(RegExp(r'[^0-9]'), ''));
    } catch (e) {
      baseFare = 150; // fallback
    }

    // Hide map to prevent OpenGL context crash during transition
    setState(() {
      _isSearching = true; // We'll use this just to hide the map locally before transition
    });

    // Short delay to allow map to unmount cleanly, then navigate
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => RideTrackingScreen(
              pickupLocation: _pickupLocation,
              dropLocation: _dropLocation,
              selectedRideType: _selectedRide, // Pass to tracking screen
              pickupAddress: widget.pickup,
              dropAddress: widget.drop,
              baseFare: baseFare, // Pass extracted fare
            ),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _mockDriverTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Full Screen Google Map
          Positioned.fill(
            child: _pickupLocation == null || _dropLocation == null
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFFFFC107)),
                  )
                : _isSearching
                ? Container(
                    color: Colors.white,
                  ) // Hide map during transition to prevent black glitch
                : GoogleMap(
                    onMapCreated: (controller) {
                      mapController = controller;
                      // Delay slightly to ensure map layout is complete
                      Future.delayed(const Duration(milliseconds: 300), () {
                        if (mounted) _adjustCameraToFitRoute();
                      });
                    },
                    initialCameraPosition: CameraPosition(
                      target: _pickupLocation!,
                      zoom: 14.0,
                    ),
                    markers: _activeMarkers,
                    polylines: _activePolylines,
                    myLocationEnabled: false,
                    myLocationButtonEnabled: false,
                    zoomControlsEnabled: false,
                    mapToolbarEnabled: false,
                    zoomGesturesEnabled: _currentStep == SelectionStep.confirmPickup && _isMapGestureEnabled,
                    scrollGesturesEnabled: _currentStep == SelectionStep.confirmPickup && _isMapGestureEnabled,
                    tiltGesturesEnabled: _currentStep == SelectionStep.confirmPickup && _isMapGestureEnabled,
                    rotateGesturesEnabled: _currentStep == SelectionStep.confirmPickup && _isMapGestureEnabled,
                  ),
          ),

          // Top Header (Back Button)
          Positioned(
            top: 50,
            left: 16,
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
                ),
                child: const Icon(Icons.arrow_back, color: Colors.black),
              ),
            ),
          ),

          // Bottom Sheet Segment
          Align(
            alignment: Alignment.bottomCenter,
            child: MouseRegion(
              onEnter: (_) {
                setState(() {
                  _isMapGestureEnabled = false;
                });
              },
              onExit: (_) {
                setState(() {
                  _isMapGestureEnabled = true;
                });
              },
              child: Listener(
                onPointerDown: (_) {
                  setState(() {
                    _isMapGestureEnabled = false;
                  });
                },
                onPointerUp: (_) {
                  setState(() {
                    _isMapGestureEnabled = true;
                  });
                },
                onPointerCancel: (_) {
                  setState(() {
                    _isMapGestureEnabled = true;
                  });
                },
                child: GestureDetector(
                  onTap: () {},
                  onVerticalDragStart: (_) {},
                  onVerticalDragUpdate: (_) {},
                  behavior: HitTestBehavior.opaque,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 10,
                          offset: Offset(0, -5),
                        ),
                      ],
                    ),
                    child: _isSearching
                        ? Container(
                            height: 200,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.vertical(
                                top: Radius.circular(24),
                              ),
                            ),
                            child: const Center(
                              child: CircularProgressIndicator(
                                color: Color(0xFFFFC107),
                              ),
                            ),
                          )
                        : _buildBottomSheetContent(),
                  ),
                ),
              ),
            ),
          ),
          
          // Pickup Confirm Top Label overlay
          if (_currentStep == SelectionStep.confirmPickup)
            Positioned(
              top: MediaQuery.of(context).size.height * 0.4,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1F2937),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    "Pickup Point",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _onConfirmPickup() {
    setState(() {
      _currentStep = SelectionStep.routePreview;
    });

    _adjustCameraToFitRoute();

    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) {
        setState(() {
          _currentStep = SelectionStep.vehicleSelection;
        });
      }
    });
  }

  Widget _buildBottomSheetContent() {
    switch (_currentStep) {
      case SelectionStep.confirmPickup:
        return _buildConfirmPickupState();
      case SelectionStep.routePreview:
        return Container(
          height: 100,
          color: Colors.white,
          child: const Center(
            child: CircularProgressIndicator(color: Color(0xFFFFC107)),
          ),
        );
      case SelectionStep.vehicleSelection:
        return _buildSelectionState();
    }
  }

  Widget _buildConfirmPickupState() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Double check pickup point",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(Icons.location_on, color: Colors.green, size: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Pickup address",
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    Text(
                      widget.pickup.isEmpty ? 'Your Location' : widget.pickup,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1F2937),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _onConfirmPickup,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1F2937),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
              child: const Text(
                "Confirm pickup",
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectionState() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),

        // Ride Options List
        SizedBox(
          height: 320,
          child: ListView.separated(
            physics: const ClampingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            itemCount: _rideOptions.length,
            separatorBuilder: (c, i) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final ride = _rideOptions[index];
              final isSelected = _selectedRide == ride["id"];

              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedRide = ride["id"];
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFFFFFBEB)
                        : Colors.white, // Active Yellow tint
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFFFFC107)
                          : Colors.grey.shade200,
                      width: isSelected ? 2 : 1,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: const Color(0xFFFFC107).withOpacity(0.2),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ]
                        : [],
                  ),
                  child: Row(
                    children: [
                      // Car icon block
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: ride["color"].withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          ride["icon"],
                          color: ride["color"],
                          size: 30,
                        ),
                      ),
                      const SizedBox(width: 16),
                      // Text Segment
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  ride["name"],
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1F2937),
                                  ),
                                ),
                                if (ride["recommended"]) ...[
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.green.shade100,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      "Recommended",
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.green.shade700,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "${ride["time"]} • ${ride["dropTime"]}",
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Price
                      Text(
                        ride["price"],
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1F2937),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),

        // Bottom Payment & Book Row
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.grey.shade200,
                blurRadius: 4,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: SafeArea(
            bottom: true,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.money, color: Colors.green, size: 24),
                        const SizedBox(width: 8),
                        const Text(
                          "Cash",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          Icons.keyboard_arrow_down,
                          color: Colors.grey.shade600,
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        const Icon(
                          Icons.local_offer,
                          color: Color(0xFF2563EB),
                          size: 18,
                        ),
                        const SizedBox(width: 4),
                        const Text(
                          "Offers",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2563EB),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _selectedRide != null ? _bookRide : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _selectedRide != null
                          ? const Color(0xFFFFC107)
                          : Colors.grey.shade300,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      _selectedRide != null
                          ? "Book Ride"
                          : "Select a Ride",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: _selectedRide != null
                            ? Colors.black
                            : Colors.grey.shade500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // Search state is now handled in ride_tracking_screen
  // We removed _buildSearchingState from here.
}
