import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Tracks the customer's favorite restaurants (by id) and persists them.
class FavoritesController extends ChangeNotifier {
  static const _key = 'favorite_restaurants';

  final Set<String> _ids = {};

  Set<String> get ids => _ids;
  bool get isEmpty => _ids.isEmpty;
  int get count => _ids.length;

  bool isFavorite(String restaurantId) => _ids.contains(restaurantId);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList(_key);
    if (saved != null) _ids.addAll(saved);
    notifyListeners();
  }

  Future<void> toggle(String restaurantId) async {
    if (!_ids.add(restaurantId)) _ids.remove(restaurantId);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, _ids.toList());
  }
}
