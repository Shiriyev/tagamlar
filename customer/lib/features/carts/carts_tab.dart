import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../l10n/app_localizations.dart';
import '../../state/cart_controller.dart';
import '../../widgets/empty_state.dart';
import '../cart/cart_screen.dart';
import '../restaurant/restaurant_screen.dart';

/// Lists every open cart (one per restaurant). From here the customer can
/// open a cart, keep adding dishes from the same restaurant, or delete it.
class CartsTab extends StatelessWidget {
  const CartsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final carts = context.watch<CartController>().carts;

    return Scaffold(
      appBar: AppBar(title: Text(l.navCarts)),
      body: carts.isEmpty
          ? EmptyState(
              icon: Icons.shopping_cart_outlined,
              title: l.cartsEmpty,
              subtitle: l.cartsEmptyHint,
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: carts.length,
              separatorBuilder: (_, _) => const SizedBox(height: 14),
              itemBuilder: (context, i) {
                final cart = carts[i];
                final r = cart.restaurant;
                return Material(
                  color: scheme.surfaceContainerHighest.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(16),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                          builder: (_) => CartScreen(restaurantId: r.id)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 46,
                                height: 46,
                                decoration: BoxDecoration(
                                  color: Color(r.color).withValues(alpha: 0.9),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                alignment: Alignment.center,
                                child: Text(r.emoji,
                                    style: const TextStyle(fontSize: 24)),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(r.name,
                                        style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold)),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${l.itemsCount(cart.count)} · ${l.priceTmt(formatAmount(cart.subtotal))}',
                                      style:
                                          TextStyle(color: scheme.outline),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline),
                                color: scheme.outline,
                                onPressed: () => context
                                    .read<CartController>()
                                    .removeCart(r.id),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  icon: const Icon(Icons.add, size: 18),
                                  label: Text(l.addMore),
                                  onPressed: () =>
                                      Navigator.of(context).push(
                                    MaterialPageRoute(
                                        builder: (_) =>
                                            RestaurantScreen(restaurant: r)),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: FilledButton(
                                  onPressed: () =>
                                      Navigator.of(context).push(
                                    MaterialPageRoute(
                                        builder: (_) => CartScreen(
                                            restaurantId: r.id)),
                                  ),
                                  child: Text(l.viewCart),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
