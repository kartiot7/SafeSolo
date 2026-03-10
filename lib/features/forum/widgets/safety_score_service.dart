import 'package:cloud_firestore/cloud_firestore.dart';

class SafetyScoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  int riskToPoints(int risk) {
    switch (risk) {
      case 3:
        return 3;
      case 2:
        return 2;
      default:
        return 1;
    }
  }

  Future<void> updateMapSafetyScore({
    required String city,
    required String category,
    required int risk,
  }) async {
    final docRef = _firestore.collection('map_risk_scores').doc(city);
    final points = riskToPoints(risk);

    int routeIncrement = 0;
    int incidentIncrement = 0;
    int placeIncrement = 0;

    if (category == "Route") {
      routeIncrement = 1;
    } else if (category == "Incident") {
      incidentIncrement = 1;
    } else if (category == "Place") {
      placeIncrement = 1;
    }

    await docRef.set({
      "city": city,
      "totalScore": FieldValue.increment(points),
      "routeReports": FieldValue.increment(routeIncrement),
      "incidentReports": FieldValue.increment(incidentIncrement),
      "placeReports": FieldValue.increment(placeIncrement),
      "updatedAt": FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
