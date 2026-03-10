import 'package:flutter/material.dart';

class SafetyAccountScreen extends StatelessWidget {
  final int tier;

  const SafetyAccountScreen({super.key, required this.tier});

  String _tierText() {
    switch (tier) {
      case 2:
        return "Tier 2 Trusted";
      case 1:
        return "Tier 1 Verified";
      default:
        return "Tier 0 Guest";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Safety Account")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Row(
                    children: [
                      Expanded(
                        child: Text(
                          "Account Safety Status",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _StatusTile(label: "Current Tier", value: _tierText()),
                  const SizedBox(height: 10),
                  _StatusTile(
                    label: "Travel Buddy Access",
                    value: tier >= 2 ? "Enabled" : "Tier 2 required",
                  ),
                  const SizedBox(height: 10),
                  _StatusTile(
                    label: "Forum Posting",
                    value: tier == 0 ? "Blocked" : "Enabled",
                  ),
                  const SizedBox(height: 10),
                  _StatusTile(
                    label: "SOS Access",
                    value: tier == 0 ? "Blocked" : "Enabled",
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusTile extends StatelessWidget {
  final String label;
  final String value;

  const _StatusTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(label)),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
