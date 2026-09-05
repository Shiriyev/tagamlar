import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/firestore.dart';
import '../data/sample_data.dart';
import '../models/menu_item.dart';
import '../models/restaurant.dart';

/// Live restaurant catalogue from Firestore.
///
/// Falls back to the built-in sample restaurants while the first snapshot is
/// loading, or if the backend is unreachable (no internet), so the app is
/// never empty.
class CatalogController extends ChangeNotifier {
  final List<Restaurant> _remote = [];
  StreamSubscription? _sub;
  final Map<String, StreamSubscription> _menuSubs = {};
  final Map<String, List<MenuItem>> _menus = {};
  final Map<String, Map<String, dynamic>> _profiles = {};
  bool _hasData = false;
  bool _failed = false;

  /// Remote restaurants once loaded, otherwise the offline sample set.
  List<Restaurant> get restaurants =>
      _hasData ? List.unmodifiable(_remote) : sampleRestaurants;

  bool get isLive => _hasData;
  bool get failed => _failed;

  Restaurant? byId(String id) {
    for (final r in restaurants) {
      if (r.id == id) return r;
    }
    return null;
  }

  void start() {
    _sub?.cancel();
    _sub = Db.restaurants.snapshots().listen(
      (snap) {
        _profiles
          ..clear()
          ..addEntries(snap.docs.map((d) => MapEntry(d.id, d.data())));
        // Drop menu listeners for restaurants that disappeared.
        for (final id in _menuSubs.keys.toList()) {
          if (!_profiles.containsKey(id)) {
            _menuSubs.remove(id)?.cancel();
            _menus.remove(id);
          }
        }
        for (final id in _profiles.keys) {
          _menuSubs.putIfAbsent(
            id,
            () => Db.menuOf(id).snapshots().listen((menuSnap) {
              _menus[id] = [
                for (final d in menuSnap.docs)
                  if ((d.data()['available'] as bool?) ?? true)
                    menuItemFrom(d.id, d.data()),
              ];
              _rebuild();
            }, onError: (_) {}),
          );
        }
        _failed = false;
        _rebuild();
      },
      onError: (_) {
        // Offline or rules blocked: keep showing the sample catalogue.
        _failed = true;
        notifyListeners();
      },
    );
  }

  void _rebuild() {
    _remote
      ..clear()
      ..addAll([
        for (final entry in _profiles.entries)
          restaurantFrom(entry.key, entry.value, _menus[entry.key] ?? []),
      ]);
    _hasData = _remote.isNotEmpty;
    notifyListeners();
  }

  @override
  void dispose() {
    _sub?.cancel();
    for (final s in _menuSubs.values) {
      s.cancel();
    }
    super.dispose();
  }
}
