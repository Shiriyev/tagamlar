import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../data/demo.dart';
import '../../l10n/app_localizations.dart';
import '../../models/order.dart';
import '../../state/orders_controller.dart';
import 'order_details_screen.dart';

/// The kitchen board: new orders on top, then preparing, ready and history.
class OrdersTab extends StatelessWidget {
  const OrdersTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final ctrl = context.watch<OrdersController>();
    final scheme = Theme.of(context).colorScheme;
    final empty = ctrl.incoming.isEmpty &&
        ctrl.preparing.isEmpty &&
        ctrl.ready.isEmpty &&
        ctrl.history.isEmpty;

    return Scaffold(
      appBar: AppBar(title: Text(myRestaurantName)),
      body: empty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.receipt_long_outlined,
                      size: 56, color: scheme.outlineVariant),
                  const SizedBox(height: 12),
                  Text(l.noOrders,
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(l.noOrdersHint,
                      style: TextStyle(color: scheme.outline)),
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                _section(context, l.sectionNew, ctrl.incoming,
                    highlight: true),
                _section(context, l.sectionPreparing, ctrl.preparing),
                _section(context, l.sectionReady, ctrl.ready),
                _section(context, l.sectionHistory, ctrl.history,
                    muted: true),
              ],
            ),
    );
  }

  Widget _section(BuildContext context, String title, List<Order> orders,
      {bool highlight = false, bool muted = false}) {
    if (orders.isEmpty) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 6),
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: highlight
                      ? scheme.primary
                      : (muted ? scheme.outline : null),
                ),
          ),
        ),
        for (final o in orders) _OrderCard(order: o, muted: muted),
      ],
    );
  }
}

class _OrderCard extends StatelessWidget {
  final Order order;
  final bool muted;
  const _OrderCard({required this.order, required this.muted});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isNew = order.status == OrderStatus.incoming;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      child: Material(
        color: isNew
            ? scheme.primaryContainer.withValues(alpha: 0.45)
            : scheme.surfaceContainerHighest.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
                builder: (_) => OrderDetailsScreen(orderId: order.id)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('${l.orderNumber(order.id)} · ${order.customerName}',
                        style:
                            const TextStyle(fontWeight: FontWeight.bold)),
                    const Spacer(),
                    Text(formatTime(order.createdAt),
                        style: TextStyle(color: scheme.outline)),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  order.lines
                      .map((li) => '${li.quantity}× ${li.name}')
                      .join(', '),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      color: muted ? scheme.outline : scheme.onSurface),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _statusChip(context, l),
                    const Spacer(),
                    Text(
                      l.priceTmt(formatAmount(order.total)),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                if (isNew) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => context
                              .read<OrdersController>()
                              .reject(order.id),
                          child: Text(l.reject),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                              minimumSize: const Size.fromHeight(44)),
                          onPressed: () => context
                              .read<OrdersController>()
                              .accept(order.id),
                          child: Text(l.accept),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _statusChip(BuildContext context, AppLocalizations l) {
    final scheme = Theme.of(context).colorScheme;
    final (label, color) = switch (order.status) {
      OrderStatus.incoming => (l.statusIncoming, scheme.primary),
      OrderStatus.preparing => (l.statusPreparing, Colors.orange.shade800),
      OrderStatus.ready => (l.statusReady, scheme.primary),
      OrderStatus.onCourier => (l.statusOnCourier, Colors.blue.shade700),
      OrderStatus.done => (l.statusDone, scheme.outline),
      OrderStatus.rejected => (l.statusRejected, scheme.error),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
            fontSize: 12.5, fontWeight: FontWeight.w600, color: color),
      ),
    );
  }
}
