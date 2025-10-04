// ✅ For using ChangeNotifier (so the UI can listen for changes)
import 'package:flutter/cupertino.dart';

// ✅ This file handles saving/retrieving dark mode setting (SharedPreferences)
import '../services/dark_theme_prefs.dart';

// ✅ This provider manages whether the app is in dark mode or not
class DarkThemeProvider with ChangeNotifier {
  // 🧠 Create an instance of DarkThemePrefs (helper to read/write to local storage)
  DarkThemePrefs darkThemePrefs = DarkThemePrefs();

  // 🌑 This holds whether dark theme is ON (true) or OFF (false)
  bool _darkTheme = false;

  // 🔓 Public getter so UI can know if dark mode is enabled
  bool get getDarkTheme => _darkTheme;

  // 🔄 Setter to update the theme mode
  set setDarkTheme(bool value) {
    _darkTheme = value;                   // Update local state
    darkThemePrefs.setDarkTheme(value);  // Save the new value in device storage
    notifyListeners();                   // Notify the UI to rebuild
  }
}
// ✅ This provider can be used in the main app to switch themes