import 'package:shared_preferences/shared_preferences.dart';

class ThemeRepository {
  static const String _themeModeKey = 'theme_mode';

  final SharedPreferences _prefs;

  ThemeRepository(this._prefs);

  Future<void> saveThemeMode(bool isDarkMode) async {
    await _prefs.setBool(_themeModeKey, isDarkMode);
  }

  bool isDarkMode() {
    return _prefs.getBool(_themeModeKey) ?? false;
  }
}
