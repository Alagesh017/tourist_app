import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import '../constants.dart';

class TaxiBookingPage extends StatefulWidget {
  @override
  _TaxiBookingPageState createState() => _TaxiBookingPageState();
}

class _TaxiBookingPageState extends State<TaxiBookingPage> {
  List<dynamic> districts = [];
  List<dynamic> drivers = [];
  List<dynamic> bookings = [];

  bool loadingDistricts = true;
  bool loadingDrivers = false;
  bool loadingBookings = false;

  String? selectedDistrict;
  int? selectedDriverId;

  final _formKey = GlobalKey<FormState>();
  final TextEditingController pickupController = TextEditingController();
  final TextEditingController destinationController = TextEditingController();

  DateTime? selectedDateTime;
  bool isBooking = false;

  int? userId; // user id from SharedPreferences

  @override
  void initState() {
    super.initState();
    _loadUserId();
    fetchDistricts();
  }

  Future<void> _loadUserId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      userId = prefs.getInt('user_id');
    });
    if (userId != null && userId! > 0) {
      fetchUserBookings();
    }
  }

  Future<void> fetchDistricts() async {
    setState(() => loadingDistricts = true);
    try {
      final response = await http.get(Uri.parse("$BASE_URL/districts"));
      if (response.statusCode == 200) {
        setState(() {
          districts = jsonDecode(response.body);
          loadingDistricts = false;
        });
      } else {
        setState(() => loadingDistricts = false);
        Get.snackbar('Error', 'Failed to load districts',
            backgroundColor: Colors.red, colorText: Colors.white);
      }
    } catch (e) {
      setState(() => loadingDistricts = false);
      Get.snackbar('Error', 'Network error: $e',
          backgroundColor: Colors.red, colorText: Colors.white);
    }
  }

  Future<void> fetchDriversForDistrict(String district) async {
    setState(() {
      loadingDrivers = true;
      drivers = [];
      selectedDriverId = null;
    });
    try {
      final response = await http.get(Uri.parse(
          "$BASE_URL/drivers?district=${Uri.encodeComponent(district)}"));
      if (response.statusCode == 200) {
        setState(() {
          drivers = jsonDecode(response.body);
          loadingDrivers = false;
        });
      } else {
        setState(() => loadingDrivers = false);
        Get.snackbar('Error', 'Failed to load drivers',
            backgroundColor: Colors.red, colorText: Colors.white);
      }
    } catch (e) {
      setState(() => loadingDrivers = false);
      Get.snackbar('Error', 'Network error: $e',
          backgroundColor: Colors.red, colorText: Colors.white);
    }
  }

  Future<void> fetchUserBookings() async {
    setState(() {
      loadingBookings = true;
      bookings = [];
    });
    try {
      final response =
          await http.get(Uri.parse("$BASE_URL/bookings?user_id=$userId"));
      if (response.statusCode == 200) {
        setState(() {
          bookings = jsonDecode(response.body);
          loadingBookings = false;
        });
      } else {
        setState(() => loadingBookings = false);
        Get.snackbar('Error', 'Failed to load booking history',
            backgroundColor: Colors.red, colorText: Colors.white);
      }
    } catch (e) {
      setState(() => loadingBookings = false);
      Get.snackbar('Error', 'Network error: $e',
          backgroundColor: Colors.red, colorText: Colors.white);
    }
  }

  Future<void> pickDateTime() async {
    final date = await showDatePicker(
        context: context,
        initialDate: selectedDateTime ?? DateTime.now(),
        firstDate: DateTime.now(),
        lastDate: DateTime.now().add(const Duration(days: 365)));
    if (date != null) {
      final time = await showTimePicker(
          context: context,
          initialTime:
              TimeOfDay.fromDateTime(selectedDateTime ?? DateTime.now()));
      if (time != null) {
        setState(() {
          selectedDateTime =
              DateTime(date.year, date.month, date.day, time.hour, time.minute);
        });
      }
    }
  }

  Future<void> submitBooking() async {
    if (!_formKey.currentState!.validate() ||
        selectedDistrict == null ||
        selectedDriverId == null ||
        selectedDateTime == null) {
      Get.snackbar('Error', 'Please fill all fields',
          backgroundColor: Colors.red, colorText: Colors.white);
      return;
    }

    if (userId == null || userId! <= 0) {
      Get.snackbar('Error', 'User not logged in',
          backgroundColor: Colors.red, colorText: Colors.white);
      return;
    }

    setState(() => isBooking = true);

    final bookingData = {
      "user_id": userId,
      "driver_id": selectedDriverId,
      "pickup_location": pickupController.text.trim(),
      "destination": destinationController.text.trim(),
      "booking_time": selectedDateTime!.toUtc().toIso8601String(),
    };

    try {
      final response = await http.post(Uri.parse("$BASE_URL/book_taxi"),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(bookingData));

      if (response.statusCode == 201) {
        Get.snackbar('Success', 'Taxi booked successfully',
            backgroundColor: Colors.green, colorText: Colors.white);
        pickupController.clear();
        destinationController.clear();
        setState(() {
          selectedDistrict = null;
          selectedDriverId = null;
          selectedDateTime = null;
        });
        await fetchUserBookings();
      } else {
        final error =
            jsonDecode(response.body)['error'] ?? 'Failed to book taxi';
        Get.snackbar('Error', error,
            backgroundColor: Colors.red, colorText: Colors.white);
      }
    } catch (e) {
      Get.snackbar('Error', 'Network error: $e',
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      setState(() => isBooking = false);
    }
  }

  @override
  void dispose() {
    pickupController.dispose();
    destinationController.dispose();
    super.dispose();
  }

  Widget buildDropdown<T>({
    required String label,
    required T? value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
    FormFieldValidator<T?>? validator,
  }) {
    return DropdownButtonFormField<T>(
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
      value: value,
      items: items,
      onChanged: onChanged,
      validator: validator,
    );
  }

  Widget buildBookingHistory() {
    if (loadingBookings) {
      return const Center(child: CircularProgressIndicator());
    }
    if (bookings.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(12),
        child: Text(
          'No booking history found.',
          style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Colors.grey[600]),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: bookings.length,
      itemBuilder: (context, index) {
        final b = bookings[index];
        DateTime parsedDate;
        try {
          parsedDate = HttpDate.parse(b['booking_time']).toLocal();
        } catch (_) {
          parsedDate = DateTime.now();
        }
        String formattedDate =
            DateFormat('yyyy-MM-dd HH:mm').format(parsedDate);
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 3,
          child: ListTile(
            contentPadding:
                const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            title: Text("Booking #${b['id']}",
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text("Pickup: ${b['pickup_location']}"),
                Text("Destination: ${b['destination']}"),
                Text("Date & Time: $formattedDate"),
                Text(
                    "Driver: ${b['driver_name']} (Phone: ${b['driver_phone']})"),
                Text("Taxi #: ${b['taxi_number']}"),
                Text("Status: ${b['status'] ?? 'N/A'}"),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Book a Taxi"),
        backgroundColor: const Color(0xFF56AB2F),
      ),
      body: loadingDistricts
          ? Center(
              child: CircularProgressIndicator(color: const Color(0xFF56AB2F)))
          : Padding(
              padding: const EdgeInsets.all(16),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          buildDropdown<String>(
                            label: "Select District",
                            value: selectedDistrict,
                            items: districts
                                .map<DropdownMenuItem<String>>((d) =>
                                    DropdownMenuItem(
                                        value: d['name'],
                                        child: Text(d['name'])))
                                .toList(),
                            onChanged: (val) {
                              setState(() {
                                selectedDistrict = val;
                                selectedDriverId = null;
                                drivers = [];
                                loadingDrivers = true;
                              });
                              if (val != null) fetchDriversForDistrict(val);
                            },
                            validator: (val) =>
                                val == null ? 'Please select district' : null,
                          ),
                          const SizedBox(height: 16),
                          loadingDrivers
                              ? Center(
                                  child: CircularProgressIndicator(
                                      color: const Color(0xFF56AB2F)))
                              : buildDropdown<int>(
                                  label: "Select Driver",
                                  value: selectedDriverId,
                                  items: drivers
                                      .map<
                                          DropdownMenuItem<
                                              int>>((d) => DropdownMenuItem(
                                          value: d['id'] as int,
                                          child: Text(
                                              "${d['name']} (${d['taxi_number']})")))
                                      .toList(),
                                  onChanged: (val) {
                                    setState(() {
                                      selectedDriverId = val;
                                    });
                                  },
                                  validator: (val) => val == null
                                      ? 'Please select driver'
                                      : null,
                                ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: pickupController,
                            decoration: InputDecoration(
                                labelText: "Pickup Location",
                                border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10))),
                            validator: (val) => val == null || val.isEmpty
                                ? 'Enter pickup location'
                                : null,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: destinationController,
                            decoration: InputDecoration(
                                labelText: "Destination",
                                border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10))),
                            validator: (val) => val == null || val.isEmpty
                                ? 'Enter destination'
                                : null,
                          ),
                          const SizedBox(height: 16),
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                                selectedDateTime == null
                                    ? "Select Date & Time"
                                    : DateFormat('yyyy-MM-dd – HH:mm')
                                        .format(selectedDateTime!),
                                style: const TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.w600)),
                            trailing: const Icon(Icons.calendar_today),
                            onTap: pickDateTime,
                          ),
                          const SizedBox(height: 24),
                          ElevatedButton(
                            onPressed: isBooking ? null : submitBooking,
                            style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF56AB2F),
                                minimumSize: const Size(double.infinity, 50)),
                            child: isBooking
                                ? const CircularProgressIndicator(
                                    color: Colors.white)
                                : const Text(
                                    "Book Taxi",
                                    style: TextStyle(fontSize: 18),
                                  ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 40),
                    const Text(
                      "Your Booking History",
                      style:
                          TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    const Divider(),
                    buildBookingHistory(),
                  ],
                ),
              ),
            ),
    );
  }
}
