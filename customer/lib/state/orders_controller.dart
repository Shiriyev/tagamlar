import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart' hide Order;
import 'package:flutter/foundation.dart';

import '../data/firestore.dart';
import '../models/cart_item.dart';
import '../models/order.dart';

/// The customer's orders. Orders are written to Firestore so the restaurant
/// app sees them instantly, and this listens back for live status changes
/// the kitchen makes (accepted → preparing → on the way → delivered).
class OrdersController extends ChangeNotifier {
  final List<Order> _orders = [];
  StreamSubscription? _sub;
  String? _phone;

  /// Newest first.
  List<Order> get orders => _orders;

  List<Order> get ongoing => _orders
      .where((o) =>
          o.status != OrderStatus.delivered &&
          o.status != OrderStatus.rejected)
      .toList();

  List<Order> get past => _orders
      .where((o) =>
          o.status == OrderStatus.delivered ||
          o.status == OrderStatus.rejected)
      .toList();

  Order? byId(String id) {
    for (final o in _orders) {
      if (o.id == id || o.docId == id) return o;
    }
    return null;
  }

  /// Start listening to this customer's orders (keyed by phone number).
  void watchFor(String? phone) {
    if (phone == _phone) return;
    _phone = phone;
    _sub?.cancel();
    _orders.clear();
    notifyListeners();
    if (phone == null) return;

    _sub = Db.orders
        .where('phone', isEqualTo: phone)
        .snapshots()
        .listen((snap) {
      _orders
        ..clear()
        ..addAll(snap.docs.map((d) => orderFrom(d.id, d.data())));
      _orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      notifyListeners();
    }, onError: (_) {
      // Offline: keep whatever we already have.
    });
  }

  /// Writes the order to Firestore. Returns the created order (or null if
  /// the write failed, e.g. no internet).
  Future<Order?> placeOrder({
    required String lang,
    required String restaurantId,
    required String restaurantName,
    required List<CartItem> cartLines,
    required double deliveryFee,
    required String address,
    required String phone,
    required String note,
    required String customerName,
    required String city,
  }) async {
    // Snapshot dish names in the language the order was placed in — an order
    // is a historical record and shouldn't shift if the language changes.
    final lines = [
      for (final c in cartLines)
        {
          'itemId': c.item.id,
          'name': c.item.name.of(lang),
          'quantity': c.quantity,
          'price': c.item.price,
        },
    ];
    final subtotal =
        cartLines.fold(0.0, (acc, c) => acc + c.item.price * c.quantity);
    final number =
        (DateTime.now().millisecondsSinceEpoch % 100000).toString();

    try {
      final doc = await Db.orders.add({
        'number': number,
        'restaurantId': restaurantId,
        'restaurantName': restaurantName,
        'customerName': customerName,
        'city': city,
        'lines': lines,
        'subtotal': subtotal,
        'deliveryFee': deliveryFee,
        'total': subtotal + deliveryFee,
        'address': address,
        'phone': phone,
        'note': note,
        'status': 'incoming',
        'createdAt': FieldValue.serverTimestamp(),
      });
      return Order(
        id: number,
        docId: doc.id,
        restaurantId: restaurantId,
        restaurantName: restaurantName,
        lines: [
          for (final c in cartLines)
            OrderLine(
              itemId: c.item.id,
              name: c.item.name.of(lang),
              quantity: c.quantity,
              price: c.item.price,
            ),
        ],
        subtotal: subtotal,
        deliveryFee: deliveryFee,
        address: address,
        phone: phone,
        note: note,
        createdAt: DateTime.now(),
      );
    } catch (_) {
      return null;
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
