import 'package:flutter/foundation.dart';

class UserSession extends ChangeNotifier {
  int tier = 0;
  String displayName = "Guest";
  String displayId = "GUEST";

  bool get isGuest => tier == 0;
  bool get isTier1 => tier >= 1;
  bool get isTier2 => tier >= 2;

  void setGuest() {
    tier = 0;
    displayName = "Guest";
    displayId = "GUEST";
    notifyListeners();
  }

  void setUser({
    required int userTier,
    required String name,
    required String id,
  }) {
    tier = userTier;
    displayName = name;
    displayId = id;
    notifyListeners();
  }

  void logout() {
    setGuest();
  }
}
