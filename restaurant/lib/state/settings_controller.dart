import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// App language + whether the restaurant is currently accepting orders.
class SettingsController extends ChangeNotifier {
  static const _localeKey = 'locale_code';
  static const _openKey = 'is_open';

  Locale? _locale;
  bool _isOpen = true;
  bool _loaded = false;

  Locale? get locale => _locale;
  bool get isOpen => _isOpen;
  bool get loaded => _loaded;
  bool get hasChosenLanguage => _locale != null;

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final code = prefs.getString(_localeKey);
      if (code != null && code.isNotEmpty) _locale = Locale(code);
      _isOpen = prefs.getBool(_openKey) ?? true;
    } catch (_) {
      // Storage unavailable: fall back to defaults rather than leaving the
      // app stuck on the loading gate.
    } finally {
      _loaded = true;
      notifyListeners();
    }
  }

  Future<void> setLocale(Locale locale) async {
    _locale = locale;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_localeKey, locale.languageCode);
  }

  Future<void> setOpen(bool value) async {
    _isOpen = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_openKey, value);
  }
}
