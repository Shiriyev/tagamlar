import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/cart_item.dart';
import '../models/order.dart';

/// Keeps placed orders in memory and (for the demo) advances their status
/// automatically so the tracking screen feels alive. This will be replaced by
/// live Firestore updates once the backend is connected.
class OrdersController extends ChangeNotifier {
  final List<Order> _orders = [];
  final Map<String, Timer> _timers = {};
  int _counter = 1000;

  /// Newest first.
  List<Order> get orders => _orders.reversed.toList();

  /// Orders still in progress (not yet delivered), newest first.
  List<Order> get ongoing =>
      orders.where((o) => o.status != OrderStatus.delivered).toList();

  /// Completed orders, newest first.
  List<Order> get past =>
      orders.where((o) => o.status == OrderStatus.delivered).toList();

  Order? byId(String id) {
    for (final o in _orders) {
      if (o.id == id) return o;
    }
    return null;
  }

  Order placeOrder({
    required String lang,
    required String restaurantId,
    required String restaurantName,
    required List<CartItem> cartLines,
    required double deliveryFee,
    required String address,
    required String phone,
    required String note,
  }) {
    _counter++;
    // Snapshot the dish name in the language the order was placed in — an
    // order is a historical record and shouldn't shift if the app language
    // changes later. itemId is kept so "Order again" can rebuild the cart.
    final lines = cartLines
        .map((c) => OrderLine(
              itemId: c.item.id,
              name: c.item.name.of(lang),
              quantity: c.quantity,
              price: c.item.price,
            ))
        .toList();
    final subtotal = cartLines.fold(0.0, (sum, c) => sum + c.lineTotal);

    final order = Order(
      id: _counter.toString(),
      restaurantId: restaurantId,
      restaurantName: restaurantName,
      lines: lines,
      subtotal: subtotal,
      deliveryFee: deliveryFee,
      address: address,
      phone: phone,
      note: note,
      createdAt: DateTime.now(),
    );
    _orders.add(order);
    _simulateProgress(order);
    notifyListeners();
    return order;
  }

  void _simulateProgress(Order order) {
    const sequence = [
      OrderStatus.accepted,
      OrderStatus.preparing,
      OrderStatus.onTheWay,
      OrderStatus.delivered,
    ];
    var i = 0;
    _timers[order.id] = Timer.periodic(const Duration(seconds: 6), (t) {
      order.status = sequence[i];
      i++;
      notifyListeners();
      if (i >= sequence.length) {
        t.cancel();
        _timers.remove(order.id);
      }
    });
  }

  @override
  void dispose() {
    for (final t in _timers.values) {
      t.cancel();
    }
    super.dispose();
  }
}
