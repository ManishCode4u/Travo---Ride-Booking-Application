import 'package:flutter/material.dart';
import 'package:travo_flutter/screens/edit_address_map_screen.dart';
import 'package:travo_flutter/screens/parcel_details_screen.dart';

class ParcelBookingScreen extends StatefulWidget {
  const ParcelBookingScreen({super.key});

  @override
  State<ParcelBookingScreen> createState() => _ParcelBookingScreenState();
}

class _ParcelBookingScreenState extends State<ParcelBookingScreen> {
  // Local state for pickup and drop
  Map<String, dynamic> _pickupData = {
    'address': 'Using Current Location',
    'name': 'Manish Kumar',
    'phone': '9876543210',
  };

  String? _dropAddress;
  final TextEditingController _dropController = TextEditingController();
  final FocusNode _dropFocus = FocusNode();

  bool isPickupSelected = true;
  bool isDropSelected = false;
  bool showDropSuggestions = false;

  final List<String> _mockLocations = [
    "Dankaur",
    "Pari Chowk",
    "Noida Sector 62",
    "Greater Noida West",
    "Knowledge Park",
  ];
  List<String> _dropSuggestions = [];

  bool get _canContinue => isPickupSelected && isDropSelected;

  @override
  void initState() {
    super.initState();

    _dropFocus.addListener(() {
      if (_dropFocus.hasFocus) {
        setState(() {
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
    _dropFocus.dispose();
    _dropController.dispose();
    super.dispose();
  }

  void _swapAddresses() {
    if (_dropAddress == null || _dropAddress!.isEmpty) return;

    setState(() {
      final tempAddress = _pickupData['address'];
      _pickupData['address'] = _dropAddress;
      _dropAddress = tempAddress;
      _dropController.text = _dropAddress ?? '';
    });
  }

  void _editPickup() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditAddressMapScreen(initialData: _pickupData),
      ),
    );

    if (result != null && result is Map<String, dynamic>) {
      setState(() {
        _pickupData = result;
        isPickupSelected = true;
      });
    }
  }

  void _selectDrop(String location) {
    _dropFocus.unfocus();
    FocusScope.of(context).unfocus();
    setState(() {
      _dropController.text = location;
      _dropAddress = location;
      isDropSelected = true;
      showDropSuggestions = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        title: const Text(
          "Send a Package",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Stack(
              children: [
                Column(
                  children: [
                    // Pickup Card
                    _buildAddressCard(
                      label: "Pickup from",
                      isPickup: true,
                      address: _pickupData['address'],
                      contactName: _pickupData['name'],
                      contactPhone: _pickupData['phone'],
                      onEdit: _editPickup,
                    ),

                    const SizedBox(height: 12),

                    // Drop Card
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.location_on,
                                color: Colors.red,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                "Drop to",
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _dropController,
                            focusNode: _dropFocus,
                            decoration: InputDecoration(
                              hintText: "Search drop address",
                              hintStyle: TextStyle(
                                color: Colors.grey.shade400,
                                fontSize: 16,
                              ),
                              filled: true,
                              fillColor: Colors.grey.shade50,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                            ),
                          ),

                          // Drop Suggestions
                          if (showDropSuggestions &&
                              _dropSuggestions.isNotEmpty)
                            Container(
                              margin: const EdgeInsets.only(top: 8),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.grey.shade200),
                              ),
                              constraints: const BoxConstraints(maxHeight: 200),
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
                                        border:
                                            index < _dropSuggestions.length - 1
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
                        ],
                      ),
                    ),
                  ],
                ),

                // Swap Button
                Positioned(
                  top: 100, // Approximate positioning between cards
                  right: 30,
                  child: GestureDetector(
                    onTap: _swapAddresses,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.grey.shade200,
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.swap_vert,
                        color:
                            (_dropAddress != null && _dropAddress!.isNotEmpty)
                            ? const Color(0xFF2563EB)
                            : Colors.grey.shade400,
                        size: 24,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _canContinue
                  ? () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ParcelDetailsScreen(
                            pickup: _pickupData,
                            drop: _dropAddress!,
                          ),
                        ),
                      );
                    }
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFC107), // Travo Yellow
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
                  color: _canContinue ? Colors.black : Colors.grey.shade500,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAddressCard({
    required String label,
    required bool isPickup,
    required String address,
    required String contactName,
    required String contactPhone,
    required VoidCallback onEdit,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    isPickup ? Icons.circle : Icons.location_on,
                    color: isPickup ? Colors.blue : Colors.red,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: onEdit,
                child: const Icon(
                  Icons.edit_outlined,
                  size: 20,
                  color: Color(0xFF2563EB),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            address,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          if (contactName.isNotEmpty || contactPhone.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.person_outline, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  "$contactName • $contactPhone",
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
