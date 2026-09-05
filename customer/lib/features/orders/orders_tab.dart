import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../state/catalog_controller.dart';
import '../../l10n/app_localizations.dart';
import '../../models/menu_item.dart';
import '../../models/order.dart';
import '../../models/restaurant.dart';
import '../../state/cart_controller.dart';
import '../../state/orders_controller.dart';
import '../../widgets/empty_state.dart';
import '../cart/cart_screen.dart';
import 'order_details_screen.dart';

class OrdersTab extends StatelessWidget {
  const OrdersTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final ctrl = context.watch<OrdersController>();
    final ongoing = ctrl.ongoing;
    final past = ctrl.past;

    return Scaffold(
      appBar: AppBar(title: Text(l.navOrders)),
      body: (ongoing.isEmpty && past.isEmpty)
          ? EmptyState(
              icon: Icons.receipt_long_outlined,
              title: l.noOrders,
              subtitle: l.noOrdersHint,
            )
          : ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                if (ongoing.isNotEmpty) ...[
                  _sectionHeader(context, l.ongoingOrders, highlight: true),
                  for (final o in ongoing) _OrderTile(order: o, ongoing: true),
                ],
                if (past.isNotEmpty) ...[
                  _sectionHeader(context, l.pastOrders),
                  for (final o in past) _OrderTile(order: o, ongoing: false),
                ],
              ],
            ),
    );
  }

  Widget _sectionHeader(BuildContext context, String text,
      {bool highlight = false}) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 6),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: highlight ? scheme.primary : null,
            ),
      ),
    );
  }
}

class _OrderTile extends StatelessWidget {
  final Order order;
  final bool ongoing;
  const _OrderTile({required this.order, required this.ongoing});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListTile(
          leading: Icon(
            ongoing ? Icons.delivery_dining : Icons.receipt_long,
            color: ongoing ? scheme.primary : scheme.outline,
          ),
          title: Text(order.restaurantName,
              style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text(
            '${l.orderNumber(order.id)} · ${_statusLabel(l, order.status)}\n'
            '${formatDateTime(order.createdAt)}',
          ),
          isThreeLine: true,
          trailing: Text(
            l.priceTmt(formatAmount(order.total)),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
                builder: (_) => OrderDetailsScreen(orderId: order.id)),
          ),
        ),
        if (!ongoing)
          Padding(
            padding: const EdgeInsets.only(right: 12, bottom: 6),
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.refresh, size: 18),
                label: Text(l.orderAgain),
                onPressed: () => _orderAgain(context, order),
              ),
            ),
          ),
        const Divider(height: 1),
      ],
    );
  }

  /// Refill this restaurant's cart from the past order and open it.
  void _orderAgain(BuildContext context, Order o) {
    Restaurant? restaurant;
    for (final r in context.read<CatalogController>().restaurants) {
      if (r.id == o.restaurantId) {
        restaurant = r;
        break;
      }
    }
    if (restaurant == null) return;

    final items = <({MenuItem item, int quantity})>[];
    for (final line in o.lines) {
      for (final m in restaurant.menu) {
        if (m.id == line.itemId) {
          items.add((item: m, quantity: line.quantity));
          break;
        }
      }
    }
    if (items.isEmpty) return;

    context.read<CartController>().reorder(restaurant, items);
    Navigator.of(context).push(
      MaterialPageRoute(
          builder: (_) => CartScreen(restaurantId: restaurant!.id)),
    );
  }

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
