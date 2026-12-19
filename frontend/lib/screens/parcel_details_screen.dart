import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:travo_flutter/screens/delivery_tracking_screen.dart';

class ParcelDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> pickup;
  final String drop;

  const ParcelDetailsScreen({
    super.key,
    required this.pickup,
    required this.drop,
  });

  @override
  State<ParcelDetailsScreen> createState() => _ParcelDetailsScreenState();
}

class _ParcelDetailsScreenState extends State<ParcelDetailsScreen> {
  String? _selectedPackageType;
  String _selectedWeight = "Up to 5 kg";
  final TextEditingController _receiverName = TextEditingController();
  final TextEditingController _receiverPhone = TextEditingController();
  final TextEditingController _notes = TextEditingController();
  String _paymentMode = "Cash";

  bool _isSearching = false;

  final List<Map<String, dynamic>> _packageTypes = [
    {"label": "Documents", "icon": Icons.description, "basePrice": 40},
    {"label": "Small Parcel", "icon": Icons.inventory_2, "basePrice": 60},
    {"label": "Medium Parcel", "icon": Icons.local_shipping, "basePrice": 90},
    {
      "label": "Large Parcel",
      "icon": Icons.precision_manufacturing,
      "basePrice": 150,
    },
  ];

  final List<String> _weights = ["Up to 5 kg", "5 - 10 kg", "10 - 20 kg"];

  int get _estimatedFare {
    if (_selectedPackageType == null) return 0;
    int base = _packageTypes.firstWhere(
      (p) => p["label"] == _selectedPackageType,
    )["basePrice"];
    int weightMultiplier = _weights.indexOf(_selectedWeight) * 30; // 0, 30, 60
    int distanceEstimate = 45; // Fixed roughly 45 rs for distance
    return base + weightMultiplier + distanceEstimate;
  }

  bool get _canBook =>
      _selectedPackageType != null &&
      _receiverName.text.isNotEmpty &&
      _receiverPhone.text.length == 10;

  void _bookDelivery() {
    setState(() {
      _isSearching = true;
    });

    Timer(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => DeliveryTrackingScreen(
              pickup: widget.pickup['address'],
              drop: widget.drop,
              fare: "₹$_estimatedFare",
            ),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _receiverName.dispose();
    _receiverPhone.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isSearching) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(color: Color(0xFFFFC107)),
              const SizedBox(height: 24),
              const Text(
                "Assigning a Delivery Partner...",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                "Please wait while we confirm your booking.",
                style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        title: const Text(
          "Parcel Details",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Route Summary
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Icon(Icons.circle, color: Colors.blue, size: 14),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          widget.pickup['address'],
                          style: const TextStyle(fontWeight: FontWeight.bold),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    margin: const EdgeInsets.only(left: 6),
                    height: 16,
                    width: 2,
                    color: Colors.grey.shade300,
                  ),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on,
                        color: Colors.red,
                        size: 14,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          widget.drop,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Package Type Segment
            const Text(
              "Package Type",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 2.5,
              ),
              itemCount: _packageTypes.length,
              itemBuilder: (context, index) {
                final pt = _packageTypes[index];
                final isSelected = _selectedPackageType == pt["label"];
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedPackageType = pt["label"];
                    });
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFFFFFBEB)
                          : Colors.white,
                      border: Border.all(
                        color: isSelected
                            ? const Color(0xFFFFC107)
                            : Colors.grey.shade300,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          pt["icon"],
                          color: isSelected
                              ? const Color(0xFFD97706)
                              : Colors.grey.shade600,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          pt["label"],
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: isSelected
                                ? Colors.black
                                : Colors.grey.shade700,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 24),

            // Weight Selection
            const Text(
              "Estimated Weight",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedWeight,
                  isExpanded: true,
                  items: _weights
                      .map((w) => DropdownMenuItem(value: w, child: Text(w)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedWeight = val);
                  },
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Contacts
            const Text(
              "Receiver Details",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  TextField(
                    controller: _receiverName,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      labelText: "Name *",
                      border: UnderlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _receiverPhone,
                    keyboardType: TextInputType.number,
                    maxLength: 10,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: "Mobile Number *",
                      border: const UnderlineInputBorder(),
                      helperText: _receiverPhone.text.isNotEmpty && _receiverPhone.text.length < 10
                          ? "Enter a valid 10-digit mobile number"
                          : null,
                      helperStyle: const TextStyle(color: Colors.red),
                      counterText: "",
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Payment Mode
            const Text(
              "Payment Mode",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              children: ["Cash", "Online"].map((mode) {
                return Expanded(
                  child: RadioListTile<String>(
                    title: Text(mode, style: const TextStyle(fontSize: 14)),
                    value: mode,
                    groupValue: _paymentMode,
                    contentPadding: EdgeInsets.zero,
                    onChanged: (val) {
                      if (val != null) setState(() => _paymentMode = val);
                    },
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 200), // padding for bottom bar
          ],
        ),
      ),
      bottomSheet: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Estimated Fare",
                    style: TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                  Text(
                    _selectedPackageType != null ? "₹$_estimatedFare" : "--",
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2563EB),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _canBook ? _bookDelivery : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    disabledBackgroundColor: Colors.grey.shade300,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: _canBook ? 2 : 0,
                  ),
                  child: Text(
                    "Book Delivery",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: _canBook ? Colors.white : Colors.grey.shade500,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
