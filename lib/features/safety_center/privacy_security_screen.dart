import 'package:flutter/material.dart';

class PrivacySecurityScreen extends StatelessWidget {
  final int tier;

  const PrivacySecurityScreen({super.key, required this.tier});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Privacy & Security")),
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
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          "Privacy Controls",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  _PrivacyTile(label: "Forum profile photo", value: "Hidden"),
                  SizedBox(height: 10),
                  _PrivacyTile(
                    label: "Trusted contact emails",
                    value: "Private",
                  ),
                  SizedBox(height: 10),
                  _PrivacyTile(
                    label: "Location sharing",
                    value: "Used only during SOS",
                  ),
                  SizedBox(height: 10),
                  _PrivacyTile(
                    label: "Account security",
                    value: "Protected by login authentication",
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

class _PrivacyTile extends StatelessWidget {
  final String label;
  final String value;

  const _PrivacyTile({required this.label, required this.value});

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
