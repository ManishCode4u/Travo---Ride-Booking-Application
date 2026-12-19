import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:travo_flutter/utils/map_utils.dart';
import 'package:travo_flutter/utils/marker_generator.dart';
import 'package:travo_flutter/screens/chat_screen.dart';
import 'package:travo_flutter/screens/trip_details_screen.dart';

class RideTrackingScreen extends StatefulWidget {
  final LatLng? pickupLocation;
  final LatLng? dropLocation;
  final String? selectedRideType;
  final String? pickupAddress;
  final String? dropAddress;
  final int baseFare;

  const RideTrackingScreen({
    super.key,
    this.pickupLocation,
    this.dropLocation,
    this.selectedRideType,
    this.pickupAddress,
    this.dropAddress,
    this.baseFare = 150,
  });

  @override
  State<RideTrackingScreen> createState() => _RideTrackingScreenState();
}

enum RideState { searching, driverAssigned, rideStarted, rideCompleted }

class DriverInfo {
  final String driverId;
  final String driverName;
  final String driverPhone;
  final double driverRating;
  final String vehicleModel;
  final String vehicleNumber;
  final String driverPhoto;

  DriverInfo({
    required this.driverId,
    required this.driverName,
    required this.driverPhone,
    required this.driverRating,
    required this.vehicleModel,
    required this.vehicleNumber,
    required this.driverPhoto,
  });
}

class _RideTrackingScreenState extends State<RideTrackingScreen> {
  // ================= CONFIGURATION =================
  // Set to true to display the KFC Promotional Ad Banner in the bottom sheet.
  // Set to false to hide/disable the advertisement area.
  final bool showPromoAd = true;
  // =================================================

  GoogleMapController? _mapController;

  LatLng pickupLocation = const LatLng(28.4744, 77.5030);
  LatLng? dropLocation;
  LatLng? driverLocation;

  RideState _rideState = RideState.searching;
  int _extraTip = 0;
  Timer? _mockDriverTimer;
  Timer? _animatingDriverTimer;
  Timer? _searchRouteTimer;
  Timer? _driverCancelSimulationTimer;
  double _searchRouteProgress = 0.0;
  Set<Marker> _nearbyDrivers = {};
  final Set<Polyline> _polylines = {};
  BitmapDescriptor? _bikeIcon;
  List<LatLng> _routePoints = [];
  List<LatLng> _driverRoutePoints = [];
  int _currentDriverPointIndex = 0;
  int _currentTripPointIndex = 0;
  double _driverRotation = 0.0;
  String _selectedPaymentMethod = 'Cash';

  // Active Driver Info details
  DriverInfo _currentDriver = DriverInfo(
    driverId: "d_456",
    driverName: "Pramod Y",
    driverPhone: "+919876543210",
    driverRating: 4.7,
    vehicleModel: "Hero Passion",
    vehicleNumber: "UP24U8905",
    driverPhoto: "https://i.pravatar.cc/150?img=11",
  );

  int _assignmentCount = 0;

  @override
  void initState() {
    super.initState();
    _loadCustomIcons();
    if (widget.pickupLocation != null) {
      pickupLocation = widget.pickupLocation!;
    }
    dropLocation = widget.dropLocation;

    _setupRoutePoints();
    _startNearbyDriversAnimation();
    _startSearchRouteAnimation();
    _simulateDriverSearch();
  }

  void _setupRoutePoints() async {
    if (dropLocation == null) return;
    final points = await MapUtils.getRoutePolyline(
      pickupLocation,
      dropLocation!,
    );

    if (mounted) {
      setState(() {
        _routePoints = points.isNotEmpty ? points : [pickupLocation, dropLocation!];

        _polylines.add(
          Polyline(
            polylineId: const PolylineId("main_route"),
            color: const Color(0xFF2563EB),
            width: 4,
            points: _routePoints,
          ),
        );
      });
    }
  }

  void _startSearchRouteAnimation() {
    _searchRouteTimer = Timer.periodic(const Duration(milliseconds: 30), (timer) {
      if (!mounted || _rideState != RideState.searching) {
        timer.cancel();
        return;
      }
      setState(() {
        _searchRouteProgress += 0.01;
        if (_searchRouteProgress > 1.0) {
          _searchRouteProgress = 0.0;
        }
      });
    });
  }

  void _startNearbyDriversAnimation() {
    _mockDriverTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || _rideState != RideState.searching) {
        timer.cancel();
        return;
      }
      setState(() {
        final t = DateTime.now().millisecondsSinceEpoch / 1000.0;
        _nearbyDrivers = {
          Marker(
            markerId: const MarkerId("mock_driver_1"),
            position: LatLng(
              pickupLocation.latitude + 0.003 * sin(t + 1),
              pickupLocation.longitude + 0.003 * cos(t + 1),
            ),
            rotation: (t * 20) % 360,
            icon: _bikeIcon ?? BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueCyan),
          ),
          Marker(
            markerId: const MarkerId("mock_driver_2"),
            position: LatLng(
              pickupLocation.latitude + 0.004 * cos(t + 2),
              pickupLocation.longitude + 0.004 * sin(t + 2),
            ),
            rotation: (t * 30 + 90) % 360,
            icon: _bikeIcon ?? BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueCyan),
          ),
        };
      });
    });
  }

  void _loadCustomIcons() async {
    IconData icon = Icons.two_wheeler;
    Color color = Colors.blue;
    String assetPath = 'assets/bike_marker.png';

    final type = widget.selectedRideType?.toLowerCase() ?? 'bike';
    if (type.contains('bike')) {
      assetPath = 'assets/bike_marker.png';
      if (type.contains('lite')) {
        icon = Icons.electric_bike;
        color = Colors.lightBlue;
      } else {
        icon = Icons.two_wheeler;
        color = Colors.blue;
      }
    } else if (type.contains('auto') || type.contains('rickshaw')) {
      assetPath = 'assets/auto_marker.png';
      icon = Icons.electric_rickshaw;
      if (type.contains('priority')) {
        color = Colors.deepOrange;
      } else if (type.contains('e-')) {
        color = Colors.green;
      } else {
        color = Colors.orange;
      }
    } else if (type.contains('car')) {
      assetPath = 'assets/car_marker.png';
      icon = Icons.directions_car;
      color = Colors.grey.shade700;
    }

    try {
      _bikeIcon = await MarkerGenerator.createMarkerFromAsset(assetPath, 90);
    } catch (e) {
      try {
        _bikeIcon = await MarkerGenerator.createVehicleMarker(icon, color);
      } catch (_) {
        _bikeIcon = BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueCyan);
      }
    }

    if (mounted) setState(() {});
  }

  List<LatLng> _generateBezierRoute(LatLng start, LatLng end) {
    List<LatLng> points = [];
    double midLat = (start.latitude + end.latitude) / 2;
    double midLng = (start.longitude + end.longitude) / 2;
    double deltaLat = end.latitude - start.latitude;
    double deltaLng = end.longitude - start.longitude;
    
    // Perpendicular vector: (-deltaLng, deltaLat)
    double controlLat = midLat - deltaLng * 0.4;
    double controlLng = midLng + deltaLat * 0.4;
    
    int steps = 60; // 60 points makes animation smooth and fast
    for (int i = 0; i <= steps; i++) {
      double t = i / steps;
      double lat = (1 - t) * (1 - t) * start.latitude + 2 * (1 - t) * t * controlLat + t * t * end.latitude;
      double lng = (1 - t) * (1 - t) * start.longitude + 2 * (1 - t) * t * controlLng + t * t * end.longitude;
      points.add(LatLng(lat, lng));
    }
    return points;
  }

  @override
  void dispose() {
    _mockDriverTimer?.cancel();
    _animatingDriverTimer?.cancel();
    _searchRouteTimer?.cancel();
    _driverCancelSimulationTimer?.cancel();
    super.dispose();
  }

  void _simulateDriverSearch() {
    Future.delayed(const Duration(seconds: 4), () {
      if (mounted && _rideState == RideState.searching) {
        // Setup details for assigned driver
        _assignmentCount++;
        if (_assignmentCount == 1) {
          _currentDriver = DriverInfo(
            driverId: "d_456",
            driverName: "Pramod Y",
            driverPhone: "+919876543210",
            driverRating: 4.7,
            vehicleModel: "Hero Passion",
            vehicleNumber: "UP24U8905",
            driverPhoto: "https://i.pravatar.cc/150?img=11",
          );
        } else {
          // If first driver was cancelled, assign next driver
          _currentDriver = DriverInfo(
            driverId: "d_789",
            driverName: "Dhruv",
            driverPhone: "+919812345678",
            driverRating: 4.9,
            vehicleModel: "HERO HF Deluxe",
            vehicleNumber: "UP16AP8359",
            driverPhoto: "https://i.pravatar.cc/150?img=33",
          );
        }

        updateDriverLocation(
          pickupLocation.latitude - 0.004,
          pickupLocation.longitude - 0.004,
        );

        // Start auto-cancellation simulation timer (fires in 18 seconds)
        // This gives the user time to inspect SCREEN 1, but guarantees demonstrating SCREEN 4 driver cancellation.
        _startDriverCancelSimulationTimer();
      }
    });
  }

  void updateDriverLocation(double lat, double lng) {
    setState(() {
      driverLocation = LatLng(lat, lng);
      _rideState = RideState.driverAssigned;
    });

    _startDriverToPickupAnimation();
  }

  void _startDriverToPickupAnimation() {
    if (driverLocation == null) return;

    final start = driverLocation!;
    final end = pickupLocation;

    MapUtils.getRoutePolyline(start, end).then((points) {
      if (!mounted) return;
      setState(() {
        if (points.isNotEmpty) {
          _driverRoutePoints = points;
        } else {
          _driverRoutePoints = _generateBezierRoute(start, end);
        }
        _currentDriverPointIndex = 0;
      });
      _runDriverMovementTimer();
    });
  }

  void _runDriverMovementTimer() {
    _animatingDriverTimer?.cancel();
    if (_driverRoutePoints.isEmpty) return;

    _fitCameraToDriverAndPickup();

    int totalPoints = _driverRoutePoints.length;
    int intervalMs = (15000 / totalPoints).clamp(50, 300).toInt();

    _animatingDriverTimer = Timer.periodic(Duration(milliseconds: intervalMs), (timer) {
      if (!mounted || _rideState != RideState.driverAssigned) {
        timer.cancel();
        return;
      }

      setState(() {
        if (_currentDriverPointIndex < _driverRoutePoints.length) {
          driverLocation = _driverRoutePoints[_currentDriverPointIndex];

          // Calculate heading/rotation
          if (_currentDriverPointIndex < _driverRoutePoints.length - 1) {
            LatLng current = _driverRoutePoints[_currentDriverPointIndex];
            LatLng next = _driverRoutePoints[_currentDriverPointIndex + 1];
            _driverRotation = atan2(next.longitude - current.longitude, next.latitude - current.latitude) * 180 / pi;
          }

          _currentDriverPointIndex++;
        } else {
          timer.cancel();
          _simulateTripProgress();
        }
      });

      if (_currentDriverPointIndex % 15 == 0) {
        _fitCameraToDriverAndPickup();
      }
    });
  }

  void _fitCameraToDriverAndPickup() {
    if (_mapController == null || driverLocation == null) return;

    double minLat = min(pickupLocation.latitude, driverLocation!.latitude);
    double maxLat = max(pickupLocation.latitude, driverLocation!.latitude);
    double minLng = min(pickupLocation.longitude, driverLocation!.longitude);
    double maxLng = max(pickupLocation.longitude, driverLocation!.longitude);

    final latDelta = maxLat - minLat;
    minLat -= (latDelta * 0.8); // Shift center up so sheet doesn't cover path

    final bounds = LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );

    _mapController!.animateCamera(CameraUpdate.newLatLngBounds(bounds, 70.0));
  }

  void _simulateTripProgress() {
    _driverCancelSimulationTimer?.cancel(); // cancel any pending cancel simulation
    setState(() {
      _rideState = RideState.rideStarted;
      driverLocation = pickupLocation; // snap to pickup
      _currentTripPointIndex = 0;
    });

    if (dropLocation == null) {
      _finishRide();
      return;
    }

    if (_routePoints.isEmpty) {
      _routePoints = _generateBezierRoute(pickupLocation, dropLocation!);
    }

    _animatingDriverTimer?.cancel();

    // We want the trip to take around 15 seconds.
    int totalPoints = _routePoints.length;
    int intervalMs = (15000 / totalPoints).clamp(50, 300).toInt();

    _animatingDriverTimer = Timer.periodic(Duration(milliseconds: intervalMs), (timer) {
      if (!mounted || _rideState != RideState.rideStarted) {
        timer.cancel();
        return;
      }

      setState(() {
        if (_currentTripPointIndex < _routePoints.length) {
          driverLocation = _routePoints[_currentTripPointIndex];

          // Calculate heading
          if (_currentTripPointIndex < _routePoints.length - 1) {
            LatLng current = _routePoints[_currentTripPointIndex];
            LatLng next = _routePoints[_currentTripPointIndex + 1];
            _driverRotation = atan2(next.longitude - current.longitude, next.latitude - current.latitude) * 180 / pi;
          }

          _currentTripPointIndex++;
        } else {
          timer.cancel();
          _finishRide();
        }
      });

      if (_currentTripPointIndex % 10 == 0 && driverLocation != null) {
        _mapController?.animateCamera(CameraUpdate.newLatLng(driverLocation!));
      }
    });
  }

  void _finishRide() {
    setState(() {
      _rideState = RideState.rideCompleted;
      driverLocation = dropLocation ?? pickupLocation;
    });
    if (driverLocation != null && _mapController != null) {
      _mapController!.animateCamera(CameraUpdate.newLatLng(driverLocation!));
    }
  }

  // ================= DRIVER CANCEL SIMULATION =================
  void _startDriverCancelSimulationTimer() {
    _driverCancelSimulationTimer?.cancel();
    _driverCancelSimulationTimer = Timer(const Duration(seconds: 18), () {
      if (mounted && _rideState == RideState.driverAssigned) {
        _triggerDriverCancellation();
      }
    });
  }

  void _triggerDriverCancellation() {
    _driverCancelSimulationTimer?.cancel();
    _animatingDriverTimer?.cancel();

    // Show popup details
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircleAvatar(
                  radius: 32,
                  backgroundColor: Color(0xFFFEF2F2),
                  child: Icon(Icons.warning_amber_rounded, color: Colors.red, size: 40),
                ),
                const SizedBox(height: 16),
                const Text(
                  "Captain Cancelled",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1F2937)),
                ),
                const SizedBox(height: 12),
                const Text(
                  "Your captain has cancelled the ride.\nWe are finding another captain nearby.",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: Colors.grey, height: 1.4),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2563EB),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                    child: const Text("OK", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    // Automatically transition to searching state
    setState(() {
      _rideState = RideState.searching;
      driverLocation = null;
      _nearbyDrivers.clear();
    });

    _startNearbyDriversAnimation();
    _simulateDriverSearch();
  }

  // ================= USER CANCEL RIDE FLOW =================
  void _confirmCancelRide() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.all(24.0),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const CircleAvatar(
                  radius: 28,
                  backgroundColor: Color(0xFFFEF2F2),
                  child: Icon(Icons.warning_amber_rounded, color: Colors.red, size: 32),
                ),
                const SizedBox(height: 16),
                const Text(
                  "Cancel Ride?",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1F2937),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  "Cancellation charges may apply if the captain has already started moving towards your pickup location.",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: Colors.grey, height: 1.4),
                ),
                const SizedBox(height: 24),
                // Cancel Ride Button
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context); // Close first sheet
                      _showCancellationReasonsSheet(); // Open reasons sheet
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red.shade600,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                    child: const Text(
                      "Cancel Ride",
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // Call Captain Button
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      Navigator.pop(context);
                      final Uri url = Uri(scheme: 'tel', path: _currentDriver.driverPhone);
                      if (await canLaunchUrl(url)) await launchUrl(url);
                    },
                    icon: const Icon(Icons.phone, color: Color(0xFF1F2937)),
                    label: const Text(
                      "Call Captain",
                      style: TextStyle(color: Color(0xFF1F2937), fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Colors.grey.shade300, width: 1.5),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // Go Back Button
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFF3F4F6),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                    child: const Text(
                      "Go Back",
                      style: TextStyle(color: Color(0xFF4B5563), fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showCancellationReasonsSheet() {
    final List<String> reasons = [
      "Captain is taking too long ⏳",
      "Captain is not moving 🚗",
      "Wrong pickup address 📍",
      "Change of plans 🏠",
      "Captain asked to cancel 💬",
      "Other reason ⚙️",
    ];
    String? selectedReason;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 20),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const Text(
                      "Why do you want to cancel?",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      "Please select a reason to help us improve our service.",
                      style: TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                    const SizedBox(height: 16),
                    // Reasons list
                    ...reasons.map((reason) {
                      final isSelected = selectedReason == reason;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: isSelected ? const Color(0xFFEFF6FF) : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected ? const Color(0xFF2563EB) : Colors.grey.shade200,
                            width: isSelected ? 1.5 : 1,
                          ),
                        ),
                        child: ListTile(
                          title: Text(
                            reason,
                            style: TextStyle(
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                              color: isSelected ? const Color(0xFF2563EB) : const Color(0xFF1F2937),
                            ),
                          ),
                          trailing: isSelected
                              ? const Icon(Icons.check_circle, color: Color(0xFF2563EB))
                              : const Icon(Icons.circle_outlined, color: Colors.grey),
                          onTap: () {
                            setModalState(() {
                              selectedReason = reason;
                            });
                          },
                        ),
                      );
                    }).toList(),
                    const SizedBox(height: 20),
                    // Confirm Cancel Button
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: selectedReason == null
                            ? null
                            : () {
                                Navigator.pop(context); // Close reasons sheet
                                _cancelRideConfirmed();
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red.shade600,
                          disabledBackgroundColor: Colors.grey.shade200,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          elevation: 0,
                        ),
                        child: Text(
                          "Confirm Cancel",
                          style: TextStyle(
                            color: selectedReason == null ? Colors.grey.shade500 : Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _cancelRideConfirmed() {
    _driverCancelSimulationTimer?.cancel();
    _animatingDriverTimer?.cancel();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Ride cancelled successfully."),
        backgroundColor: Colors.red,
      ),
    );
    Navigator.popUntil(context, (route) => route.isFirst);
  }

  // ================= SOS MODAL FLOW =================
  void _showSOSEmergencySheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.security, color: Colors.red, size: 28),
                    SizedBox(width: 10),
                    Text(
                      "SOS Safety Center",
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.red),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  "Emergency assistance is available. Tap below to call emergency services instantly.",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),
                const SizedBox(height: 24),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFFEF2F2),
                    child: Icon(Icons.local_police, color: Colors.red),
                  ),
                  title: const Text("Call Police (100)", style: TextStyle(fontWeight: FontWeight.bold)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () async {
                    Navigator.pop(context);
                    final Uri url = Uri(scheme: 'tel', path: '100');
                    if (await canLaunchUrl(url)) await launchUrl(url);
                  },
                ),
                const Divider(),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFFEF2F2),
                    child: Icon(Icons.local_hospital, color: Colors.red),
                  ),
                  title: const Text("Call Ambulance (102)", style: TextStyle(fontWeight: FontWeight.bold)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () async {
                    Navigator.pop(context);
                    final Uri url = Uri(scheme: 'tel', path: '102');
                    if (await canLaunchUrl(url)) await launchUrl(url);
                  },
                ),
                const Divider(),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFEFF6FF),
                    child: Icon(Icons.share, color: Color(0xFF2563EB)),
                  ),
                  title: const Text("Share Live Status with Family", style: TextStyle(fontWeight: FontWeight.bold)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Emergency live location sent to your contacts!"),
                        backgroundColor: Colors.red,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        );
      },
    );
  }

  // ================= SHARE TRIP MODAL =================
  void _shareTripStatus() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const Text(
                  "Share Trip Status",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1F2937)),
                ),
                const SizedBox(height: 8),
                const Text(
                  "Let your family and friends know where you are.",
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),
                const SizedBox(height: 20),
                ListTile(
                  leading: const Icon(Icons.copy, color: Color(0xFF2563EB)),
                  title: const Text("Copy tracking link", style: TextStyle(fontWeight: FontWeight.bold)),
                  onTap: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Tracking link copied to clipboard!"),
                        backgroundColor: Color(0xFF2563EB),
                      ),
                    );
                  },
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.message, color: Colors.green),
                  title: const Text("Share via WhatsApp", style: TextStyle(fontWeight: FontWeight.bold)),
                  onTap: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Opening WhatsApp..."), backgroundColor: Colors.green),
                    );
                  },
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        );
      },
    );
  }

  // ================= MARKERS & POLYLINES =================
  Set<Marker> _buildMarkers() {
    Set<Marker> markers = {};

    markers.add(
      Marker(
        markerId: const MarkerId("pickup"),
        position: pickupLocation,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
      ),
    );

    if (dropLocation != null) {
      markers.add(
        Marker(
          markerId: const MarkerId("drop"),
          position: dropLocation!,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        ),
      );
    }

    if (driverLocation != null && (_rideState == RideState.driverAssigned || _rideState == RideState.rideStarted)) {
      markers.add(
        Marker(
          markerId: const MarkerId("driver"),
          position: driverLocation!,
          rotation: _driverRotation,
          anchor: const Offset(0.5, 0.5),
          icon: _bikeIcon ?? BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueCyan),
        ),
      );
    }

    if (_rideState == RideState.searching) {
      markers.addAll(_nearbyDrivers);
    }

    return markers;
  }

  Set<Polyline> _buildPolylines() {
    Set<Polyline> polylines = {};
    if (dropLocation != null) {
      List<LatLng> remainingRoute = _routePoints;
      if (_rideState == RideState.rideStarted && _currentTripPointIndex < _routePoints.length) {
        remainingRoute = _routePoints.sublist(_currentTripPointIndex);
      }
      polylines.add(
        Polyline(
          polylineId: const PolylineId("route"),
          color: const Color(0xFF2563EB),
          width: 4,
          points: remainingRoute.isNotEmpty ? remainingRoute : [pickupLocation, dropLocation!],
        ),
      );
    }
    if (_rideState == RideState.driverAssigned && driverLocation != null) {
      List<LatLng> remainingDriverRoute = [];
      if (_driverRoutePoints.isNotEmpty && _currentDriverPointIndex < _driverRoutePoints.length) {
        remainingDriverRoute = _driverRoutePoints.sublist(_currentDriverPointIndex);
      } else {
        remainingDriverRoute = [driverLocation!, pickupLocation];
      }
      polylines.add(
        Polyline(
          polylineId: const PolylineId("driver_route"),
          color: const Color(0xFF2563EB).withOpacity(0.7),
          width: 5,
          patterns: [PatternItem.dash(10), PatternItem.gap(10)],
          points: remainingDriverRoute,
        ),
      );
    }
    return polylines;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          _buildMap(),
          _buildTopHeader(),
          _buildFloatingActions(),
          _buildBottomSheet(),
        ],
      ),
    );
  }

  Widget _buildMap() {
    return Positioned.fill(
      child: GoogleMap(
        key: const ValueKey("ride_tracking_map"),
        onMapCreated: (controller) {
          _mapController = controller;
          Future.delayed(const Duration(milliseconds: 500), () {
            if (mounted) {
              _mapController!.animateCamera(
                CameraUpdate.newCameraPosition(
                  CameraPosition(target: pickupLocation, zoom: 15.2),
                ),
              );
            }
          });
        },
        initialCameraPosition: CameraPosition(
          target: pickupLocation,
          zoom: 14.5,
        ),
        markers: _buildMarkers(),
        polylines: _buildPolylines(),
        myLocationEnabled: false,
        myLocationButtonEnabled: false,
        zoomControlsEnabled: false,
        mapToolbarEnabled: false,
        padding: const EdgeInsets.only(bottom: 300),
      ),
    );
  }

  Widget _buildTopHeader() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8)],
                ),
                child: const Icon(Icons.arrow_back, color: Colors.black),
              ),
            ),
            if (_rideState == RideState.driverAssigned)
              GestureDetector(
                onTap: _triggerDriverCancellation,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade700,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8)],
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.flash_on, color: Colors.white, size: 16),
                      SizedBox(width: 4),
                      Text(
                        "Simulate Driver Cancel",
                        style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildFloatingActions() {
    // Hidden/shown only when driver is assigned or ride started
    if (_rideState != RideState.driverAssigned && _rideState != RideState.rideStarted) {
      return const SizedBox();
    }

    return Positioned(
      right: 16,
      bottom: MediaQuery.of(context).size.height * 0.40,
      child: Column(
        children: [
          // Share floating button
          GestureDetector(
            onTap: _shareTripStatus,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8)],
              ),
              child: const Icon(Icons.share, color: Color(0xFF2563EB)),
            ),
          ),
          const SizedBox(height: 12),
          // SOS button
          GestureDetector(
            onTap: _showSOSEmergencySheet,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: const BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10)],
              ),
              child: const Text(
                "SOS",
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomSheet() {
    if (_rideState == RideState.driverAssigned || _rideState == RideState.rideStarted) {
      return DraggableScrollableSheet(
        initialChildSize: 0.38,
        minChildSize: 0.38,
        maxChildSize: 0.85,
        builder: (context, scrollController) {
          return Container(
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
            child: ListView(
              controller: scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              children: [
                Center(
                  child: Container(
                    margin: const EdgeInsets.only(top: 12, bottom: 8),
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                _buildAssignedOrStartedStateContent(),
              ],
            ),
          );
        },
      );
    } else {
      // Fixed sheet for Searching and Completed
      return Align(
        alignment: Alignment.bottomCenter,
        child: Container(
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
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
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
                _buildStateContent(),
              ],
            ),
          ),
        ),
      );
    }
  }

  Widget _buildStateContent() {
    switch (_rideState) {
      case RideState.searching:
        return _buildSearchingState();
      case RideState.driverAssigned:
      case RideState.rideStarted:
        // Handled inside DraggableScrollableSheet
        return const SizedBox();
      case RideState.rideCompleted:
        return _buildCompletedState();
    }
  }

  Widget _buildSearchingState() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(
              children: [
                const TextSpan(
                  text: "Looking for your\n",
                  style: TextStyle(fontSize: 16, color: Color(0xFF1F2937)),
                ),
                TextSpan(
                  text: "${widget.selectedRideType ?? 'Bike'} ride",
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1F2937),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: List.generate(4, (index) {
              return Expanded(
                child: Container(
                  height: 4,
                  margin: EdgeInsets.only(right: index == 3 ? 0 : 8),
                  decoration: BoxDecoration(
                    color: index == 0 ? const Color(0xFF2563EB) : const Color(0xFFE5E7EB),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "${widget.selectedRideType ?? 'Bike'} ride",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "₹ ${widget.baseFare + _extraTip}",
                      style: const TextStyle(
                        color: Color(0xFF1F2937),
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                OutlinedButton(
                  onPressed: () {
                    // Open dialog of trip details during searching
                    showDialog(
                      context: context,
                      builder: (c) => AlertDialog(
                        backgroundColor: Colors.white,
                        title: const Text("Trip Summary"),
                        content: Text("Pickup: ${widget.pickupAddress}\nDrop: ${widget.dropAddress}\nFare: ₹${widget.baseFare}"),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(c), child: const Text("OK"))
                        ],
                      ),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                    side: BorderSide(color: Colors.grey.shade300),
                  ),
                  child: const Text("Details", style: TextStyle(color: Color(0xFF1F2937), fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          // Tip Adding Box
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade100),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.electric_bolt_rounded, color: Color(0xFFF59E0B), size: 28),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        "Increase your chances by adding extra tip",
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF1F2937)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [10, 20, 30, 40].map((amount) {
                    final isSelected = _extraTip == amount;
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _extraTip = isSelected ? 0 : amount;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: isSelected ? const Color(0xFF2563EB).withOpacity(0.5) : Colors.transparent,
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(color: Colors.grey.withOpacity(0.15), blurRadius: 4, offset: const Offset(0, 2)),
                          ],
                        ),
                        child: Text(
                          "+ ₹$amount",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: isSelected ? const Color(0xFF2563EB) : const Color(0xFF4B5563),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAssignedOrStartedStateContent() {
    // Screen 1: Driver Assigned bottom sheet layout
    final isProgress = _rideState == RideState.rideStarted;
    
    // Dynamic message for arrival
    double dist = _calculateDistance();
    int mins = (dist * 15).clamp(1, 15).toInt(); // simple ETA estimate

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Status & PIN row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isProgress ? "Ride in progress" : "Pickup in $mins mins",
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF047857), // emerald green status
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isProgress ? "Heading to drop location" : "Captain is moving towards you",
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              if (!isProgress)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F4F6),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: const Column(
                    children: [
                      Text(
                        "RIDE PIN",
                        style: TextStyle(fontSize: 9, color: Colors.grey, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 2),
                      Text(
                        "0279",
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1.5),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1),
          const SizedBox(height: 16),

          // Driver Information Row
          Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundImage: NetworkImage(_currentDriver.driverPhoto),
                backgroundColor: const Color(0xFFF3F4F6),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _currentDriver.driverName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(Icons.star, color: Color(0xFFFFC107), size: 16),
                        const SizedBox(width: 4),
                        Text(
                          "${_currentDriver.driverRating}",
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                        Text(
                          " • ${_currentDriver.vehicleModel}",
                          style: const TextStyle(color: Colors.grey, fontSize: 13, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  _currentDriver.vehicleNumber,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: Color(0xFF2563EB),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Buttons Row (Message, Call, Trip Details)
          Row(
            children: [
              // Message Button
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ChatScreen(
                          rideId: "ride_789",
                          driverId: _currentDriver.driverId,
                          driverName: _currentDriver.driverName,
                          driverPhoto: _currentDriver.driverPhoto,
                          vehicleNumber: _currentDriver.vehicleNumber,
                          driverPhone: _currentDriver.driverPhone,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.chat_bubble_outline, size: 18, color: Color(0xFF1F2937)),
                  label: const Text("Message", style: TextStyle(color: Color(0xFF1F2937), fontWeight: FontWeight.bold)),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    side: BorderSide(color: Colors.grey.shade300),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Call Button
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final Uri url = Uri(scheme: 'tel', path: _currentDriver.driverPhone);
                    if (await canLaunchUrl(url)) await launchUrl(url);
                  },
                  icon: const Icon(Icons.phone_outlined, size: 18, color: Color(0xFF1F2937)),
                  label: const Text("Call", style: TextStyle(color: Color(0xFF1F2937), fontWeight: FontWeight.bold)),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    side: BorderSide(color: Colors.grey.shade300),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Trip Details Button
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => TripDetailsScreen(
                          pickupAddress: widget.pickupAddress ?? "Your Pickup Location",
                          dropAddress: widget.dropAddress ?? "Drop Destination",
                          fareAmount: (widget.baseFare + _extraTip).toDouble(),
                          distanceKm: 4.8,
                          estimatedArrivalTime: isProgress ? "Reaching in 12 mins" : "Pickup in $mins mins",
                          initialPaymentMethod: _selectedPaymentMethod,
                          rideId: "RIDE_78904",
                          onCancelRide: _confirmCancelRide,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.info_outline, size: 18, color: Colors.white),
                  label: const Text("Trip Details", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(height: 1),
          const SizedBox(height: 16),

          // Pickup Address Details
          Row(
            children: [
              const Icon(Icons.location_on, color: Colors.green, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "PICKUP POINT",
                      style: TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      widget.pickupAddress ?? "Dankaur, Greater Noida",
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF1F2937)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // SCREEN 1: Advertisement and Promotional Area (Optional, Toggleable)
          if (showPromoAd) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFEA580C), Color(0xFFF97316)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(color: Colors.orange.withOpacity(0.2), blurRadius: 8, offset: const Offset(0, 4)),
                ],
              ),
              child: Row(
                children: [
                  const Icon(Icons.local_offer, color: Colors.white, size: 28),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "KFC Tasty Promo!",
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        SizedBox(height: 2),
                        Text(
                          "Get 1 Bucket Free on orders above ₹499. Use code: TRAVOKFC",
                          style: TextStyle(color: Colors.white70, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Promo Code Copied!"), backgroundColor: Colors.orange),
                      );
                    },
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    ),
                    child: const Text("Claim", style: TextStyle(color: Color(0xFFEA580C), fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ],
      ),
    );
  }

  Widget _buildCompletedState() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(
            child: Text(
              "Ride Completed",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1F2937)),
            ),
          ),
          const SizedBox(height: 20),
          Column(
            children: [
              const Text("Total Fare", style: TextStyle(fontSize: 13, color: Colors.grey)),
              const SizedBox(height: 4),
              Text(
                "₹${widget.baseFare + _extraTip}",
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Color(0xFF1F2937)),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  const Icon(Icons.circle, color: Colors.green, size: 10),
                  Container(height: 28, width: 1.5, color: Colors.grey.shade300),
                  const Icon(Icons.location_on, color: Colors.red, size: 14),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.pickupAddress?.isNotEmpty == true ? widget.pickupAddress! : "Your Location",
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      widget.dropAddress?.isNotEmpty == true ? widget.dropAddress! : "Destination",
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(),
          const SizedBox(height: 16),
          const Text("Payment Method", style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildPaymentOption(Icons.money, "Cash"),
              const SizedBox(width: 10),
              _buildPaymentOption(Icons.qr_code_scanner, "UPI"),
              const SizedBox(width: 10),
              _buildPaymentOption(Icons.account_balance_wallet, "Wallet"),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: () {
                String msg = _selectedPaymentMethod == 'Cash'
                    ? "Payment marked as paid via Cash"
                    : "Payment completed successfully via $_selectedPaymentMethod";

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(msg), backgroundColor: Colors.green),
                );
                Future.delayed(const Duration(seconds: 1), () {
                  if (mounted) _showRatingBottomSheet();
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFC107),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                elevation: 0,
              ),
              child: Text(
                _selectedPaymentMethod == 'Cash' ? "Mark as Paid" : "Pay Now",
                style: const TextStyle(fontSize: 17, color: Colors.black, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentOption(IconData icon, String method) {
    bool isSelected = _selectedPaymentMethod == method;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedPaymentMethod = method;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFEFF6FF) : Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? const Color(0xFF2563EB) : Colors.grey.shade300,
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(icon, color: isSelected ? const Color(0xFF2563EB) : Colors.grey.shade600, size: 20),
              const SizedBox(height: 6),
              Text(
                method,
                style: TextStyle(
                  color: isSelected ? const Color(0xFF2563EB) : Colors.grey.shade700,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showRatingBottomSheet() {
    int selectedStars = 0;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      isDismissible: false,
      enableDrag: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final bottomPadding = MediaQuery.of(context).viewInsets.bottom;
            return Padding(
              padding: EdgeInsets.only(bottom: bottomPadding),
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text("Rate your Captain", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 20),
                    CircleAvatar(
                      radius: 32,
                      backgroundImage: NetworkImage(_currentDriver.driverPhoto),
                      backgroundColor: const Color(0xFFF3F4F6),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _currentDriver.driverName,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1F2937)),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (index) {
                        return IconButton(
                          icon: Icon(
                            index < selectedStars ? Icons.star : Icons.star_border,
                            color: const Color(0xFFFFC107),
                            size: 36,
                          ),
                          onPressed: () {
                            setModalState(() {
                              selectedStars = index + 1;
                            });
                          },
                        );
                      }),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: selectedStars > 0
                            ? () {
                                Navigator.of(context).popUntil((route) => route.isFirst);
                              }
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFFC107),
                          disabledBackgroundColor: Colors.grey.shade200,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          elevation: 0,
                        ),
                        child: Text(
                          "Submit Rating",
                          style: TextStyle(
                            fontSize: 16,
                            color: selectedStars > 0 ? Colors.black : Colors.grey.shade500,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: TextButton(
                        onPressed: () {
                          Navigator.of(context).popUntil((route) => route.isFirst);
                        },
                        child: const Text("Skip", style: TextStyle(fontSize: 16, color: Colors.grey, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  double _calculateDistance() {
    if (driverLocation == null) return 0.2;
    double latDiff = pickupLocation.latitude - driverLocation!.latitude;
    double lngDiff = pickupLocation.longitude - driverLocation!.longitude;
    return sqrt(latDiff * latDiff + lngDiff * lngDiff) * 100.0;
  }
}
