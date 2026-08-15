import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../l10n/app_localizations.dart';
import '../../models/order.dart';
import '../../state/orders_controller.dart';

class OrderStatusScreen extends StatelessWidget {
  final String orderId;
  const OrderStatusScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final order = context.watch<OrdersController>().byId(orderId);

    if (order == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l.orderStatusTitle)),
        body: Center(child: Text(l.noOrders)),
      );
    }

    final steps = <(OrderStatus, String)>[
      (OrderStatus.pending, l.statusPending),
      (OrderStatus.accepted, l.statusAccepted),
      (OrderStatus.preparing, l.statusPreparing),
      (OrderStatus.onTheWay, l.statusOnTheWay),
      (OrderStatus.delivered, l.statusDelivered),
    ];
    final currentIndex = OrderStatus.values.indexOf(order.status);

    return Scaffold(
      appBar: AppBar(title: Text(l.orderStatusTitle)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            l.orderNumber(order.id),
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(order.restaurantName, style: TextStyle(color: scheme.outline)),
          const SizedBox(height: 24),
          for (var i = 0; i < steps.length; i++)
            _StepRow(
              label: steps[i].$2,
              done: i <= currentIndex,
              current: i == currentIndex,
              isLast: i == steps.length - 1,
            ),
          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 8),
          _infoRow(Icons.location_on_outlined, order.address),
          const SizedBox(height: 8),
          _infoRow(Icons.phone_outlined, order.phone),
          if (order.note.isNotEmpty) ...[
            const SizedBox(height: 8),
            _infoRow(Icons.sticky_note_2_outlined, order.note),
          ],
          const SizedBox(height: 8),
          _infoRow(Icons.payments_outlined, l.cashOnDelivery),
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
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: FilledButton(
          onPressed: () =>
              Navigator.of(context).popUntil((route) => route.isFirst),
          child: Text(l.backToHome),
        ),
      ),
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
}

class _StepRow extends StatelessWidget {
  final String label;
  final bool done;
  final bool current;
  final bool isLast;

  const _StepRow({
    required this.label,
    required this.done,
    required this.current,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final activeColor = scheme.primary;
    final inactiveColor = scheme.outlineVariant;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: done ? activeColor : Colors.transparent,
                  border: Border.all(
                    color: done ? activeColor : inactiveColor,
                    width: 2,
                  ),
                ),
                child: done
                    ? const Icon(Icons.check, size: 16, color: Colors.white)
                    : null,
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: done ? activeColor : inactiveColor,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 14),
          Padding(
            padding: const EdgeInsets.only(top: 2, bottom: 20),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: current ? FontWeight.bold : FontWeight.normal,
                color: done ? scheme.onSurface : scheme.outline,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
