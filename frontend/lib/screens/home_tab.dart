import 'dart:math';
import 'package:flutter/material.dart';
import 'package:travo_flutter/widgets/promo_banner.dart';
import 'package:travo_flutter/widgets/quick_options.dart';
import 'package:travo_flutter/widgets/search_section.dart';
import 'package:travo_flutter/widgets/service_card.dart';
import 'package:travo_flutter/widgets/women_safety_card.dart';
import 'package:travo_flutter/screens/notification_screen.dart';
import 'package:travo_flutter/widgets/location_search_sheet.dart';
import 'package:travo_flutter/screens/parcel_booking_screen.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  String selectedRideType = "Bike";
  late String _randomQuestion;

  @override
  void initState() {
    super.initState();
    final questions = [
      "Office ja rahe ho?",
      "Ghar ja rahe ho?",
      "Kahin ghoomne ka plan?",
      "Booking a ride?",
      "Sending a package?",
    ];
    _randomQuestion = questions[Random().nextInt(questions.length)];
  }

  void _onRideTypeChanged(String type) {
    setState(() {
      selectedRideType = type;
    });
  }

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) {
      return "Good morning";
    } else if (hour >= 12 && hour < 17) {
      return "Good afternoon";
    } else if (hour >= 17 && hour < 21) {
      return "Good evening";
    } else {
      return "Good night";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        toolbarHeight: 60, // Refined height
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        titleSpacing: 16,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "$_greeting, Manish 👋",
              style: const TextStyle(
                color: Color(0xFF1F2937),
                fontSize: 20, // Adjusted size to fit both
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              // Context message restored directly under greeting manually or randomly
              _randomQuestion,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF9CA3AF), // Light gray text, subtle and clean
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const NotificationScreen(),
                ),
              );
            },
            icon: const Icon(Icons.notifications_outlined, size: 28),
            color: Colors.black,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ), // Clean uniform 16px horizontal spacing
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8), // Small spacing before main content
            const Text(
              "Where do you want to go or send a package?",
              style: TextStyle(
                fontSize: 24, // Optimized font size
                fontWeight: FontWeight.bold,
                height: 1.3,
                color: Color(0xFF1F2937),
              ),
            ),
            const SizedBox(height: 20), // Controlled spacing
            const SearchSection(),
            const SizedBox(height: 24),
            QuickOptions(
              selectedType: selectedRideType,
              onOptionSelected: _onRideTypeChanged,
            ),
            const SizedBox(height: 24),
            const WomenSafetyCard(),
            const SizedBox(height: 12),
            ServiceCard(
              title: "Samaan Delivery",
              subtitle: "Send parcels, groceries, and documents instantly.",
              imageUrl:
                  "https://lh3.googleusercontent.com/aida-public/AB6AXuCY7_d6PEVNMzYSIWSL_uVGS92eIEmnY9PReVVJkQsPk2_hEgL_h_j9k_7oY1DeX9jjhVlp3SZ0Jmh0SJ_9LhMp6QoFw3q1QDG4Srbp0Z9WB4OYVYDpM32-hwp6Spttakp8lTxaRY0y6TKzyvdXGZwRRb2OfuHety8KWbqxM8C7ioRmaCV9yGr3umWClSd27c_YHwJtUNjbCupewMScrP6W2AhWBlRkucNgCKpa52WK5KMZR1x1EkonvDcgiJGs5orrFOEkEpNVnqA",
              ctaText: "Book Delivery",
              icon: Icons.local_shipping_outlined,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ParcelBookingScreen(),
                  ),
                );
              },
            ),
            ServiceCard(
              title: "Ride Booking",
              subtitle: "Book Bike, Auto, or Car rides with ease.",
              imageUrl:
                  "https://lh3.googleusercontent.com/aida-public/AB6AXuAJ6-WO-wgr7MFfrd_spX6qB3NYHe-osg2llxGcXJkLkTQop4gdYDHeGyXyC4j5geK7qpweUtm6phTRCIUSbQHdGjr8kZfqBqoQlgT6FUQXk5gzn8aIKCQ7C2iCtSXk8RpgptjdmVArDWhliTGvNzPCLO9VFgGdGCv9yv_Zi4ycaYXRL0cPaNsNJLQlFsm6nPvpZcpyRBfVwBYKBigrZ_EbyA2DfupBmU2MFCo5M2pXKvAmJ5K1WbN_ewSOuLcwkofI-WagvDbaU4o",
              ctaText: "Book $selectedRideType Ride",
              icon: Icons.directions_car_outlined,
              onTap: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (context) => LocationSearchSheet(
                    preSelectedRideType: selectedRideType,
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
            const PromoBanner(),
          ],
        ),
      ),
    );
  }
}
