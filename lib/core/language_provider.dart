import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageProvider extends ChangeNotifier {
  static const _key = 'app_locale';
  Locale _locale = const Locale('en');

  Locale get locale => _locale;
  bool get isNepali => _locale.languageCode == 'ne';

  LanguageProvider() {
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_key) ?? 'en';
    _locale = Locale(code);
    notifyListeners();
  }

  Future<void> setEnglish() async {
    _locale = const Locale('en');
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, 'en');
    notifyListeners();
  }

  Future<void> setNepali() async {
    _locale = const Locale('ne');
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, 'ne');
    notifyListeners();
  }

  Future<void> toggle() async {
    if (isNepali) {
      await setEnglish();
    } else {
      await setNepali();
    }
  }
}