import 'package:flutter/material.dart';

class SosContextSheet extends StatelessWidget {
  const SosContextSheet({super.key});

  static const List<String> contexts = [
    'Harassment',
    'Medical Emergency',
    'Lost / Unsafe Area',
    'Suspicious Person',
    'Other Danger',
  ];

  void _confirm(BuildContext context, String value) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text('Confirm SOS'),
        content: Text(
          'You are about to send an SOS for:\n\n$value\n\n'
          'Emergency services and trusted contacts will be notified.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(context); // dialog
              Navigator.pop(context); // bottom sheet
            },
            child: const Text('SEND SOS'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Select Situation',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          ...contexts.map(
            (e) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: Colors.grey.shade900,
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                tileColor: Colors.transparent,
                title: Text(
                  e,
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
                trailing: const Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: Colors.white70,
                ),
                onTap: () => _confirm(context, e),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
