import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../state/address_controller.dart';
import '../../state/catalog_controller.dart';
import '../../state/favorites_controller.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/restaurant_card.dart';
import '../restaurant/restaurant_screen.dart';

class FavoritesTab extends StatelessWidget {
  const FavoritesTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final favs = context.watch<FavoritesController>();
    final city = context.watch<AddressController>().city;
    final restaurants = context
        .watch<CatalogController>()
        .restaurants
        .where((r) => favs.isFavorite(r.id) && r.city == city)
        .toList();

    return Scaffold(
      appBar: AppBar(title: Text(l.navFavorites)),
      body: restaurants.isEmpty
          ? EmptyState(
              icon: Icons.favorite_border,
              title: l.favoritesEmpty,
              subtitle: l.favoritesEmptyHint,
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              itemCount: restaurants.length,
              separatorBuilder: (_, _) => const SizedBox(height: 16),
              itemBuilder: (context, i) {
                final r = restaurants[i];
                return RestaurantCard(
                  restaurant: r,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                        builder: (_) => RestaurantScreen(restaurant: r)),
                  ),
                );
              },
            ),
    );
  }
}
