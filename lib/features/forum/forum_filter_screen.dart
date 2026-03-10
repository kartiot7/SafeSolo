import 'package:flutter/material.dart';

class ForumFilterScreen extends StatefulWidget {
  const ForumFilterScreen({super.key});

  @override
  State<ForumFilterScreen> createState() => _ForumFilterScreenState();
}

class _ForumFilterScreenState extends State<ForumFilterScreen> {
  String selectedCity = "All";
  String selectedTime = "Any";
  int selectedRisk = 0;

  final cities = ["All", "Colombo", "Kandy", "Jaffna"];

  final timeOptions = ["Any", "Morning", "Afternoon", "Evening", "Night"];

  final riskLevels = [
    {"label": "Any", "value": 0},
    {"label": "Low", "value": 1},
    {"label": "Medium", "value": 2},
    {"label": "High", "value": 3},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Filters")),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// CITY
            const Text("City", style: TextStyle(fontWeight: FontWeight.bold)),

            const SizedBox(height: 8),

            DropdownButtonFormField<String>(
              initialValue: selectedCity,
              items: cities.map((city) {
                return DropdownMenuItem(value: city, child: Text(city));
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedCity = value!;
                });
              },
            ),

            const SizedBox(height: 20),

            /// TIME
            const Text("Time", style: TextStyle(fontWeight: FontWeight.bold)),

            const SizedBox(height: 8),

            DropdownButtonFormField<String>(
              initialValue: selectedTime,
              items: timeOptions.map((time) {
                return DropdownMenuItem(value: time, child: Text(time));
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedTime = value!;
                });
              },
            ),

            const SizedBox(height: 20),

            /// RISK
            const Text(
              "Risk Level",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            DropdownButtonFormField<int>(
              initialValue: selectedRisk,
              items: riskLevels.map((risk) {
                return DropdownMenuItem(
                  value: risk["value"] as int,
                  child: Text(risk["label"] as String),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedRisk = value!;
                });
              },
            ),

            const Spacer(),

            /// BUTTONS
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      setState(() {
                        selectedCity = "All";
                        selectedTime = "Any";
                        selectedRisk = 0;
                      });
                    },
                    child: const Text("Reset"),
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context, {
                        "city": selectedCity,
                        "time": selectedTime,
                        "risk": selectedRisk,
                      });
                    },
                    child: const Text("Apply Filters"),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
