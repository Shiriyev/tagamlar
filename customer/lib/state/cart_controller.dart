import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/sample_data.dart';
import 'catalog_controller.dart';
import '../models/cart_item.dart';
import '../models/menu_item.dart';
import '../models/restaurant.dart';

/// One open (not yet checked out) cart, bound to a single restaurant.
class Cart {
  final Restaurant restaurant;
  final Map<String, CartItem> items = {}; // key = menu item id

  Cart(this.restaurant);

  List<CartItem> get lines => items.values.toList();
  int get count => items.values.fold(0, (sum, c) => sum + c.quantity);
  double get subtotal =>
      items.values.fold(0.0, (sum, c) => sum + c.lineTotal);
  double get deliveryFee => restaurant.deliveryFee;
  double get total => subtotal + deliveryFee;
}

/// Keeps one open cart per restaurant. Carts survive app restarts (persisted
/// as {restaurantId: {itemId: quantity}} in shared_preferences) until they
/// are checked out or deleted.
class CartController extends ChangeNotifier {
  static const _key = 'saved_carts';

  /// Set once the live catalogue exists so restored carts resolve against
  /// real restaurants instead of the offline samples.
  CatalogController? catalog;

  final Map<String, Cart> _carts = {}; // key = restaurant id

  List<Cart> get carts => _carts.values.toList();
  bool get isEmpty => _carts.isEmpty;
  int get cartCount => _carts.length;

  Cart? cartFor(String restaurantId) => _carts[restaurantId];

  int quantityOf(String restaurantId, String menuItemId) =>
      _carts[restaurantId]?.items[menuItemId]?.quantity ?? 0;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return;
    try {
      final data = jsonDecode(raw) as Map<String, dynamic>;
      for (final entry in data.entries) {
        Restaurant? restaurant;
        for (final r in (catalog?.restaurants ?? sampleRestaurants)) {
          if (r.id == entry.key) {
            restaurant = r;
            break;
          }
        }
        if (restaurant == null) continue;
        final cart = Cart(restaurant);
        for (final line in (entry.value as Map<String, dynamic>).entries) {
          for (final m in restaurant.menu) {
            if (m.id == line.key) {
              cart.items[m.id] =
                  CartItem(item: m, quantity: (line.value as num).toInt());
              break;
            }
          }
        }
        if (cart.items.isNotEmpty) _carts[restaurant.id] = cart;
      }
    } catch (_) {
      // Corrupt saved data — start with no carts rather than crash.
    }
    notifyListeners();
  }

  void add(Restaurant r, MenuItem item) {
    final cart = _carts.putIfAbsent(r.id, () => Cart(r));
    final existing = cart.items[item.id];
    if (existing != null) {
      existing.quantity++;
    } else {
      cart.items[item.id] = CartItem(item: item);
    }
    _persist();
    notifyListeners();
  }

  void increment(String restaurantId, String menuItemId) {
    final c = _carts[restaurantId]?.items[menuItemId];
    if (c == null) return;
    c.quantity++;
    _persist();
    notifyListeners();
  }

  void decrement(String restaurantId, String menuItemId) {
    final cart = _carts[restaurantId];
    final c = cart?.items[menuItemId];
    if (cart == null || c == null) return;
    c.quantity--;
    if (c.quantity <= 0) cart.items.remove(menuItemId);
    if (cart.items.isEmpty) _carts.remove(restaurantId);
    _persist();
    notifyListeners();
  }

  void removeCart(String restaurantId) {
    _carts.remove(restaurantId);
    _persist();
    notifyListeners();
  }

  /// Drops carts whose restaurant is outside [cityId] — called when the
  /// customer changes city, since those restaurants can't deliver here.
  void removeWhereCityIsNot(String cityId) {
    final before = _carts.length;
    _carts.removeWhere((_, cart) => cart.restaurant.city != cityId);
    if (_carts.length != before) {
      _persist();
      notifyListeners();
    }
  }

  /// Replace this restaurant's cart with a previous order's items
  /// (used by "Order again").
  void reorder(Restaurant r, List<({MenuItem item, int quantity})> items) {
    final cart = Cart(r);
    for (final line in items) {
      cart.items[line.item.id] =
          CartItem(item: line.item, quantity: line.quantity);
    }
    _carts[r.id] = cart;
    _persist();
    notifyListeners();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    final data = {
      for (final cart in _carts.values)
        cart.restaurant.id: {
          for (final c in cart.items.values) c.item.id: c.quantity,
        },
    };
    await prefs.setString(_key, jsonEncode(data));
  }
}
