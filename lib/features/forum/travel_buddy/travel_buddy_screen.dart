import 'package:flutter/material.dart';
import 'travel_buddy_post_screen.dart';

class TravelBuddyScreen extends StatelessWidget {
  final int tier;

  const TravelBuddyScreen({super.key, required this.tier});

  @override
  Widget build(BuildContext context) {
    // Block Tier 0 and Tier 1
    if (tier < 2) {
      return Scaffold(
        appBar: AppBar(title: const Text("Travel Buddy")),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              "Travel Buddy is available only for Tier 2 trusted users.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Travel Buddy Board"),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const TravelBuddyPostScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          TravelBuddyCard(
            destination: "Seoul",
            dates: "May 10 – May 18",
            travelStyle: "Budget / Exploring",
            lookingFor: "Female travel partner",
          ),
          TravelBuddyCard(
            destination: "Bangkok",
            dates: "June 2 – June 6",
            travelStyle: "Shopping + Food",
            lookingFor: "Chill travel buddy",
          ),
        ],
      ),
    );
  }
}

class TravelBuddyCard extends StatelessWidget {
  final String destination;
  final String dates;
  final String travelStyle;
  final String lookingFor;

  const TravelBuddyCard({
    super.key,
    required this.destination,
    required this.dates,
    required this.travelStyle,
    required this.lookingFor,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              destination,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 6),

            Text("Dates: $dates"),

            const SizedBox(height: 6),

            Text("Travel style: $travelStyle"),

            const SizedBox(height: 6),

            Text("Looking for: $lookingFor"),

            const SizedBox(height: 10),

            Align(
              alignment: Alignment.centerRight,
              child: OutlinedButton(
                onPressed: () {
                  // Private match later
                },
                child: const Text("Request Match"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
