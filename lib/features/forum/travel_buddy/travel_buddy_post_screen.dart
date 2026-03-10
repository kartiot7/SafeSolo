import 'package:flutter/material.dart';

class TravelBuddyPostScreen extends StatefulWidget {
  const TravelBuddyPostScreen({super.key});

  @override
  State<TravelBuddyPostScreen> createState() => _TravelBuddyCreateScreenState();
}

class _TravelBuddyCreateScreenState extends State<TravelBuddyPostScreen> {
  final destinationController = TextEditingController();
  final styleController = TextEditingController();
  final lookingForController = TextEditingController();
  final shareController = TextEditingController();

  DateTimeRange? selectedDates;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Create Travel Buddy Post")),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            /// DESTINATION
            TextField(
              controller: destinationController,
              decoration: const InputDecoration(labelText: "Destination"),
            ),

            const SizedBox(height: 16),

            /// DATE RANGE
            OutlinedButton(
              onPressed: () async {
                final picked = await showDateRangePicker(
                  context: context,
                  firstDate: DateTime.now(),
                  lastDate: DateTime(2030),
                );

                if (picked != null) {
                  setState(() {
                    selectedDates = picked;
                  });
                }
              },
              child: Text(
                selectedDates == null
                    ? "Select travel dates"
                    : "${selectedDates!.start.day}/${selectedDates!.start.month} - ${selectedDates!.end.day}/${selectedDates!.end.month}",
              ),
            ),

            const SizedBox(height: 16),

            /// TRAVEL STYLE
            TextField(
              controller: styleController,
              decoration: const InputDecoration(
                labelText: "Travel Style (Budget / Luxury / Adventure)",
              ),
            ),

            const SizedBox(height: 16),

            /// LOOKING FOR
            TextField(
              controller: lookingForController,
              decoration: const InputDecoration(
                labelText: "What kind of buddy?",
              ),
            ),

            const SizedBox(height: 16),

            /// SHARE / NOT SHARE
            TextField(
              controller: shareController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: "What you will share / not share",
              ),
            ),

            const SizedBox(height: 20),

            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                "Safety Rule: Do not share real-time location or detailed itinerary. Matching will happen privately.",
              ),
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: 220,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  /// Firestore later

                  Navigator.pop(context);
                },
                child: const Text("Post"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
