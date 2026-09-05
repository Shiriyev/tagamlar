import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart' hide Order;
import 'package:flutter/foundation.dart';

import '../data/demo.dart';
import '../data/firestore.dart';
import '../models/localized_text.dart';
import '../models/menu_item.dart';

/// A menu category the owner created (built-in ones live in menu_item.dart).
class CustomCategory {
  final String id;
  final String name;
  const CustomCategory({required this.id, required this.name});
}

/// The owner's menu, stored in Firestore so the customer app shows exactly
/// what the restaurant publishes: dishes, prices, availability and photos.
/// (Named "Owner…" to avoid clashing with Flutter's own MenuController.)
class OwnerMenuController extends ChangeNotifier {
  final List<MenuItem> _items = [];
  final Map<String, bool> _available = {};
  final List<CustomCategory> _customCategories = [];
  StreamSubscription? _sub;
  bool _live = false;

  bool get isLive => _live;

  List<MenuItem> get menu => List.unmodifiable(_items);

  /// Built-in categories first (in menu order), then the owner's own.
  List<String> get categories {
    final seen = <String>[];
    for (final key in categoryNames.keys) {
      if (_items.any((m) => m.category == key)) seen.add(key);
    }
    for (final c in _customCategories) {
      if (!seen.contains(c.id)) seen.add(c.id);
    }
    for (final m in _items) {
      if (!seen.contains(m.category)) seen.add(m.category);
    }
    return seen;
  }

  List<MenuItem> itemsInCategory(String category) =>
      _items.where((m) => m.category == category).toList();

  bool isAvailable(String itemId) => _available[itemId] ?? true;
  double priceOf(MenuItem item) => item.price;

  /// Everything is editable now — dishes all live in the database.
  bool isCustomItem(String itemId) => true;
  bool isCustomCategory(String key) => !isBuiltInCategory(key);

  /// Display label for a category key in the given language.
  String categoryLabel(String key, String lang) {
    if (isBuiltInCategory(key)) return categoryName(key).of(lang);
    for (final c in _customCategories) {
      if (c.id == key) return c.name;
    }
    // Fall back to a label carried on one of its dishes.
    for (final m in _items) {
      if (m.category == key && m.categoryLabel != null) return m.categoryLabel!;
    }
    return key;
  }

  void start() {
    _sub?.cancel();
    _sub = Db.myMenuCol.snapshots().listen((snap) {
      _items.clear();
      _available.clear();
      for (final d in snap.docs) {
        final data = d.data();
        _items.add(MenuItem(
          id: d.id,
          name: LocalizedText((data['name'] ?? '') as String),
          description: LocalizedText((data['ingredients'] ?? '') as String),
          price: (data['price'] as num?)?.toDouble() ?? 0,
          emoji: (data['emoji'] as String?) ?? '🍽️',
          category: (data['category'] as String?) ?? 'main',
          categoryLabel: data['categoryLabel'] as String?,
          photoUrl: data['photoUrl'] as String?,
        ));
        _available[d.id] = (data['available'] as bool?) ?? true;
      }
      // Remember owner-made categories that still have dishes.
      _customCategories
        ..clear()
        ..addAll({
          for (final m in _items)
            if (!isBuiltInCategory(m.category) && m.categoryLabel != null)
              m.category: m.categoryLabel!,
        }.entries.map((e) => CustomCategory(id: e.key, name: e.value)));
      _live = true;
      notifyListeners();
    }, onError: (_) {
      _live = false;
      notifyListeners();
    });
  }

  /// Seeds the demo menu the first time this restaurant runs, so the
  /// customer app has something to show immediately.
  Future<void> seedIfEmpty() async {
    try {
      final existing = await Db.myMenuCol.limit(1).get();
      if (existing.docs.isNotEmpty) return;
      final batch = Db.me.firestore.batch();
      batch.set(Db.me, {
        'name': myRestaurantName,
        'cuisine': 'Milli tagamlar',
        'cuisineType': 'national',
        'city': 'ashgabat',
        'emoji': '🍚',
        'color': 0xFFE8442B,
        'rating': 4.8,
        'deliveryMinutes': 35,
        'deliveryFee': 0,
        'minOrder': 30,
        'isOpen': true,
      }, SetOptions(merge: true));
      for (final m in myMenu) {
        batch.set(Db.myMenuCol.doc(m.id), {
          'name': m.name.tk,
          'ingredients': m.description.tk,
          'price': m.price,
          'emoji': m.emoji,
          'category': m.category,
          'available': true,
        });
      }
      await batch.commit();
    } catch (_) {
      // Offline or blocked — the listener will show whatever is there.
    }
  }

  Future<void> setAvailable(String itemId, bool value) async {
    _available[itemId] = value;
    notifyListeners();
    try {
      await Db.myMenuCol.doc(itemId).update({'available': value});
    } catch (_) {}
  }

  Future<void> setPrice(String itemId, double value) async {
    try {
      await Db.myMenuCol.doc(itemId).update({'price': value});
    } catch (_) {}
  }

  Future<void> setOpen(bool value) async {
    try {
      await Db.me.set({'isOpen': value}, SetOptions(merge: true));
    } catch (_) {}
  }

  /// Adds a category the owner named; returns its key. The label travels
  /// with each dish so the customer app can show it too.
  Future<String> addCategory(String name) async {
    final id = 'cat_${DateTime.now().millisecondsSinceEpoch}';
    _customCategories.add(CustomCategory(id: id, name: name.trim()));
    notifyListeners();
    return id;
  }

  Future<void> removeCategory(String key) async {
    _customCategories.removeWhere((c) => c.id == key);
    notifyListeners();
    try {
      final batch = Db.me.firestore.batch();
      for (final m in _items.where((m) => m.category == key)) {
        batch.delete(Db.myMenuCol.doc(m.id));
      }
      await batch.commit();
    } catch (_) {}
  }

  /// Adds a dish. The photo is shrunk and stored inline with the dish so it
  /// reaches customers without paid file storage.
  Future<void> addItem({
    required String category,
    required String categoryLabel,
    required String name,
    required String ingredients,
    required double price,
    required File photo,
  }) async {
    String? dataUri;
    try {
      final bytes = await photo.readAsBytes();
      dataUri = 'data:image/jpeg;base64,${base64Encode(bytes)}';
    } catch (_) {
      dataUri = null;
    }
    try {
      await Db.myMenuCol.add({
        'name': name.trim(),
        'ingredients': ingredients.trim(),
        'price': price,
        'emoji': '🍽️',
        'category': category,
        if (!isBuiltInCategory(category)) 'categoryLabel': categoryLabel,
        'available': true,
        'photoUrl': ?dataUri,
      });
    } catch (_) {
      // Offline: nothing saved. The form already returned, so the owner
      // simply won't see the dish until they retry with a connection.
    }
  }

  Future<void> removeItem(String itemId) async {
    try {
      await Db.myMenuCol.doc(itemId).delete();
    } catch (_) {}
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
