import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/format.dart';
import '../l10n/app_localizations.dart';
import '../models/restaurant.dart';
import '../state/favorites_controller.dart';

class RestaurantCard extends StatelessWidget {
  final Restaurant restaurant;
  final VoidCallback onTap;

  const RestaurantCard({
    super.key,
    required this.restaurant,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final open = restaurant.isOpen;
    final isFavorite = context.watch<FavoritesController>().isFavorite(restaurant.id);

    return Material(
      color: scheme.surfaceContainerHighest.withValues(alpha: 0.35),
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Stack(
              children: [
                Container(
                  height: 120,
                  color: Color(restaurant.color).withValues(alpha: 0.9),
                  alignment: Alignment.center,
                  child: Text(restaurant.emoji,
                      style: const TextStyle(fontSize: 60)),
                ),
                if (!open)
                  Positioned.fill(
                    child: Container(
                      color: Colors.black.withValues(alpha: 0.45),
                      alignment: Alignment.center,
                      child: Text(
                        l.closed,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  top: 6,
                  right: 6,
                  child: Material(
                    color: Colors.black.withValues(alpha: 0.35),
                    shape: const CircleBorder(),
                    child: IconButton(
                      iconSize: 22,
                      visualDensity: VisualDensity.compact,
                      icon: Icon(
                        isFavorite ? Icons.favorite : Icons.favorite_border,
                        color: isFavorite ? Colors.redAccent : Colors.white,
                      ),
                      onPressed: () => context
                          .read<FavoritesController>()
                          .toggle(restaurant.id),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          restaurant.name,
                          style: const TextStyle(
                              fontSize: 17, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const Icon(Icons.star, size: 18, color: Colors.amber),
                      const SizedBox(width: 2),
                      Text(restaurant.rating.toStringAsFixed(1),
                          style:
                              const TextStyle(fontWeight: FontWeight.w600)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(restaurant.cuisine,
                      style: TextStyle(color: scheme.outline)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.schedule, size: 15, color: scheme.outline),
                      const SizedBox(width: 4),
                      Text(l.minutesShort(restaurant.deliveryMinutes),
                          style: TextStyle(color: scheme.outline)),
                      const SizedBox(width: 12),
                      Icon(Icons.delivery_dining,
                          size: 16, color: scheme.outline),
                      const SizedBox(width: 4),
                      Text(
                        restaurant.deliveryFee == 0
                            ? l.free
                            : l.priceTmt(formatAmount(restaurant.deliveryFee)),
                        style: TextStyle(color: scheme.outline),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
