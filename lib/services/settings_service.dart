import 'package:flutter/material.dart';

class SettingsService extends ChangeNotifier {
  bool _darkMode = false;
  bool _notifications = true;
  String _language = "English";
  String _location = "Bapatla";

  // Getters
  bool get darkMode => _darkMode;
  bool get notifications => _notifications;
  String get language => _language;
  String get location => _location;

  // Setters
  void setDarkMode(bool value) {
    _darkMode = value;
    notifyListeners();
  }

  void setNotifications(bool value) {
    _notifications = value;
    notifyListeners();
  }

  void setLanguage(String value) {
    _language = value;
    notifyListeners();
  }

  void setLocation(String value) {
    _location = value;
    notifyListeners();
  }
}