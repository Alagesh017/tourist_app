// ignore_for_file: library_private_types_in_public_api

import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import '../constants.dart';

class DriverBookingPage extends StatefulWidget {
  @override
  _DriverBookingPageState createState() => _DriverBookingPageState();
}

class _DriverBookingPageState extends State<DriverBookingPage> {
  List<dynamic> bookings = [];
  bool loading = true;
  int? driverId;
  Set<int> completingBookings = {};

  @override
  void initState() {
    super.initState();
    loadDriverId();
  }

  Future<void> loadDriverId() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      driverId = prefs.getInt('user_id');
    });
    if (driverId != null) {
      fetchBookings();
    }
  }

  Future<void> fetchBookings() async {
    if (driverId == null) return;
    setState(() {
      loading = true;
      bookings.clear();
    });

    try {
      final response = await http
          .get(Uri.parse("$BASE_URL/bookings_drivers?driver_id=$driverId"));
      if (response.statusCode == 200) {
        setState(() {
          bookings = json.decode(response.body);
          loading = false;
        });
      } else {
        setState(() => loading = false);
        Get.snackbar("Error", "Failed to load bookings",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white);
      }
    } catch (e) {
      setState(() => loading = false);
      Get.snackbar("Error", "Network error: $e",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white);
    }
  }

  Future<void> markBookingCompleted(int bookingId) async {
    setState(() {
      completingBookings.add(bookingId);
    });

    try {
      final response = await http
          .post(Uri.parse("$BASE_URL/admin/bookings/$bookingId/complete"));
      if (response.statusCode == 200) {
        Get.snackbar("Success", "Booking marked as completed",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green,
            colorText: Colors.white);
        await fetchBookings();
      } else {
        Get.snackbar("Error", "Failed to update booking",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white);
      }
    } catch (e) {
      Get.snackbar("Error", "Network error: $e",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white);
    } finally {
      setState(() {
        completingBookings.remove(bookingId);
      });
    }
  }

  Widget buildBookingItem(dynamic booking) {
    DateTime bookingTime;
    try {
      bookingTime = HttpDate.parse(booking['booking_time']).toLocal();
    } catch (_) {
      bookingTime = DateTime.now();
    }
    String formattedTime =
        DateFormat('MMM dd, yyyy – HH:mm').format(bookingTime);

    Color statusColor;
    switch ((booking['status'] ?? '').toLowerCase()) {
      case 'completed':
        statusColor = Colors.green;
        break;
      case 'cancelled':
        statusColor = Colors.red;
        break;
      default:
        statusColor = Colors.orange;
    }

    bool isCompleting = completingBookings.contains(booking['id']);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      shadowColor: Colors.greenAccent.withOpacity(0.3),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.green.shade50, Colors.white],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(15),
        ),
        child: ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          leading: CircleAvatar(
            radius: 30,
            backgroundColor: Colors.green.shade700,
            child:
                const Icon(Icons.directions_car, color: Colors.white, size: 32),
          ),
          title: Text(
            "Booking #${booking['id']}",
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              Text("User: ${booking['username'] ?? 'N/A'}",
                  style: const TextStyle(fontSize: 16)),
              Text("Pickup: ${booking['pickup_location']}",
                  style: const TextStyle(fontSize: 16)),
              Text("Destination: ${booking['destination']}",
                  style: const TextStyle(fontSize: 16)),
              Text("Time: $formattedTime",
                  style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Text("Status: ",
                      style:
                          TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                  Text(
                    booking['status'] ?? 'N/A',
                    style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 16),
                  ),
                ],
              ),
              if (booking['status']?.toLowerCase() != 'completed')
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton(
                    onPressed: isCompleting
                        ? null
                        : () => markBookingCompleted(booking['id']),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green.shade700,
                    ),
                    child: isCompleting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2))
                        : const Text(
                            'Mark as Completed',
                            style: TextStyle(color: Colors.white),
                          ),
                  ),
                ),
            ],
          ),
          isThreeLine: true,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: const Text(
          'My Bookings',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.green.shade700,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : bookings.isEmpty
              ? const Center(
                  child: Text(
                    'No bookings found',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: fetchBookings,
                  color: Colors.green.shade700,
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    itemCount: bookings.length,
                    itemBuilder: (context, index) =>
                        buildBookingItem(bookings[index]),
                  ),
                ),
    );
  }
}
