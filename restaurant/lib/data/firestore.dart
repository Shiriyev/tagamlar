import 'package:cloud_firestore/cloud_firestore.dart' hide Order;

import '../models/order.dart';

/// This restaurant's identity in the shared database. One device runs one
/// restaurant; with real accounts this becomes the owner's restaurant id.
const myRestaurantId = 'r1';

/// Shared Firestore layout (the customer app reads the same shapes):
///
///   restaurants/{id}                  - profile + isOpen
///   restaurants/{id}/menu/{itemId}    - dishes, prices, availability
///   orders/{orderId}                  - one document per placed order
class Db {
  static FirebaseFirestore get _db => FirebaseFirestore.instance;

  static DocumentReference<Map<String, dynamic>> get me =>
      _db.collection('restaurants').doc(myRestaurantId);

  static CollectionReference<Map<String, dynamic>> get myMenuCol =>
      me.collection('menu');

  static CollectionReference<Map<String, dynamic>> get orders =>
      _db.collection('orders');

  /// Orders addressed to this restaurant.
  static Query<Map<String, dynamic>> get myOrders =>
      orders.where('restaurantId', isEqualTo: myRestaurantId);
}

String statusToDb(OrderStatus s) => switch (s) {
      OrderStatus.incoming => 'incoming',
      OrderStatus.preparing => 'preparing',
      OrderStatus.ready => 'ready',
      OrderStatus.onCourier => 'onCourier',
      OrderStatus.done => 'done',
      OrderStatus.rejected => 'rejected',
    };

OrderStatus statusFromDb(String? raw) => switch (raw) {
      'preparing' => OrderStatus.preparing,
      'ready' => OrderStatus.ready,
      'onCourier' => OrderStatus.onCourier,
      'done' => OrderStatus.done,
      'rejected' => OrderStatus.rejected,
      _ => OrderStatus.incoming,
    };

Order orderFrom(String docId, Map<String, dynamic> d) => Order(
      id: (d['number'] as String?) ?? docId,
      docId: docId,
      customerName: (d['customerName'] as String?) ?? '',
      address: (d['address'] as String?) ?? '',
      phone: (d['phone'] as String?) ?? '',
      note: (d['note'] as String?) ?? '',
      lines: [
        for (final l in (d['lines'] as List? ?? []))
          OrderLine(
            name: (l['name'] as String?) ?? '',
            quantity: (l['quantity'] as num?)?.toInt() ?? 1,
            price: (l['price'] as num?)?.toDouble() ?? 0,
          ),
      ],
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      status: statusFromDb(d['status'] as String?),
    );
