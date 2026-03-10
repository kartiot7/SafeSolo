import 'package:flutter/material.dart';

class RulesEducationScreen extends StatelessWidget {
  final int tier;

  const RulesEducationScreen({super.key, required this.tier});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Rules & Education")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Community Rules",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  SizedBox(height: 12),
                  Text("• Do not post false or misleading safety reports."),
                  SizedBox(height: 8),
                  Text("• Do not share private personal details publicly."),
                  SizedBox(height: 8),
                  Text("• Use SOS only in urgent situations."),
                  SizedBox(height: 8),
                  Text("• Respect other users and report abuse properly."),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Safety Education",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  SizedBox(height: 12),
                  Text("• Prefer well-lit and busy routes."),
                  SizedBox(height: 8),
                  Text("• Review community reports before travel."),
                  SizedBox(height: 8),
                  Text("• Add trusted contacts before using SOS."),
                  SizedBox(height: 8),
                  Text("• Avoid sharing real-time plans publicly."),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
