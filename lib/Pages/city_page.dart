import 'dart:convert';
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
      final response =
          await http.get(Uri.parse("http://192.168.193.1:5000/spots"));

      if (response.statusCode == 200) {
        Map<String, dynamic> data = json.decode(response.body);

        setState(() {
          spots =
              List<Map<String, dynamic>>.from(data[widget.districtName] ?? []);
          isLoading = false;
        });
      } else {
        Get.snackbar("Error", "Failed to load tourist spots");
      }
    } catch (e) {
      Get.snackbar("Error", "Something went wrong");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Tourist Spots in ${widget.districtName}'),
        centerTitle: true,
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : spots.isEmpty
              ? Center(child: Text("No tourist spots available."))
              : Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: ListView.builder(
                    itemCount: spots.length,
                    itemBuilder: (context, index) {
                      return GestureDetector(
                        onTap: () {
                          Get.to(() => TouristPage(
                                widget.districtName,
                                spots[index]["name"],
                                spots[index]["image"],
                                spots[index]["description"],
                                spots[index]["mapUrl"],
                              ));
                        },
                        child: Card(
                          margin: EdgeInsets.symmetric(
                              vertical: 10, horizontal: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          elevation: 5,
                          child: Container(
                            padding: EdgeInsets.all(12),
                            height: 140,
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.asset(
                                    spots[index]["image"],
                                    width: 100,
                                    height: 100,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                SizedBox(width: 15),
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        spots[index]["name"],
                                        style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black87,
                                        ),
                                      ),
                                      SizedBox(height: 5),
                                      Text(
                                        "Click for details",
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(Icons.arrow_forward_ios,
                                    color: Colors.blueGrey, size: 24),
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
