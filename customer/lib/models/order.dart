enum OrderStatus { pending, accepted, preparing, onTheWay, delivered, rejected }

class OrderLine {
  final String itemId;
  final String name;
  final int quantity;
  final double price;

  const OrderLine({
    required this.itemId,
    required this.name,
    required this.quantity,
    required this.price,
  });

  double get total => price * quantity;
}

class Order {
  final String id;

  /// Firestore document id (the live order this tracks).
  final String? docId;
  final String restaurantId;
  final String restaurantName;
  final List<OrderLine> lines;
  final double subtotal;
  final double deliveryFee;
  final String address;
  final String phone;
  final String note;
  final DateTime createdAt;
  OrderStatus status;

  Order({
    required this.id,
    this.docId,
    required this.restaurantId,
    required this.restaurantName,
    required this.lines,
    required this.subtotal,
    required this.deliveryFee,
    required this.address,
    required this.phone,
    required this.note,
    required this.createdAt,
    this.status = OrderStatus.pending,
  });

  double get total => subtotal + deliveryFee;
  int get itemCount => lines.fold(0, (sum, l) => sum + l.quantity);
}
