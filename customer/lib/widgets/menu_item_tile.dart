import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/format.dart';
import '../l10n/app_localizations.dart';
import '../models/localized_text.dart';
import '../models/menu_item.dart';
import '../models/restaurant.dart';
import '../state/cart_controller.dart';
import 'quantity_stepper.dart';

class MenuItemTile extends StatelessWidget {
  final Restaurant restaurant;
  final MenuItem item;

  const MenuItemTile({
    super.key,
    required this.restaurant,
    required this.item,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = context.lang;
    final scheme = Theme.of(context).colorScheme;
    final cart = context.watch<CartController>();
    final qty = cart.quantityOf(restaurant.id, item.id);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            clipBehavior: Clip.antiAlias,
            child: _thumb(item),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name.of(lang),
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(
                  item.description.of(lang),
                  style: TextStyle(color: scheme.outline, fontSize: 13),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Text(
                  l.priceTmt(formatAmount(item.price)),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          qty > 0
              ? QuantityStepper(
                  quantity: qty,
                  onAdd: () =>
                      context.read<CartController>().add(restaurant, item),
                  onRemove: () => context
                      .read<CartController>()
                      .decrement(restaurant.id, item.id),
                )
              : OutlinedButton(
                  onPressed: restaurant.isOpen
                      ? () =>
                          context.read<CartController>().add(restaurant, item)
                      : null,
                  child: Text(l.add),
                ),
        ],
      ),
    );
  }

  /// Photo the restaurant uploaded (stored as a data URI), else the emoji.
  Widget _thumb(MenuItem item) {
    final photo = item.photoUrl;
    if (photo != null && photo.startsWith('data:image')) {
      try {
        return Image.memory(
          base64Decode(photo.split(',').last),
          fit: BoxFit.cover,
          width: 56,
          height: 56,
          errorBuilder: (_, _, _) =>
              Text(item.emoji, style: const TextStyle(fontSize: 30)),
        );
      } catch (_) {
        // Corrupt image data — fall through to the emoji.
      }
    }
    return Text(item.emoji, style: const TextStyle(fontSize: 30));
  }
}
