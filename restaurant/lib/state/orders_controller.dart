import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../data/demo.dart';
import '../models/order.dart';
import 'menu_controller.dart';
import 'settings_controller.dart';

/// Holds the restaurant's orders and simulates customers placing them so the
/// owner can feel the workflow. Replaced by live Firestore orders later.
class OrdersController extends ChangeNotifier {
  final OwnerMenuController menuCtrl;
  final SettingsController settings;
  final _rng = Random();
  final List<Order> _orders = [];
  Timer? _generator;
  Timer? _firstOrder;
  final Map<String, Timer> _courierTimers = {};
  int _counter = 2400;

  OrdersController({required this.menuCtrl, required this.settings}) {
    // First demo order rings in shortly after launch, then a steady trickle.
    _firstOrder = Timer(const Duration(seconds: 8), _generateOrder);
    _generator = Timer.periodic(
        const Duration(seconds: 50), (_) => _generateOrder());
  }

  /// Active orders, oldest first (kitchen works the queue in order).
  List<Order> get incoming =>
      _orders.where((o) => o.status == OrderStatus.incoming).toList();
  List<Order> get preparing =>
      _orders.where((o) => o.status == OrderStatus.preparing).toList();
  List<Order> get ready => _orders
      .where((o) =>
          o.status == OrderStatus.ready || o.status == OrderStatus.onCourier)
      .toList();

  /// Finished orders (done/rejected), newest first.
  List<Order> get history => _orders
      .where((o) => !o.isActive)
      .toList()
      .reversed
      .toList();

  int get incomingCount => incoming.length;

  Order? byId(String id) {
    for (final o in _orders) {
      if (o.id == id) return o;
    }
    return null;
  }

  void accept(String id) => _setStatus(id, OrderStatus.preparing);
  void reject(String id) => _setStatus(id, OrderStatus.rejected);
  void markReady(String id) => _setStatus(id, OrderStatus.ready);

  void giveToCourier(String id) {
    _setStatus(id, OrderStatus.onCourier);
    // Demo courier delivers a little later and the order completes itself.
    _courierTimers[id]?.cancel();
    _courierTimers[id] = Timer(const Duration(seconds: 25), () {
      _setStatus(id, OrderStatus.done);
      _courierTimers.remove(id);
    });
  }

  void _setStatus(String id, OrderStatus status) {
    final o = byId(id);
    if (o == null) return;
    o.status = status;
    notifyListeners();
  }

  void _generateOrder() {
    // Closed restaurants and busy kitchens (demo cap) get no new orders.
    if (!settings.isOpen) return;
    if (_orders.where((o) => o.isActive).length >= 6) return;

    final available =
        menuCtrl.menu.where((m) => menuCtrl.isAvailable(m.id)).toList();
    if (available.isEmpty) return;

    available.shuffle(_rng);
    final lineCount = 1 + _rng.nextInt(min(3, available.length));
    final lines = <OrderLine>[
      for (final m in available.take(lineCount))
        OrderLine(
          // Demo customers order in Turkmen; real orders carry their own text.
          name: m.name.of('tk'),
          quantity: 1 + _rng.nextInt(2),
          price: menuCtrl.priceOf(m),
        ),
    ];

    _counter++;
    _orders.add(Order(
      id: _counter.toString(),
      customerName: demoCustomers[_rng.nextInt(demoCustomers.length)],
      address: demoAddresses[_rng.nextInt(demoAddresses.length)],
      phone: '+993 6${_rng.nextInt(5) + 1} ${100000 + _rng.nextInt(899999)}',
      note: demoNotes[_rng.nextInt(demoNotes.length)],
      lines: lines,
      createdAt: DateTime.now(),
    ));
    notifyListeners();
  }

  @override
  void dispose() {
    _firstOrder?.cancel();
    _generator?.cancel();
    for (final t in _courierTimers.values) {
      t.cancel();
    }
    super.dispose();
  }
}
