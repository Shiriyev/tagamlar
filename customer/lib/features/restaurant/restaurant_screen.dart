import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/format.dart';
import '../../l10n/app_localizations.dart';
import '../../models/localized_text.dart';
import '../../models/menu_item.dart';
import '../../models/restaurant.dart';
import '../../state/cart_controller.dart';
import '../../widgets/menu_item_tile.dart';
import '../cart/cart_screen.dart';

class RestaurantScreen extends StatelessWidget {
  final Restaurant restaurant;
  const RestaurantScreen({super.key, required this.restaurant});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = context.lang;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(restaurant.name)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          Container(
            height: 150,
            color: Color(restaurant.color).withValues(alpha: 0.9),
            alignment: Alignment.center,
            child: Text(restaurant.emoji, style: const TextStyle(fontSize: 84)),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(restaurant.name,
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(restaurant.cuisine,
                    style: TextStyle(color: scheme.outline)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.star, size: 18, color: Colors.amber),
                    const SizedBox(width: 4),
                    Text(restaurant.rating.toStringAsFixed(1),
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(width: 16),
                    Icon(Icons.schedule, size: 16, color: scheme.outline),
                    const SizedBox(width: 4),
                    Text(l.minutesShort(restaurant.deliveryMinutes)),
                    const SizedBox(width: 16),
                    Icon(Icons.delivery_dining, size: 18, color: scheme.outline),
                    const SizedBox(width: 4),
                    Text(restaurant.deliveryFee == 0
                        ? l.free
                        : l.priceTmt(formatAmount(restaurant.deliveryFee))),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${l.minOrder}: ${l.priceTmt(formatAmount(restaurant.minOrder))}',
                  style: TextStyle(color: scheme.outline, fontSize: 13),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          for (final category in restaurant.categories) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 4),
              child: Text(
                categoryName(category).of(lang),
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            for (final item in restaurant.itemsInCategory(category))
              MenuItemTile(restaurant: restaurant, item: item),
          ],
        ],
      ),
      bottomNavigationBar: _CartBottomBar(restaurant: restaurant),
    );
  }
}

class _CartBottomBar extends StatelessWidget {
  final Restaurant restaurant;
  const _CartBottomBar({required this.restaurant});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cart = context.watch<CartController>().cartFor(restaurant.id);
    if (cart == null || cart.items.isEmpty) return const SizedBox.shrink();

    return SafeArea(
      minimum: const EdgeInsets.all(12),
      child: FilledButton(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(
              builder: (_) => CartScreen(restaurantId: restaurant.id)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('${l.viewCart} · ${l.itemsCount(cart.count)}'),
            Text(l.priceTmt(formatAmount(cart.subtotal))),
          ],
        ),
      ),
    );
  }
}
