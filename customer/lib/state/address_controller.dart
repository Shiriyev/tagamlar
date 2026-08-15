import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The customer's city + delivery address, shown in the home header and
/// pre-filled at checkout. Both persisted across launches.
/// The city also scopes which restaurants the customer sees.
class AddressController extends ChangeNotifier {
  static const _addressKey = 'delivery_address';
  static const _cityKey = 'delivery_city';

  String? _address;
  String _city = 'ashgabat';

  String? get address => _address;
  String get city => _city;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_addressKey);
    if (saved != null && saved.trim().isNotEmpty) _address = saved;
    final city = prefs.getString(_cityKey);
    if (city != null && city.isNotEmpty) _city = city;
    notifyListeners();
  }

  Future<void> setAddress(String value) async {
    _address = value.trim();
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_addressKey, _address!);
  }

  Future<void> setCity(String cityId) async {
    if (_city == cityId) return;
    _city = cityId;
    // The old street belongs to the old city — clear it so the customer
    // types a fresh one.
    _address = null;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_cityKey, _city);
    await prefs.remove(_addressKey);
  }
}
