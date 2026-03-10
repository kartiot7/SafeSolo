import 'package:flutter/material.dart';

class SosGuide extends StatelessWidget {
  const SosGuide({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Text(
            'How SOS Works',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 16),

          Text(
            '• Single tap SOS\n'
            'Choose the situation → SOS is sent\n\n'
            '• Double tap SOS\n'
            'Immediate alert without questions\n\n'
            '• SOS shares your location and alerts\n'
            'emergency services, trusted contacts\n'
            'and nearby verified users\n\n'
            'Use double tap if you cannot think or speak.',
            style: TextStyle(color: Colors.white70, fontSize: 15),
          ),

          SizedBox(height: 20),
        ],
      ),
    );
  }
}
