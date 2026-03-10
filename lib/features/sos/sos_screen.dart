import 'package:flutter/material.dart';

import 'sos_controller.dart';
import 'sos_countdown.dart';
import 'sos_context_sheet.dart';

class SosScreen extends StatefulWidget {
  const SosScreen({super.key});

  @override
  State<SosScreen> createState() => _SosScreenState();
}

class _SosScreenState extends State<SosScreen> {
  final SosController _controller = SosController();

  bool _sending = false;
  String _sendingLabel = '';

  void _showSending(String label) {
    setState(() {
      _sending = true;
      _sendingLabel = label;
    });
  }

  void _hideSending() {
    if (!mounted) return;
    setState(() {
      _sending = false;
      _sendingLabel = '';
    });
  }

  Future<void> _sendSOS({required String type, required String context}) async {
    _showSending('Preparing SOS...');

    try {
      final ready = await _controller.prepareSOS();

      if (!ready) {
        _hideSending();
        return;
      }

      if (!mounted) return;
      _showSending('Opening emergency email...');

      await _controller.sendSOS(type: type, contextLabel: context);

      if (!mounted) return;
      _hideSending();

      ScaffoldMessenger.of(this.context).showSnackBar(
        const SnackBar(
          content: Text('SOS email opened and live location sharing started.'),
        ),
      );

      setState(() {});
    } catch (e) {
      if (!mounted) return;
      _hideSending();

      ScaffoldMessenger.of(
        this.context,
      ).showSnackBar(SnackBar(content: Text('SOS failed: $e')));
    }
  }

  Future<void> _onSingleTap() async {
    final selectedContext = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.black,
      builder: (_) => const SosContextSheet(),
    );

    if (!mounted) return;
    if (selectedContext == null || selectedContext.trim().isEmpty) return;

    await _sendSOS(type: 'single', context: selectedContext);
  }

  void _onDoubleTap() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SosCountdown(
          seconds: 3,
          onComplete: () async {
            await _sendSOS(type: 'double', context: 'Blind SOS');
          },
          onCancel: () async {
            if (_controller.isActive) {
              await _controller.cancelSOS();
            }
          },
        ),
      ),
    );
  }

  Future<void> _stopLiveSharing() async {
    _showSending('Stopping live location sharing...');

    await _controller.stopSOS();

    if (!mounted) return;
    _hideSending();

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('SOS session stopped.')));

    setState(() {});
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool sosActive = _controller.isActive;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        title: const Text('SOS', style: TextStyle(color: Colors.white)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () async {
            if (_controller.isActive) {
              await _controller.stopSOS();
            }

            if (!mounted) return;
            Navigator.pop(this.context);
          },
        ),
      ),
      body: Stack(
        children: [
          Center(
            child: GestureDetector(
              onTap: _onSingleTap,
              onDoubleTap: _onDoubleTap,
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.red.shade700,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.red.withValues(alpha: 0.35),
                      blurRadius: 25,
                      spreadRadius: 8,
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: const Text(
                  'SOS',
                  style: TextStyle(
                    fontSize: 42,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 150,
            left: 24,
            right: 24,
            child: Column(
              children: [
                const Text(
                  'Single tap for contextual SOS\nDouble tap for blind SOS',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70, fontSize: 15),
                ),
                const SizedBox(height: 14),
                if (sosActive)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.greenAccent),
                    ),
                    child: Text(
                      'Live location sharing active\nSession: ${_controller.activeSosSessionId ?? "-"}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                    ),
                  ),
              ],
            ),
          ),
          if (sosActive && !_sending)
            Positioned(
              bottom: 24,
              left: 24,
              right: 24,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.white),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: _stopLiveSharing,
                child: const Text('Stop Live Sharing'),
              ),
            ),
          if (_sending) _buildSendingOverlay(),
        ],
      ),
    );
  }

  Widget _buildSendingOverlay() {
    return Container(
      color: Colors.black.withValues(alpha: 0.85),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(color: Colors.red),
          const SizedBox(height: 16),
          Text(
            _sendingLabel,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
