import 'package:flutter/material.dart';

class SafetyBriefScreen extends StatelessWidget {
  const SafetyBriefScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final purple = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(title: const Text("Safety Brief")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            "Today's Safety Brief",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 16),

          SafetyBriefCard(
            icon: Icons.warning_amber,
            color: Colors.red,
            title: "High risk spike after 9PM",
            description:
                "Multiple incident reports were submitted near Station Road.",
          ),

          SafetyBriefCard(
            icon: Icons.report_problem,
            color: Colors.orange,
            title: "3 scam alerts in Bangkok",
            description:
                "Taxi overcharging and fake booking scams reported this week.",
          ),

          SafetyBriefCard(
            icon: Icons.verified,
            color: purple,
            title: "2 verified emergency incidents",
            description:
                "Community confirmed incidents reported in the last 7 days.",
          ),

          const SizedBox(height: 20),

          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              "Safety Brief summarizes important safety signals from community reports. Always review details before traveling.",
              style: TextStyle(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

class SafetyBriefCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String description;

  const SafetyBriefCard({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color),
            ),

            const SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    description,
                    style: TextStyle(color: Colors.grey.shade700),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
