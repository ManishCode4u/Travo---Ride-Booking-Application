import 'dart:async';
import 'package:flutter/material.dart';
import 'package:travo_flutter/screens/ride_selection_screen.dart';

class LocationSearchSheet extends StatefulWidget {
  final String? preSelectedRideType;

  const LocationSearchSheet({super.key, this.preSelectedRideType});

  @override
  State<LocationSearchSheet> createState() => _LocationSearchSheetState();
}

class _LocationSearchSheetState extends State<LocationSearchSheet> {
  final TextEditingController _pickupController = TextEditingController(
    text: "Using Current Location",
  );
  final TextEditingController _dropController = TextEditingController();

  final FocusNode _pickupFocus = FocusNode();
  final FocusNode _dropFocus = FocusNode();

  bool _isUsingGPS = true;

  bool isPickupSelected =
      true; // Initially true because of "Using Current Location"
  bool isDropSelected = false;

  bool showPickupSuggestions = false;
  bool showDropSuggestions = false;

  String? _selectedPickup = "Using Current Location";
  String? _selectedDrop;

  final List<String> _mockLocations = [
    "Dankaur",
    "Pari Chowk",
    "Noida Sector 62",
    "Greater Noida West",
    "Knowledge Park",
  ];

  List<String> _pickupSuggestions = [];
  List<String> _dropSuggestions = [];

  bool get _canContinue => isPickupSelected && isDropSelected;

  @override
  void initState() {
    super.initState();

    _pickupFocus.addListener(() {
      if (_pickupFocus.hasFocus) {
        setState(() {
          showDropSuggestions = false;
        });
        if (_selectedPickup == "Using Current Location" ||
            _pickupController.text == "Using Current Location") {
          setState(() {
            _pickupController.clear();
            _selectedPickup = null;
            isPickupSelected = false;
            _isUsingGPS = false;
            _pickupSuggestions = _mockLocations;
            showPickupSuggestions = true;
          });
        }
      }
    });

    _pickupController.addListener(() {
      if (_pickupFocus.hasFocus) {
        final text = _pickupController.text;

        setState(() {
          isPickupSelected = false; // Must explicitly pick a suggestion!
          showPickupSuggestions = true;

          if (text.isEmpty) {
            _pickupSuggestions = _mockLocations;
          } else {
            _pickupSuggestions = _mockLocations
                .where((loc) => loc.toLowerCase().contains(text.toLowerCase()))
                .toList();
          }
        });
      }
    });

    _dropFocus.addListener(() {
      if (_dropFocus.hasFocus) {
        setState(() {
          showPickupSuggestions = false; // Hide others just in case
          if (_dropController.text.isEmpty) {
            _dropSuggestions = _mockLocations;
          } else {
            _dropSuggestions = _mockLocations
                .where(
                  (loc) => loc.toLowerCase().contains(
                    _dropController.text.toLowerCase(),
                  ),
                )
                .toList();
          }
          showDropSuggestions = true;
        });
      }
    });

    _dropController.addListener(() {
      if (_dropFocus.hasFocus) {
        final text = _dropController.text;
        setState(() {
          isDropSelected =
              false; // Always disable mapping while actively typing
          showDropSuggestions = true;
          if (text.isEmpty) {
            _dropSuggestions = _mockLocations;
          } else {
            _dropSuggestions = _mockLocations
                .where((loc) => loc.toLowerCase().contains(text.toLowerCase()))
                .toList();
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _pickupController.dispose();
    _dropController.dispose();
    _pickupFocus.dispose();
    _dropFocus.dispose();
    super.dispose();
  }

  void _selectPickup(String location) {
    _pickupFocus.unfocus();
    FocusScope.of(context).unfocus();
    setState(() {
      _pickupController.text = location;
      _selectedPickup = location;
      isPickupSelected = true;
      _isUsingGPS = false;
      showPickupSuggestions = false;
    });
  }

  void _selectDrop(String location) {
    _dropFocus.unfocus();
    FocusScope.of(context).unfocus();
    setState(() {
      _dropController.text = location;
      _selectedDrop = location;
      isDropSelected = true;
      showDropSuggestions = false;

      // Safety logs per user requirement
      print("Pickup: $isPickupSelected");
      print("Drop: $isDropSelected");
    });
  }

  @override
  Widget build(BuildContext context) {
    print("Pickup: $isPickupSelected");
    print("Drop: $isDropSelected");

    return Container(
      padding: const EdgeInsets.only(top: 20, left: 20, right: 20, bottom: 0),
      height: MediaQuery.of(context).size.height * 0.9,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                "Select Location",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
              const SizedBox(height: 20),

              // Pickup Field
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.my_location,
                      color: Color(0xFF2563EB),
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                "Pickup location",
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Color(0xFF6B7280),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              if (_isUsingGPS &&
                                  _selectedPickup == "Using Current Location")
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(
                                      0xFF2563EB,
                                    ).withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: const Text(
                                    "Using GPS",
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: Color(0xFF2563EB),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          TextField(
                            controller: _pickupController,
                            focusNode: _pickupFocus,
                            decoration: const InputDecoration(
                              border: InputBorder.none,
                              isDense: true,
                              contentPadding: EdgeInsets.zero,
                            ),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1F2937),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              if (!_pickupFocus.hasFocus && !_dropFocus.hasFocus) ...[
                Container(
                  margin: const EdgeInsets.only(left: 22),
                  height: 20,
                  width: 2,
                  color: Colors.grey[300],
                ),
              ] else
                const SizedBox(height: 12),

              // Drop Field
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _dropFocus.hasFocus
                      ? const Color(0xFFEFF6FF)
                      : const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(12),
                  border: _dropFocus.hasFocus
                      ? Border.all(
                          color: const Color(0xFF2563EB).withOpacity(0.3),
                        )
                      : null,
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.location_on,
                      color: Color(0xFFEF4444),
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Drop location",
                            style: TextStyle(
                              fontSize: 10,
                              color: Color(0xFF6B7280),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          TextField(
                            controller: _dropController,
                            focusNode: _dropFocus,
                            decoration: const InputDecoration(
                              hintText: "Where are you going?",
                              border: InputBorder.none,
                              isDense: true,
                              contentPadding: EdgeInsets.zero,
                              hintStyle: TextStyle(
                                fontSize: 14,
                                color: Color(0xFF9CA3AF),
                              ),
                            ),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1F2937),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // Continue Button
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: isPickupSelected && isDropSelected
                          ? () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => RideSelectionScreen(
                                    pickup: _pickupController.text,
                                    drop: _dropController.text,
                                    selectedRideType:
                                        widget.preSelectedRideType,
                                  ),
                                ),
                              );
                            }
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(
                          0xFF2563EB,
                        ), // Primary Blue as requested
                        disabledBackgroundColor: Colors.grey.shade300,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: _canContinue ? 2 : 0,
                      ),
                      child: Text(
                        "Continue",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: _canContinue
                              ? Colors.white
                              : Colors
                                    .grey
                                    .shade500, // White text to contrast blue
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          // Floating Pickup Suggestion Dropdown
          if (showPickupSuggestions && _pickupSuggestions.isNotEmpty)
            Positioned(
              top: 154, // Positioned right under the pickup box
              left: 0,
              right: 0,
              child: Material(
                elevation: 8,
                borderRadius: BorderRadius.circular(12),
                color: Colors.white,
                child: Container(
                  constraints: const BoxConstraints(maxHeight: 250),
                  child: ListView.builder(
                    shrinkWrap: true,
                    padding: EdgeInsets.zero,
                    itemCount: _pickupSuggestions.length,
                    itemBuilder: (context, index) {
                      return InkWell(
                        onTap: () {
                          _selectPickup(_pickupSuggestions[index]);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: 14,
                            horizontal: 16,
                          ),
                          decoration: BoxDecoration(
                            border: index < _pickupSuggestions.length - 1
                                ? Border(
                                    bottom: BorderSide(
                                      color: Colors.grey.shade200,
                                    ),
                                  )
                                : null,
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.location_on_outlined,
                                color: Colors.grey,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  _pickupSuggestions[index],
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),

          // Floating Drop Suggestion Dropdown
          if (showDropSuggestions && _dropSuggestions.isNotEmpty)
            Positioned(
              top: 226, // Positioned right under the drop box
              left: 0,
              right: 0,
              child: Material(
                elevation: 8,
                borderRadius: BorderRadius.circular(12),
                color: Colors.white,
                child: Container(
                  constraints: const BoxConstraints(maxHeight: 250),
                  child: ListView.builder(
                    shrinkWrap: true,
                    padding: EdgeInsets.zero,
                    itemCount: _dropSuggestions.length,
                    itemBuilder: (context, index) {
                      return InkWell(
                        onTap: () {
                          _selectDrop(_dropSuggestions[index]);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: 14,
                            horizontal: 16,
                          ),
                          decoration: BoxDecoration(
                            border: index < _dropSuggestions.length - 1
                                ? Border(
                                    bottom: BorderSide(
                                      color: Colors.grey.shade200,
                                    ),
                                  )
                                : null,
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.location_on_outlined,
                                color: Colors.grey,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  _dropSuggestions[index],
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
