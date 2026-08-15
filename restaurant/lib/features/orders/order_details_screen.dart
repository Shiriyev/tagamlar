import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../l10n/app_localizations.dart';
import '../../models/order.dart';
import '../../state/orders_controller.dart';

/// One order in full, with the action for its current stage at the bottom:
/// accept/reject -> "order is ready" -> "handed to courier".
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

    return Scaffold(
      appBar: AppBar(title: Text(l.orderNumber(order.id))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              Icon(Icons.schedule, size: 16, color: scheme.outline),
              const SizedBox(width: 6),
              Text(formatDateTime(order.createdAt),
                  style: TextStyle(color: scheme.outline)),
              const Spacer(),
              Text(
                _statusLabel(l, order.status),
                style: TextStyle(
                    fontWeight: FontWeight.bold, color: scheme.primary),
              ),
            ],
          ),
          const Divider(height: 28),
          for (final line in order.lines)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  SizedBox(
                    width: 38,
                    child: Text('${line.quantity}×',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                  Expanded(
                      child: Text(line.name,
                          style: const TextStyle(fontSize: 16))),
                  Text(l.priceTmt(formatAmount(line.total))),
                ],
              ),
            ),
          const Divider(height: 28),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(l.total,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 17)),
              Text(l.priceTmt(formatAmount(order.total)),
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 17)),
            ],
          ),
          const Divider(height: 28),
          _infoRow(context, Icons.person_outline, l.customer,
              order.customerName),
          const SizedBox(height: 10),
          _infoRow(context, Icons.location_on_outlined, l.deliveryAddress,
              order.address),
          const SizedBox(height: 10),
          _infoRow(context, Icons.phone_outlined, l.phone, order.phone),
          if (order.note.isNotEmpty) ...[
            const SizedBox(height: 10),
            _infoRow(
                context, Icons.sticky_note_2_outlined, l.note, order.note),
          ],
        ],
      ),
      bottomNavigationBar: _actionBar(context, l, order),
    );
  }

  Widget? _actionBar(BuildContext context, AppLocalizations l, Order order) {
    final ctrl = context.read<OrdersController>();
    Widget? child;
    switch (order.status) {
      case OrderStatus.incoming:
        child = Row(
          children: [
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(50)),
                onPressed: () {
                  ctrl.reject(order.id);
                  Navigator.of(context).pop();
                },
                child: Text(l.reject),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                onPressed: () => ctrl.accept(order.id),
                child: Text(l.accept),
              ),
            ),
          ],
        );
      case OrderStatus.preparing:
        child = FilledButton.icon(
          icon: const Icon(Icons.check),
          label: Text(l.markReady),
          onPressed: () => ctrl.markReady(order.id),
        );
      case OrderStatus.ready:
        child = FilledButton.icon(
          icon: const Icon(Icons.delivery_dining),
          label: Text(l.giveToCourier),
          onPressed: () => ctrl.giveToCourier(order.id),
        );
      case OrderStatus.onCourier:
      case OrderStatus.done:
      case OrderStatus.rejected:
        child = null;
    }
    if (child == null) return null;
    return SafeArea(
        minimum: const EdgeInsets.all(16), child: child);
  }

  Widget _infoRow(BuildContext context, IconData icon, String label,
      String value) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: scheme.outline),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: TextStyle(fontSize: 12, color: scheme.outline)),
              Text(value, style: const TextStyle(fontSize: 15)),
            ],
          ),
        ),
      ],
    );
  }

  String _statusLabel(AppLocalizations l, OrderStatus status) =>
      switch (status) {
        OrderStatus.incoming => l.statusIncoming,
        OrderStatus.preparing => l.statusPreparing,
        OrderStatus.ready => l.statusReady,
        OrderStatus.onCourier => l.statusOnCourier,
        OrderStatus.done => l.statusDone,
        OrderStatus.rejected => l.statusRejected,
      };
}
