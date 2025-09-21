import 'dart:convert';
import '../constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'admin_dashboard_page.dart';
import 'city_page.dart';
import 'login_page.dart';
import 'taxi_booking_page.dart';
import 'driver_booking_page.dart';

class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  List<dynamic> districts = [];
  bool isLoading = true;
  late AnimationController _animationController;
  String? userType;

  @override
  void initState() {
    super.initState();
    loadUserType();
    fetchDistricts();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
      lowerBound: 0.0,
      upperBound: 0.05,
    );
  }

  Future<void> loadUserType() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      userType = prefs.getString('user_type');
    });
  }

  Future<void> fetchDistricts() async {
    setState(() {
      isLoading = true;
    });
    try {
      final response = await http.get(Uri.parse("$BASE_URL/districts"));
      if (response.statusCode == 200) {
        setState(() {
          districts = json.decode(response.body);
          isLoading = false;
        });
      } else {
        setState(() {
          isLoading = false;
        });
        Get.snackbar(
          "Error",
          "Failed to load districts. Status Code: ${response.statusCode}",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.withOpacity(0.9),
          colorText: Colors.white,
        );
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      Get.snackbar(
        "Error",
        "Failed to connect to the server: $e",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.9),
        colorText: Colors.white,
      );
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    _animationController.forward();
  }

  void _onTapUp(TapUpDetails details) {
    _animationController.reverse();
  }

  Future<bool> _onWillPop() async {
    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Exit App'),
        content: const Text('Are you sure you want to exit the app?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('No'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Yes'),
          ),
        ],
      ),
    );
    return shouldExit ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final crossAxisCount = screenWidth > 1000
        ? 4
        : screenWidth > 700
            ? 3
            : 2;
    const cardHeight = 240.0;

    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        backgroundColor: Colors.grey[100],
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(100),
          child: ClipRRect(
            borderRadius:
                const BorderRadius.vertical(bottom: Radius.circular(25)),
            child: AppBar(
              automaticallyImplyLeading: false,
              flexibleSpace: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF56AB2F), Color(0xFFA8E063)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 8,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'TAMIL NADU DISTRICTS',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 26,
                              color: Colors.white,
                              letterSpacing: 2,
                              shadows: [
                                Shadow(
                                  color: Colors.black45,
                                  offset: Offset(1.5, 1.5),
                                  blurRadius: 5,
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (userType == "admin")
                          Tooltip(
                            message: 'Admin Dashboard',
                            child: IconButton(
                              icon: const Icon(Icons.dashboard,
                                  size: 30, color: Colors.white),
                              splashRadius: 28,
                              onPressed: () {
                                Get.to(() => AdminDashboardPage());
                              },
                            ),
                          )
                        else if (userType == "driver")
                          Tooltip(
                            message: 'My Bookings',
                            child: IconButton(
                              icon: const Icon(Icons.local_taxi,
                                  size: 30, color: Colors.white),
                              splashRadius: 28,
                              onPressed: () {
                                Get.to(() => DriverBookingPage());
                              },
                            ),
                          )
                        else
                          Tooltip(
                            message: 'Book Taxi',
                            child: IconButton(
                              icon: const Icon(Icons.local_taxi,
                                  size: 30, color: Colors.white),
                              splashRadius: 28,
                              onPressed: () {
                                Get.to(() => TaxiBookingPage());
                              },
                            ),
                          ),
                        Tooltip(
                          message: 'Logout',
                          child: IconButton(
                            icon: const Icon(Icons.logout,
                                size: 30, color: Colors.white),
                            splashRadius: 28,
                            onPressed: () async {
                              final shouldLogout =
                                  await showLogoutConfirmation(context);
                              if (shouldLogout) {
                                final prefs =
                                    await SharedPreferences.getInstance();
                                await prefs.clear();
                                Get.offAll(() => LoginPage());
                              }
                            },
                          ),
                        )
                      ],
                    ),
                  ),
                ),
              ),
              elevation: 0,
            ),
          ),
        ),
        body: RefreshIndicator(
          onRefresh: fetchDistricts,
          color: const Color(0xFF56AB2F),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.grey.shade100, Colors.white],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
            child: isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFF56AB2F),
                      strokeWidth: 5,
                    ),
                  )
                : districts.isEmpty
                    ? Center(
                        child: Text(
                          "No districts found.",
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(color: Colors.grey),
                        ),
                      )
                    : GridView.builder(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          crossAxisSpacing: 20,
                          mainAxisSpacing: 22,
                          childAspectRatio: (screenWidth / crossAxisCount) /
                              (cardHeight * 1.1),
                        ),
                        itemCount: districts.length,
                        itemBuilder: (context, index) {
                          final district = districts[index];
                          return GestureDetector(
                            onTapDown: _onTapDown,
                            onTapUp: _onTapUp,
                            onTapCancel: () => _animationController.reverse(),
                            onTap: () =>
                                Get.to(() => CityPage(district["name"])),
                            child: ScaleTransition(
                              scale: Tween(begin: 1.0, end: 0.95).animate(
                                CurvedAnimation(
                                  parent: _animationController,
                                  curve: Curves.easeOut,
                                ),
                              ),
                              child: Material(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                elevation: 10,
                                shadowColor: Colors.black38,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    ClipRRect(
                                      borderRadius: const BorderRadius.vertical(
                                          top: Radius.circular(20)),
                                      child: SizedBox(
                                        height: 145,
                                        width: double.infinity,
                                        child: Image.asset(
                                          district["image_url"] ?? "",
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) =>
                                              Container(
                                            color: Colors.grey[300],
                                            alignment: Alignment.center,
                                            child: const Icon(
                                                Icons.image_not_supported,
                                                size: 65,
                                                color: Colors.grey),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 14),
                                      child: Text(
                                        (district["name"] ?? "")
                                            .toString()
                                            .toUpperCase(),
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w800,
                                          color: Color(0xFF2E2E2E),
                                          letterSpacing: 1.5,
                                        ),
                                        textAlign: TextAlign.center,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    const SizedBox(height: 28),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ),
      ),
    );
  }

  Future<bool> showLogoutConfirmation(BuildContext context) async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Confirm Logout'),
            content: const Text('Are you sure you want to logout?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('No'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('Yes'),
              ),
            ],
          ),
        ) ??
        false;
  }
}
