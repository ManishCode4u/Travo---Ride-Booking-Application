import 'package:flutter/material.dart';
import 'package:travo_flutter/screens/home_tab.dart';
import 'package:travo_flutter/screens/profile_screen.dart';
import 'package:travo_flutter/widgets/bottom_nav_bar.dart';
import 'package:travo_flutter/screens/activity_screen.dart';
import 'package:travo_flutter/screens/parcel_booking_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  static const List<Widget> _screens = <Widget>[
    HomeTab(),
    ActivityScreen(),
    ParcelBookingScreen(),
    ProfileScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
    );
  }
}
