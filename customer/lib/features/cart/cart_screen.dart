import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../l10n/app_localizations.dart';
import '../../models/localized_text.dart';
import '../../state/cart_controller.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/quantity_stepper.dart';
import '../checkout/checkout_screen.dart';

class CartScreen extends StatelessWidget {
  final String restaurantId;
  const CartScreen({super.key, required this.restaurantId});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = context.lang;
    final scheme = Theme.of(context).colorScheme;
    final cart = context.watch<CartController>().cartFor(restaurantId);

    return Scaffold(
      appBar: AppBar(
        title: Text(l.cart),
        actions: [
          if (cart != null)
            TextButton(
              onPressed: () =>
                  context.read<CartController>().removeCart(restaurantId),
              child: Text(l.clearCart),
            ),
        ],
      ),
      body: cart == null
          ? EmptyState(
              icon: Icons.shopping_cart_outlined,
              title: l.cartEmpty,
              subtitle: l.cartEmptyHint,
            )
          : Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Icon(Icons.storefront,
                                size: 18, color: scheme.outline),
                            const SizedBox(width: 6),
                            Text(cart.restaurant.name,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                      for (final line in cart.lines)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            children: [
                              Text(line.item.emoji,
                                  style: const TextStyle(fontSize: 28)),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(line.item.name.of(lang),
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w600)),
                                    Text(
                                      l.priceTmt(formatAmount(line.item.price)),
                                      style: TextStyle(
                                          color: scheme.outline, fontSize: 13),
                                    ),
                                  ],
                                ),
                              ),
                              QuantityStepper(
                                quantity: line.quantity,
                                onAdd: () => context
                                    .read<CartController>()
                                    .increment(restaurantId, line.item.id),
                                onRemove: () => context
                                    .read<CartController>()
                                    .decrement(restaurantId, line.item.id),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                _SummaryAndCheckout(restaurantId: restaurantId),
              ],
            ),
    );
  }
}

class _SummaryAndCheckout extends StatelessWidget {
  final String restaurantId;
  const _SummaryAndCheckout({required this.restaurantId});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cart = context.watch<CartController>().cartFor(restaurantId);
    if (cart == null) return const SizedBox.shrink();

    return SafeArea(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _row(l.subtotal, l.priceTmt(formatAmount(cart.subtotal))),
            const SizedBox(height: 6),
            _row(
              l.delivery,
              cart.deliveryFee == 0
                  ? l.free
                  : l.priceTmt(formatAmount(cart.deliveryFee)),
            ),
            const Divider(height: 20),
            _row(l.total, l.priceTmt(formatAmount(cart.total)), bold: true),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                    builder: (_) =>
                        CheckoutScreen(restaurantId: restaurantId)),
              ),
              child: Text(l.checkout),
            ),
          ],
        ),
      ),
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
}
