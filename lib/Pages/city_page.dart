import 'dart:convert';
import '../constants.dart'; // Import base url constant
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'tourist_page.dart';

class CityPage extends StatefulWidget {
  final String districtName;
  CityPage(this.districtName, {Key? key}) : super(key: key);

  @override
  _CityPageState createState() => _CityPageState();
}

class _CityPageState extends State<CityPage> {
  List<Map<String, dynamic>> spots = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchTouristSpots();
  }

  Future<void> fetchTouristSpots() async {
    try {
      final response = await http.get(Uri.parse("$BASE_URL/spots"));

      if (response.statusCode == 200) {
        Map<String, dynamic> data = json.decode(response.body);

        setState(() {
          spots =
              List<Map<String, dynamic>>.from(data[widget.districtName] ?? []);
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
        Get.snackbar(
          "Error",
          "Failed to load tourist spots",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.withOpacity(0.9),
          colorText: Colors.white,
        );
      }
    } catch (e) {
      setState(() => isLoading = false);
      Get.snackbar(
        "Error",
        "Something went wrong: $e",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.9),
        colorText: Colors.white,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Tourist Spots in ${widget.districtName}',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF56AB2F), Color(0xFFA8E063)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        elevation: 6,
      ),
      body: isLoading
          ? Center(
              child: CircularProgressIndicator(
                color: Color(0xFF56AB2F),
                strokeWidth: 4,
              ),
            )
          : spots.isEmpty
              ? Center(
                  child: Text(
                    "No tourist spots available.",
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(color: Colors.grey),
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: ListView.builder(
                    itemCount: spots.length,
                    itemBuilder: (context, index) {
                      final spot = spots[index];
                      return Card(
                        margin:
                            EdgeInsets.symmetric(vertical: 10, horizontal: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        elevation: 5,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(15),
                          splashColor: Color(0xFFA8E063).withOpacity(0.3),
                          onTap: () {
                            Get.to(() => TouristPage(
                                  widget.districtName,
                                  spot["name"],
                                  spot["image"],
                                  spot["description"],
                                  spot["mapUrl"],
                                ));
                          },
                          child: Container(
                            padding: EdgeInsets.all(12),
                            height: 140,
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.asset(
                                    spot["image"],
                                    width: 110,
                                    height: 110,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Container(
                                      width: 110,
                                      height: 110,
                                      color: Colors.grey[300],
                                      child: Icon(Icons.image_not_supported,
                                          size: 50, color: Colors.grey[600]),
                                    ),
                                  ),
                                ),
                                SizedBox(width: 18),
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        spot["name"],
                                        style: TextStyle(
                                          fontSize: 22,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black87,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      SizedBox(height: 8),
                                      Text(
                                        "Tap for details",
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  Icons.arrow_forward_ios,
                                  color: Colors.blueGrey,
                                  size: 24,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
