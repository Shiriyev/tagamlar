import 'package:cloud_firestore/cloud_firestore.dart' hide Order;

import '../models/localized_text.dart';
import '../models/menu_item.dart';
import '../models/order.dart';
import '../models/restaurant.dart';

/// Shared Firestore layout (the restaurant app writes the same shapes):
///
///   restaurants/{id}                  - profile + isOpen
///   restaurants/{id}/menu/{itemId}    - dishes, prices, availability
///   orders/{orderId}                  - one document per placed order
///
/// Localized fields are stored as maps: {tk: "...", ru: "...", ...}.
class Db {
  static FirebaseFirestore get _db => FirebaseFirestore.instance;

  static CollectionReference<Map<String, dynamic>> get restaurants =>
      _db.collection('restaurants');

  static CollectionReference<Map<String, dynamic>> get orders =>
      _db.collection('orders');

  static CollectionReference<Map<String, dynamic>> menuOf(String restaurantId) =>
      restaurants.doc(restaurantId).collection('menu');
}

/// Reads a localized field that may be a map or a plain string (owner-typed
/// text is stored once and shown in every language).
LocalizedText localizedFrom(dynamic value) {
  if (value is Map) {
    return LocalizedText(
      (value['tk'] ?? value['en'] ?? '') as String,
      ru: value['ru'] as String?,
      en: value['en'] as String?,
      tr: value['tr'] as String?,
    );
  }
  return LocalizedText((value ?? '') as String);
}

Map<String, dynamic> localizedTo(LocalizedText t) => {
      'tk': t.tk,
      if (t.ru != null) 'ru': t.ru,
      if (t.en != null) 'en': t.en,
      if (t.tr != null) 'tr': t.tr,
    };

MenuItem menuItemFrom(String id, Map<String, dynamic> d) => MenuItem(
      id: id,
      name: localizedFrom(d['name']),
      description: localizedFrom(d['ingredients']),
      price: (d['price'] as num?)?.toDouble() ?? 0,
      emoji: (d['emoji'] as String?) ?? '🍽️',
      category: (d['category'] as String?) ?? 'main',
      categoryLabel: d['categoryLabel'] as String?,
      photoUrl: d['photoUrl'] as String?,
    );

Restaurant restaurantFrom(
  String id,
  Map<String, dynamic> d,
  List<MenuItem> menu,
) =>
    Restaurant(
      id: id,
      name: (d['name'] as String?) ?? '',
      cuisine: (d['cuisine'] as String?) ?? '',
      cuisineType: (d['cuisineType'] as String?) ?? 'national',
      city: (d['city'] as String?) ?? 'ashgabat',
      emoji: (d['emoji'] as String?) ?? '🍽️',
      color: (d['color'] as num?)?.toInt() ?? 0xFFE8442B,
      rating: (d['rating'] as num?)?.toDouble() ?? 0,
      deliveryMinutes: (d['deliveryMinutes'] as num?)?.toInt() ?? 30,
      deliveryFee: (d['deliveryFee'] as num?)?.toDouble() ?? 0,
      minOrder: (d['minOrder'] as num?)?.toDouble() ?? 0,
      isOpen: (d['isOpen'] as bool?) ?? true,
      menu: menu,
    );

/// Restaurant-side status values, mirrored into the customer's tracker.
OrderStatus orderStatusFrom(String? raw) => switch (raw) {
      'preparing' => OrderStatus.preparing,
      'ready' => OrderStatus.preparing,
      'onCourier' => OrderStatus.onTheWay,
      'done' => OrderStatus.delivered,
      'rejected' => OrderStatus.rejected,
      'accepted' => OrderStatus.accepted,
      _ => OrderStatus.pending,
    };

Order orderFrom(String id, Map<String, dynamic> d) => Order(
      id: (d['number'] as String?) ?? id,
      docId: id,
      restaurantId: (d['restaurantId'] as String?) ?? '',
      restaurantName: (d['restaurantName'] as String?) ?? '',
      lines: [
        for (final l in (d['lines'] as List? ?? []))
          OrderLine(
            itemId: (l['itemId'] as String?) ?? '',
            name: (l['name'] as String?) ?? '',
            quantity: (l['quantity'] as num?)?.toInt() ?? 1,
            price: (l['price'] as num?)?.toDouble() ?? 0,
          ),
      ],
      subtotal: (d['subtotal'] as num?)?.toDouble() ?? 0,
      deliveryFee: (d['deliveryFee'] as num?)?.toDouble() ?? 0,
      address: (d['address'] as String?) ?? '',
      phone: (d['phone'] as String?) ?? '',
      note: (d['note'] as String?) ?? '',
      createdAt:
          (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      status: orderStatusFrom(d['status'] as String?),
    );
