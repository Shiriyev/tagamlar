/// Restaurant-side view of an order and its kitchen workflow:
/// incoming -> (accept) preparing -> ready -> onCourier -> done
///          -> (reject) rejected
enum OrderStatus { incoming, preparing, ready, onCourier, done, rejected }

class OrderLine {
  final String name;
  final int quantity;
  final double price;

  const OrderLine({
    required this.name,
    required this.quantity,
    required this.price,
  });

  double get total => price * quantity;
}

class Order {
  final String id;

  /// Firestore document id, used to update the order.
  final String? docId;
  final String customerName;
  final String address;
  final String phone;
  final String note;
  final List<OrderLine> lines;
  final DateTime createdAt;
  OrderStatus status;

  Order({
    required this.id,
    this.docId,
    required this.customerName,
    required this.address,
    required this.phone,
    required this.note,
    required this.lines,
    required this.createdAt,
    this.status = OrderStatus.incoming,
  });

  double get total => lines.fold(0.0, (sum, l) => sum + l.total);
  int get itemCount => lines.fold(0, (sum, l) => sum + l.quantity);

  bool get isActive =>
      status == OrderStatus.incoming ||
      status == OrderStatus.preparing ||
      status == OrderStatus.ready ||
      status == OrderStatus.onCourier;
}
