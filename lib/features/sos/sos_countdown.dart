import 'dart:async';
import 'package:flutter/material.dart';

class SosCountdown extends StatefulWidget {
  final int seconds;
  final VoidCallback onComplete;
  final VoidCallback onCancel;

  const SosCountdown({
    super.key,
    required this.seconds,
    required this.onComplete,
    required this.onCancel,
  });

  @override
  State<SosCountdown> createState() => _SosCountdownState();
}

class _SosCountdownState extends State<SosCountdown> {
  late int _remaining;
  Timer? _timer;
  bool _sent = false;

  @override
  void initState() {
    super.initState();
    _remaining = widget.seconds;

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remaining == 1) {
        timer.cancel();
        _handleSend();
      } else {
        if (mounted) {
          setState(() {
            _remaining--;
          });
        }
      }
    });
  }

  void _handleSend() {
    if (!mounted) return;

    setState(() {
      _sent = true;
    });

    widget.onComplete();

    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.pop(context);
      }
    });
  }

  void _handleCancel() {
    _timer?.cancel();
    widget.onCancel();

    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.warning_rounded, color: Colors.red, size: 90),
                const SizedBox(height: 24),

                if (!_sent) ...[
                  const Text(
                    'Sending SOS in',
                    style: TextStyle(color: Colors.white70, fontSize: 18),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '$_remaining',
                    style: const TextStyle(
                      color: Colors.red,
                      fontSize: 64,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Double tap SOS activates a blind emergency alert.\nCancel now if this was accidental.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white54, fontSize: 14),
                  ),
                  const SizedBox(height: 40),
                  TextButton(
                    onPressed: _handleCancel,
                    child: const Text(
                      'CANCEL',
                      style: TextStyle(color: Colors.white70, fontSize: 16),
                    ),
                  ),
                ] else ...[
                  const SizedBox(height: 16),
                  const Text(
                    'SOS activated.\nEmergency email and live location sharing started.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.greenAccent,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
