import 'package:flutter/material.dart';
import '../repositories/theme_repository.dart';

class ThemeProvider extends ChangeNotifier {
  final ThemeRepository _repository;
  late bool _isDarkMode;

  ThemeProvider(this._repository) {
    _isDarkMode = _repository.isDarkMode();
  }

  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;
  bool get isDarkMode => _isDarkMode;

  void toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    await _repository.saveThemeMode(_isDarkMode);
    notifyListeners();
  }
}
