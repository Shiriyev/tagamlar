import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/demo.dart';
import '../models/localized_text.dart';
import '../models/menu_item.dart';

/// A menu category the owner created (built-in ones live in menu_item.dart).
class CustomCategory {
  final String id;
  final String name;
  const CustomCategory({required this.id, required this.name});

  Map<String, dynamic> toJson() => {'id': id, 'name': name};

  factory CustomCategory.fromJson(Map<String, dynamic> j) =>
      CustomCategory(id: j['id'] as String, name: j['name'] as String);
}

/// The owner's menu: availability, price overrides, and the dishes and
/// categories they add themselves (with photos stored in app storage).
/// Local-only for the demo; with Firebase these sync to the customer app.
/// (Named "Owner…" to avoid clashing with Flutter's own MenuController.)
class OwnerMenuController extends ChangeNotifier {
  static const _key = 'menu_state';

  final Map<String, bool> _available = {};
  final Map<String, double> _price = {};
  final List<MenuItem> _customItems = [];
  final List<CustomCategory> _customCategories = [];
  int _counter = 0;
  Directory? _photoDir;

  /// Demo dishes plus everything the owner added.
  List<MenuItem> get menu => [...myMenu, ..._customItems];

  /// Built-in categories first (in menu order), then the owner's own.
  List<String> get categories {
    final seen = <String>[];
    for (final m in myMenu) {
      if (!seen.contains(m.category)) seen.add(m.category);
    }
    for (final c in _customCategories) {
      if (!seen.contains(c.id)) seen.add(c.id);
    }
    for (final m in _customItems) {
      if (!seen.contains(m.category)) seen.add(m.category);
    }
    return seen;
  }

  List<MenuItem> itemsInCategory(String category) =>
      menu.where((m) => m.category == category).toList();

  bool isAvailable(String itemId) => _available[itemId] ?? true;
  double priceOf(MenuItem item) => _price[item.id] ?? item.price;

  bool isCustomItem(String itemId) => itemId.startsWith('item_');
  bool isCustomCategory(String key) => !isBuiltInCategory(key);

  /// Display label for a category key in the given language.
  String categoryLabel(String key, String lang) {
    if (isBuiltInCategory(key)) return categoryName(key).of(lang);
    for (final c in _customCategories) {
      if (c.id == key) return c.name;
    }
    return key;
  }

  Future<void> load() async {
    try {
      final docs = await getApplicationDocumentsDirectory();
      _photoDir = Directory('${docs.path}/menu_photos');
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw == null) return;
      final data = jsonDecode(raw) as Map<String, dynamic>;
      (data['available'] as Map<String, dynamic>?)
          ?.forEach((k, v) => _available[k] = v as bool);
      (data['price'] as Map<String, dynamic>?)
          ?.forEach((k, v) => _price[k] = (v as num).toDouble());
      _counter = (data['counter'] as num?)?.toInt() ?? 0;
      for (final c in (data['categories'] as List? ?? [])) {
        _customCategories
            .add(CustomCategory.fromJson(c as Map<String, dynamic>));
      }
      for (final i in (data['items'] as List? ?? [])) {
        final j = i as Map<String, dynamic>;
        final photo = j['photo'] as String?;
        _customItems.add(MenuItem(
          id: j['id'] as String,
          name: LocalizedText(j['name'] as String),
          description: LocalizedText(j['ingredients'] as String? ?? ''),
          price: (j['price'] as num).toDouble(),
          emoji: j['emoji'] as String? ?? '🍽️',
          category: j['category'] as String,
          imagePath: photo == null ? null : '${_photoDir!.path}/$photo',
        ));
      }
    } catch (_) {
      // Corrupt or unavailable storage: start with the demo menu rather
      // than leaving the owner stuck.
    } finally {
      notifyListeners();
    }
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

  /// Adds a category the owner named; returns its key.
  Future<String> addCategory(String name) async {
    _counter++;
    final id = 'cat_$_counter';
    _customCategories.add(CustomCategory(id: id, name: name.trim()));
    notifyListeners();
    await _persist();
    return id;
  }

  /// Removes an owner-created category. Its dishes (if any) go with it.
  Future<void> removeCategory(String key) async {
    _customCategories.removeWhere((c) => c.id == key);
    final doomed = _customItems.where((m) => m.category == key).toList();
    for (final m in doomed) {
      await _deletePhoto(m);
    }
    _customItems.removeWhere((m) => m.category == key);
    notifyListeners();
    await _persist();
  }

  /// Adds a dish. [photo] is copied into app storage so it survives even if
  /// the original (camera cache, gallery entry) goes away.
  Future<void> addItem({
    required String category,
    required String name,
    required String ingredients,
    required double price,
    required File photo,
  }) async {
    _counter++;
    final id = 'item_$_counter';
    String? storedName;
    try {
      final dir = _photoDir ??= Directory(
          '${(await getApplicationDocumentsDirectory()).path}/menu_photos');
      if (!await dir.exists()) await dir.create(recursive: true);
      final ext = photo.path.split('.').last.toLowerCase();
      storedName = '$id.${ext.length > 4 ? 'jpg' : ext}';
      await photo.copy('${dir.path}/$storedName');
    } catch (_) {
      // Copy failed — keep the dish, fall back to the emoji placeholder.
      storedName = null;
    }
    _customItems.add(MenuItem(
      id: id,
      name: LocalizedText(name.trim()),
      description: LocalizedText(ingredients.trim()),
      price: price,
      emoji: '🍽️',
      category: category,
      imagePath: storedName == null ? null : '${_photoDir!.path}/$storedName',
    ));
    notifyListeners();
    await _persist();
  }

  Future<void> removeItem(String itemId) async {
    for (final m in _customItems) {
      if (m.id == itemId) {
        await _deletePhoto(m);
        break;
      }
    }
    _customItems.removeWhere((m) => m.id == itemId);
    _available.remove(itemId);
    _price.remove(itemId);
    notifyListeners();
    await _persist();
  }

  Future<void> _deletePhoto(MenuItem item) async {
    final path = item.imagePath;
    if (path == null) return;
    try {
      final f = File(path);
      if (await f.exists()) await f.delete();
    } catch (_) {
      // Best effort — a leftover file is harmless.
    }
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _key,
        jsonEncode({
          'available': _available,
          'price': _price,
          'counter': _counter,
          'categories': _customCategories.map((c) => c.toJson()).toList(),
          'items': _customItems
              .map((m) => {
                    'id': m.id,
                    'name': m.name.tk,
                    'ingredients': m.description.tk,
                    'price': m.price,
                    'emoji': m.emoji,
                    'category': m.category,
                    'photo': m.imagePath?.split('/').last,
                  })
              .toList(),
        }),
      );
    } catch (_) {
      // Saving failed; the in-memory menu still works for this session.
    }
  }
}
