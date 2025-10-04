import 'package:shared_preferences/shared_preferences.dart';
// This file is used to manage dark theme preferences using SharedPreferences
// It allows setting and getting the theme status (dark/light mode).
class DarkThemePrefs {
  static const THEME_STATUS = "THEMESTATUS";

  setDarkTheme(bool value) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setBool(THEME_STATUS, value);
  }

  Future<bool> getTheme() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getBool(THEME_STATUS) ?? false;
  }
}
