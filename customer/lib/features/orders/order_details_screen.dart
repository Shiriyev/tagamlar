import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../l10n/app_localizations.dart';
import '../../models/order.dart';
import '../../state/orders_controller.dart';
import 'order_status_screen.dart';

/// Full receipt-style view of one order: what it included, when it was
/// placed, where it goes and what it cost. Ongoing orders also get a
/// "Where is my order?" button that opens the live tracking screen.
class OrderDetailsScreen extends StatelessWidget {
  final String orderId;
  const OrderDetailsScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final order = context.watch<OrdersController>().byId(orderId);

    if (order == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l.orderDetails)),
        body: Center(child: Text(l.noOrders)),
      );
    }

    final ongoing = order.status != OrderStatus.delivered;

    return Scaffold(
      appBar: AppBar(title: Text(l.orderDetails)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            order.restaurantName,
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(l.orderNumber(order.id), style: TextStyle(color: scheme.outline)),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(Icons.schedule, size: 16, color: scheme.outline),
              const SizedBox(width: 6),
              Text(formatDateTime(order.createdAt),
                  style: TextStyle(color: scheme.outline)),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: (ongoing ? scheme.primary : scheme.outline)
                      .withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _statusLabel(l, order.status),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: ongoing ? scheme.primary : scheme.outline,
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 28),
          for (final line in order.lines)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  SizedBox(
                    width: 34,
                    child: Text('${line.quantity}×',
                        style:
                            const TextStyle(fontWeight: FontWeight.w600)),
                  ),
                  Expanded(child: Text(line.name)),
                  Text(l.priceTmt(formatAmount(line.total))),
                ],
              ),
            ),
          const Divider(height: 28),
          _row(l.subtotal, l.priceTmt(formatAmount(order.subtotal))),
          const SizedBox(height: 6),
          _row(
              l.delivery,
              order.deliveryFee == 0
                  ? l.free
                  : l.priceTmt(formatAmount(order.deliveryFee))),
          const SizedBox(height: 6),
          _row(l.total, l.priceTmt(formatAmount(order.total)), bold: true),
          const Divider(height: 28),
          _infoRow(Icons.location_on_outlined, order.address),
          const SizedBox(height: 8),
          _infoRow(Icons.phone_outlined, order.phone),
          if (order.note.isNotEmpty) ...[
            const SizedBox(height: 8),
            _infoRow(Icons.sticky_note_2_outlined, order.note),
          ],
          const SizedBox(height: 8),
          _infoRow(Icons.payments_outlined, l.cashOnDelivery),
        ],
      ),
      bottomNavigationBar: ongoing
          ? SafeArea(
              minimum: const EdgeInsets.all(16),
              child: FilledButton.icon(
                icon: const Icon(Icons.location_searching),
                label: Text(l.whereIsMyOrder),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                      builder: (_) => OrderStatusScreen(orderId: order.id)),
                ),
              ),
            )
          : null,
    );
  }

  Widget _row(String label, String value, {bool bold = false}) {
    final style = TextStyle(
      fontWeight: bold ? FontWeight.bold : FontWeight.normal,
      fontSize: bold ? 17 : 15,
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [Text(label, style: style), Text(value, style: style)],
    );
  }

  Widget _infoRow(IconData icon, String text) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(text)),
        ],
      );

  String _statusLabel(AppLocalizations l, OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return l.statusPending;
      case OrderStatus.accepted:
        return l.statusAccepted;
      case OrderStatus.preparing:
        return l.statusPreparing;
      case OrderStatus.onTheWay:
        return l.statusOnTheWay;
      case OrderStatus.delivered:
        return l.statusDelivered;
      case OrderStatus.rejected:
        return l.statusRejected;
    }
  }
}
