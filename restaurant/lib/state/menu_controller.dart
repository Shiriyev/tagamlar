import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/demo.dart';
import '../models/menu_item.dart';

/// The owner's menu controls: per-dish availability and price overrides.
/// Local-only for the demo; with Firebase these sync to the customer app.
/// (Named "Owner…" to avoid clashing with Flutter's own MenuController.)
class OwnerMenuController extends ChangeNotifier {
  static const _key = 'menu_state';

  final Map<String, bool> _available = {};
  final Map<String, double> _price = {};

  List<MenuItem> get menu => myMenu;

  /// Distinct categories in menu order.
  List<String> get categories {
    final seen = <String>[];
    for (final m in myMenu) {
      if (!seen.contains(m.category)) seen.add(m.category);
    }
    return seen;
  }

  List<MenuItem> itemsInCategory(String category) =>
      myMenu.where((m) => m.category == category).toList();

  bool isAvailable(String itemId) => _available[itemId] ?? true;
  double priceOf(MenuItem item) => _price[item.id] ?? item.price;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return;
    try {
      final data = jsonDecode(raw) as Map<String, dynamic>;
      (data['available'] as Map<String, dynamic>?)
          ?.forEach((k, v) => _available[k] = v as bool);
      (data['price'] as Map<String, dynamic>?)
          ?.forEach((k, v) => _price[k] = (v as num).toDouble());
    } catch (_) {}
    notifyListeners();
  }

  Future<void> setAvailable(String itemId, bool value) async {
    _available[itemId] = value;
    notifyListeners();
    await _persist();
  }

  Future<void> setPrice(String itemId, double value) async {
    _price[itemId] = value;
    notifyListeners();
    await _persist();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _key, jsonEncode({'available': _available, 'price': _price}));
  }
}
