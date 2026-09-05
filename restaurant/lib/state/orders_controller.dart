import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/firestore.dart';
import '../models/order.dart';

/// Live orders for this restaurant, straight from Firestore. Every status
/// change here is written back so the customer's tracking screen updates.
class OrdersController extends ChangeNotifier {
  final List<Order> _orders = [];
  StreamSubscription? _sub;
  bool _live = false;

  bool get isLive => _live;

  /// Oldest first — the kitchen works the queue in order.
  List<Order> get incoming =>
      _sorted(_orders.where((o) => o.status == OrderStatus.incoming));
  List<Order> get preparing =>
      _sorted(_orders.where((o) => o.status == OrderStatus.preparing));
  List<Order> get ready => _sorted(_orders.where((o) =>
      o.status == OrderStatus.ready || o.status == OrderStatus.onCourier));

  /// Finished orders (done/rejected), newest first.
  List<Order> get history {
    final done = _orders.where((o) => !o.isActive).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return done;
  }

  int get incomingCount => incoming.length;

  List<Order> _sorted(Iterable<Order> xs) {
    final list = xs.toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return list;
  }

  Order? byId(String id) {
    for (final o in _orders) {
      if (o.id == id || o.docId == id) return o;
    }
    return null;
  }

  void start() {
    _sub?.cancel();
    _sub = Db.myOrders.snapshots().listen((snap) {
      _orders
        ..clear()
        ..addAll(snap.docs.map((d) => orderFrom(d.id, d.data())));
      _live = true;
      notifyListeners();
    }, onError: (_) {
      _live = false;
      notifyListeners();
    });
  }

  Future<void> accept(String id) => _setStatus(id, OrderStatus.preparing);
  Future<void> reject(String id) => _setStatus(id, OrderStatus.rejected);
  Future<void> markReady(String id) => _setStatus(id, OrderStatus.ready);
  Future<void> giveToCourier(String id) =>
      _setStatus(id, OrderStatus.onCourier);
  Future<void> markDelivered(String id) => _setStatus(id, OrderStatus.done);

  Future<void> _setStatus(String id, OrderStatus status) async {
    final o = byId(id);
    if (o == null) return;
    // Update locally first so the button responds instantly, then persist.
    o.status = status;
    notifyListeners();
    final docId = o.docId;
    if (docId == null) return;
    try {
      await Db.orders.doc(docId).update({'status': statusToDb(status)});
    } catch (_) {
      // Offline: the listener will restore the true value when back online.
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
