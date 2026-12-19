import 'package:flutter/material.dart';

class WomenSafetyCard extends StatefulWidget {
  const WomenSafetyCard({super.key});

  @override
  State<WomenSafetyCard> createState() => _WomenSafetyCardState();
}

class _WomenSafetyCardState extends State<WomenSafetyCard> {
  bool isEnabled = false;

  void _toggleSafetyMode(bool value) {
    setState(() {
      isEnabled = value;
    });

    if (isEnabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Women Safety Mode Enabled"),
          backgroundColor: Color(0xFF2563EB),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isEnabled ? const Color(0xFFEFF6FF) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: isEnabled
            ? Border.all(color: const Color(0xFF2563EB), width: 1.5)
            : Border.all(color: Colors.transparent, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Icon Section
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.shield, color: Color(0xFF2563EB), size: 24),
          ),
          const SizedBox(width: 16),

          // Text Section
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  "Women Safe Ride",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1F2937),
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  "Only verified and women-friendly riders. SOS always enabled.",
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF6B7280),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),

          // Toggle Section
          Switch(
            value: isEnabled,
            onChanged: _toggleSafetyMode,
            activeColor: const Color(0xFF2563EB),
          ),
        ],
      ),
    );
  }
}
