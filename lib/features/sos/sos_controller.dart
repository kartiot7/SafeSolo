import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '/core/services/location_service.dart';

class SosController extends ChangeNotifier {
  bool _isActive = false;
  Position? _cachedPosition;
  StreamSubscription<Position>? _liveLocationSubscription;
  String? _activeSosSessionId;

  bool get isActive => _isActive;
  String? get activeSosSessionId => _activeSosSessionId;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// STEP 1: Prepare SOS (permissions + first location + start live tracking)
  Future<bool> prepareSOS() async {
    if (_isActive) return false;

    _isActive = true;
    notifyListeners();

    try {
      _cachedPosition = await LocationService.getCurrentLocation();
      await _startLiveLocationSharing();
      return true;
    } catch (e) {
      _reset();
      rethrow;
    }
  }

  /// STEP 2: Send SOS email
  Future<void> sendSOS({required String type, String? contextLabel}) async {
    try {
      final position =
          _cachedPosition ?? await LocationService.getCurrentLocation();

      await _sendEmailToTrustedContacts(
        type: type,
        context: contextLabel ?? 'Blind SOS',
        lat: position.latitude,
        lng: position.longitude,
      );

      debugPrint('SOS EMAIL OPENED');
      debugPrint('Type: $type');
      debugPrint('Context: ${contextLabel ?? 'Blind SOS'}');
      debugPrint('Lat: ${position.latitude}');
      debugPrint('Lng: ${position.longitude}');
      debugPrint('Session ID: $_activeSosSessionId');
    } catch (e) {
      debugPrint('SOS FAILED: $e');
    }
  }

  /// Fetch trusted contact emails from Firestore
  Future<List<String>> _getTrustedContactEmails() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('User not logged in');
    }

    final snapshot = await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('trustedContacts')
        .get();

    if (snapshot.docs.isEmpty) {
      debugPrint('No trusted contacts found');
      return [];
    }

    final emails = snapshot.docs
        .map((doc) => doc.data()['email'])
        .where((email) => email != null && email.toString().trim().isNotEmpty)
        .map((email) => email.toString().trim())
        .toList();

    return emails;
  }

  /// Get current user's name
  Future<String> _getCurrentUserName() async {
    final user = _auth.currentUser;
    if (user == null) return 'SafeSolo User';

    final doc = await _firestore.collection('users').doc(user.uid).get();
    final data = doc.data();

    return data?['name'] ?? 'SafeSolo User';
  }

  /// Open default mail app with SOS message
  Future<void> _sendEmailToTrustedContacts({
    required String type,
    required String context,
    required double lat,
    required double lng,
  }) async {
    final contacts = await _getTrustedContactEmails();

    if (contacts.isEmpty) {
      debugPrint('No trusted email contacts to notify');
      return;
    }

    final userName = await _getCurrentUserName();
    final recipients = contacts.join(',');

    final subject = Uri.encodeComponent('🚨 SafeSolo SOS Alert');
    final body = Uri.encodeComponent('''
This is an emergency alert from $userName.

Type: $type
Context: $context

Current location:
https://maps.google.com/?q=$lat,$lng

SOS Session ID:
${_activeSosSessionId ?? "Not available"}

Note:
The user may still be moving. Their live emergency location is being updated in the SafeSolo system.
''');

    final uri = Uri.parse('mailto:$recipients?subject=$subject&body=$body');

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      throw Exception('Could not open email application');
    }
  }

  /// Start live location updates to Firestore
  Future<void> _startLiveLocationSharing() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('User not logged in');
    }

    final firstPosition =
        _cachedPosition ?? await LocationService.getCurrentLocation();

    final sessionRef = await _firestore.collection('sos_sessions').add({
      'userId': user.uid,
      'isActive': true,
      'startedAt': FieldValue.serverTimestamp(),
      'lastUpdatedAt': FieldValue.serverTimestamp(),
      'latitude': firstPosition.latitude,
      'longitude': firstPosition.longitude,
    });

    _activeSosSessionId = sessionRef.id;

    _liveLocationSubscription =
        Geolocator.getPositionStream(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            distanceFilter: 10,
          ),
        ).listen((Position position) async {
          _cachedPosition = position;

          if (_activeSosSessionId == null) return;

          await _firestore
              .collection('sos_sessions')
              .doc(_activeSosSessionId)
              .set({
                'userId': user.uid,
                'isActive': true,
                'lastUpdatedAt': FieldValue.serverTimestamp(),
                'latitude': position.latitude,
                'longitude': position.longitude,
              }, SetOptions(merge: true));

          debugPrint(
            'LIVE LOCATION UPDATED: ${position.latitude}, ${position.longitude}',
          );
        });
  }

  /// Stop live location sharing and mark session closed
  Future<void> stopSOS() async {
    final sessionId = _activeSosSessionId;

    await _liveLocationSubscription?.cancel();
    _liveLocationSubscription = null;

    if (sessionId != null) {
      await _firestore.collection('sos_sessions').doc(sessionId).set({
        'isActive': false,
        'endedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }

    _reset();
  }

  /// Cancel SOS safely
  Future<void> cancelSOS() async {
    await stopSOS();
  }

  /// Internal reset
  void _reset() {
    _cachedPosition = null;
    _activeSosSessionId = null;
    _isActive = false;
    notifyListeners();
  }
}
