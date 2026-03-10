import 'package:flutter/material.dart';

class ForumRulesScreen extends StatelessWidget {
  const ForumRulesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Rules & Safety Education")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          _RuleCard(
            title: "How to post safely",
            text:
                "Share only relevant safety details. Keep posts structured, practical, and clear.",
          ),
          _RuleCard(
            title: "What not to share",
            text:
                "Do not share live location, personal contact details, exact itinerary, or sensitive identity details.",
          ),
          _RuleCard(
            title: "Digital safety tips",
            text:
                "Use strong passwords, avoid public oversharing, and be careful when discussing travel timing in public spaces.",
          ),
          _RuleCard(
            title: "Reporting abuse",
            text:
                "Report spam, false information, or harmful behavior immediately. Repeated misuse may lead to account restriction.",
          ),
          _RuleCard(
            title: "Travel Buddy warning",
            text:
                "Travel Buddy is for trusted users only. Matching should stay temporary and safety-first.",
          ),
        ],
      ),
    );
  }
}

class _RuleCard extends StatelessWidget {
  final String title;
  final String text;

  const _RuleCard({required this.title, required this.text});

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
              title,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(text),
          ],
        ),
      ),
    );
  }
}
