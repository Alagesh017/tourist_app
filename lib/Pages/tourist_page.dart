import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';


class TouristPage extends StatelessWidget {
  final String districtName;
  final String spotName;
  final String imagePath;
  final String description;
  final String mapUrl;

  TouristPage(this.districtName, this.spotName, this.imagePath,
      this.description, this.mapUrl,
      {Key? key})
      : super(key: key);

 void _openGoogleMaps() async {
  String googleMapsUrl = "https://www.google.com/maps/dir/?api=1&destination=${Uri.encodeComponent(mapUrl)}";

  Uri googleMapsUri = Uri.parse(googleMapsUrl);
  print("Opening Google Maps: $googleMapsUrl");  

  if (await canLaunchUrl(googleMapsUri)) {
    await launchUrl(googleMapsUri, mode: LaunchMode.externalApplication);
  } else {
    print("Could not open Google Maps.");
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(spotName,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            flex: 5,
            child: ClipRRect(
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
              child: Image.asset(
                imagePath,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          ),
          Expanded(
            flex: 4,
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    spotName,
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 10),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Text(
                        description,
                        style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                        textAlign: TextAlign.justify,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(
                horizontal: 20, vertical: 15), 
            child: ElevatedButton.icon(
              onPressed: _openGoogleMaps,
              icon: Icon(Icons.location_on,
                  color: Colors.blue.shade600, size: 26),
              label: Text(
                "View on Map",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.blue.shade600,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    Colors.white, // White background for a modern look
                padding: EdgeInsets.symmetric(vertical: 18, horizontal: 26),
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(15), // Smooth rounded corners
                  side: BorderSide(
                      color: Colors.blue.shade600, width: 2), // Border effect
                ),
                elevation: 5, // Soft shadow effect
                shadowColor: Colors.blue.withOpacity(0.2),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
