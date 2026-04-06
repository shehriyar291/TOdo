import 'package:flutter/foundation.dart';

class ThemeViewModel extends ChangeNotifier {
  bool _isDarkMode = false;
  String _serverUrl = 'http://10.0.2.2:3000/api';

  bool get isDarkMode => _isDarkMode;
  String get serverUrl => _serverUrl;

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

  void setDarkMode(bool value) {
    if (_isDarkMode == value) return;
    _isDarkMode = value;
    notifyListeners();
  }

  void setServerUrl(String url) {
    if (_serverUrl == url) return;
    _serverUrl = url.trim();
    notifyListeners();
  }
}
