import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          "Privacy Policy",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSection(
              title: "1. Information We Collect",
              content:
                  "We collect information you directly provide to us, such as your name, email address, phone number, and location data when you use the app. This is necessary to provide safe and efficient ride and delivery services.",
            ),
            _buildSection(
              title: "2. How We Use Your Information",
              content:
                  "The data collected is used to match you with captains, track rides/deliveries in real-time, process payments, and improve our services. We do not sell your personal data to third parties.",
            ),
            _buildSection(
              title: "3. Location Data",
              content:
                  "Travo requires access to your location data (GPS) to enable features like route mapping, fare estimation, and driver tracking. You can disable location access anytime via your device settings, although this may degrade service capabilities.",
            ),
            _buildSection(
              title: "4. Data Security",
              content:
                  "We implement robust security measures to protect your personal information from unauthorized access, alteration, or disclosure.",
            ),
            _buildSection(
              title: "5. Changes to This Policy",
              content:
                  "Travo reserves the right to update this privacy policy at any time. We will notify users of any significant changes via in-app notifications or email.",
            ),
            const SizedBox(height: 40),
            const Center(
              child: Text(
                "Last Updated: October 2026",
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({required String title, required String content}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: const TextStyle(
              fontSize: 15,
              height: 1.5,
              color: Color(0xFF4B5563),
            ),
          ),
        ],
      ),
    );
  }
}
