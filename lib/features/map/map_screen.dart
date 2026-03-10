import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  GoogleMapController? mapController;
  Set<Marker> markers = {};

  final Map<String, LatLng> cityLocations = {
    "Colombo": const LatLng(6.9271, 79.8612),
    "Kandy": const LatLng(7.2906, 80.6337),
    "Jaffna": const LatLng(9.6615, 80.0255),
  };

  Color getRiskColor(int score) {
    if (score >= 7) return Colors.red;
    if (score >= 4) return Colors.orange;
    return Colors.green;
  }

  Future<void> loadSafetyScores() async {
    final snapshot = await _firestore.collection("map_safety_scores").get();

    Set<Marker> newMarkers = {};

    for (var doc in snapshot.docs) {
      final data = doc.data();
      final city = data["city"];
      final score = data["totalScore"] ?? 0;

      if (!cityLocations.containsKey(city)) continue;

      newMarkers.add(
        Marker(
          markerId: MarkerId(city),
          position: cityLocations[city]!,
          infoWindow: InfoWindow(title: city, snippet: "Safety Score: $score"),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            score >= 7
                ? BitmapDescriptor.hueRed
                : score >= 4
                ? BitmapDescriptor.hueOrange
                : BitmapDescriptor.hueGreen,
          ),
        ),
      );
    }

    setState(() {
      markers = newMarkers;
    });
  }

  @override
  void initState() {
    super.initState();
    loadSafetyScores();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Safety Map")),
      body: GoogleMap(
        initialCameraPosition: const CameraPosition(
          target: LatLng(7.8731, 80.7718), // Sri Lanka center
          zoom: 7,
        ),
        markers: markers,
        onMapCreated: (controller) {
          mapController = controller;
        },
      ),
    );
  }
}
