import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/locate.dart';
import '../../l10n/app_localizations.dart';
import '../../models/city.dart';
import '../../models/localized_text.dart';
import '../../models/restaurant.dart';
import '../../state/address_controller.dart';
import '../../state/catalog_controller.dart';
import '../../state/cart_controller.dart';
import '../../widgets/address_input_dialog.dart';
import '../../widgets/restaurant_card.dart';
import '../restaurant/restaurant_screen.dart';

enum _Sort { recommended, topRated, fastest }

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  String _query = '';
  String? _cuisine; // null = all cuisines
  bool _openNow = false;
  _Sort _sort = _Sort.recommended;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = context.lang;
    final scheme = Theme.of(context).colorScheme;
    final q = _query.trim().toLowerCase();

    // Match the start of any word in the name or cuisine (not letters buried
    // mid-word) so results line up with what the user typed.
    bool hasWordStarting(String text) =>
        text.toLowerCase().split(RegExp(r'[\s·]+')).any((w) => w.startsWith(q));

    final addr = context.watch<AddressController>();
    final filtered = context.watch<CatalogController>().restaurants.where((r) {
      if (r.city != addr.city) return false;
      if (q.isNotEmpty &&
          !hasWordStarting(r.name) &&
          !hasWordStarting(r.cuisine)) {
        return false;
      }
      if (_cuisine != null && r.cuisineType != _cuisine) return false;
      if (_openNow && !r.isOpen) return false;
      return true;
    }).toList();

    // Open restaurants first; apply the chosen sort within each group.
    final open = filtered.where((r) => r.isOpen).toList();
    final closed = filtered.where((r) => !r.isOpen).toList();
    void applySort(List<Restaurant> xs) {
      switch (_sort) {
        case _Sort.topRated:
          xs.sort((a, b) => b.rating.compareTo(a.rating));
        case _Sort.fastest:
          xs.sort((a, b) => a.deliveryMinutes.compareTo(b.deliveryMinutes));
        case _Sort.recommended:
          break; // keep original order
      }
    }

    applySort(open);
    applySort(closed);
    final restaurants = [...open, ...closed];

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.deliverTo,
                style: TextStyle(fontSize: 12, color: scheme.outline)),
            InkWell(
              onTap: _pickAddress,
              borderRadius: BorderRadius.circular(8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.location_on, size: 18, color: scheme.primary),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      addr.address == null
                          ? cityById(addr.city).name.of(lang)
                          : '${cityById(addr.city).name.of(lang)}, ${addr.address}',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 15),
                    ),
                  ),
                  const Icon(Icons.keyboard_arrow_down, size: 20),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: l.searchHint,
                prefixIcon: const Icon(Icons.search),
              ),
            ),
          ),
          SizedBox(
            height: 38,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                _cuisineChip(null, l.filterAll),
                for (final key in cuisineCategoryKeys)
                  _cuisineChip(key, cuisineTypeName(key).of(lang)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 2, 8, 2),
            child: Row(
              children: [
                FilterChip(
                  label: Text(l.openNow),
                  selected: _openNow,
                  onSelected: (v) => setState(() => _openNow = v),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: () => _pickSort(l),
                  icon: const Icon(Icons.swap_vert, size: 20),
                  label: Text(_sortName(_sort, l)),
                ),
              ],
            ),
          ),
          Expanded(
            child: restaurants.isEmpty
                ? Center(
                    child: Text(l.noResults,
                        style: TextStyle(color: scheme.outline)),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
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
          ),
        ],
      ),
    );
  }

  Future<void> _pickAddress() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final addressCtrl = context.read<AddressController>();

    final cartCtrl = context.read<CartController>();
    final manual = await showModalBottomSheet<bool>(
      context: context,
      builder: (ctx) => _AddressSheet(
        onLocated: (address, cityId) async {
          if (cityId != null) {
            await addressCtrl.setCity(cityId);
            cartCtrl.removeWhereCityIsNot(cityId);
          }
          await addressCtrl.setAddress(address);
        },
        onError: (error) => messenger.showSnackBar(SnackBar(
          content: Text(error == LocateError.denied
              ? l.locationDenied
              : l.locationFailed),
        )),
      ),
    );
    if (manual == true && mounted) await _chooseCityThenType();
  }

  /// Manual flow: pick one of the supported cities, then type the street.
  Future<void> _chooseCityThenType() async {
    final l = AppLocalizations.of(context);
    final lang = context.lang;
    final addressCtrl = context.read<AddressController>();

    final cityId = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  l.chooseCity,
                  style: Theme.of(ctx)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final c in cities)
                    ListTile(
                      leading: const Icon(Icons.location_city),
                      title: Text(c.name.of(lang)),
                      trailing: addressCtrl.city == c.id
                          ? Icon(Icons.check_circle,
                              color: Theme.of(ctx).colorScheme.primary)
                          : null,
                      onTap: () => Navigator.of(ctx).pop(c.id),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (cityId == null || !mounted) return;
    final cartCtrl = context.read<CartController>();
    await addressCtrl.setCity(cityId);
    cartCtrl.removeWhereCityIsNot(cityId);
    if (!mounted) return;

    final street = await showDialog<String>(
      context: context,
      builder: (_) => AddressInputDialog(initial: addressCtrl.address ?? ''),
    );
    if (street != null) await addressCtrl.setAddress(street);
  }

  Widget _cuisineChip(String? key, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: ChoiceChip(
        label: Text(label),
        selected: _cuisine == key,
        onSelected: (_) => setState(() => _cuisine = key),
      ),
    );
  }

  String _sortName(_Sort s, AppLocalizations l) => switch (s) {
        _Sort.recommended => l.sortRecommended,
        _Sort.topRated => l.sortTopRated,
        _Sort.fastest => l.sortFastest,
      };

  Future<void> _pickSort(AppLocalizations l) async {
    final chosen = await showModalBottomSheet<_Sort>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(l.sortBy,
                    style: Theme.of(ctx)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold)),
              ),
            ),
            for (final s in _Sort.values)
              ListTile(
                title: Text(_sortName(s, l)),
                trailing: _sort == s
                    ? Icon(Icons.check, color: Theme.of(ctx).colorScheme.primary)
                    : null,
                onTap: () => Navigator.of(ctx).pop(s),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (chosen != null) setState(() => _sort = chosen);
  }
}

/// Bottom sheet offering "use my location" or "type manually".
/// Pops with `true` when the caller should open the manual-entry dialog.
class _AddressSheet extends StatefulWidget {
  final Future<void> Function(String address, String? cityId) onLocated;
  final void Function(LocateError error) onError;

  const _AddressSheet({required this.onLocated, required this.onError});

  @override
  State<_AddressSheet> createState() => _AddressSheetState();
}

class _AddressSheetState extends State<_AddressSheet> {
  bool _locating = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                l.chooseAddress,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
          ),
          ListTile(
            leading: _locating
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.my_location),
            title: Text(l.useMyLocation),
            enabled: !_locating,
            onTap: () async {
              setState(() => _locating = true);
              final outcome = await resolveCurrentAddress();
              if (!mounted) return;
              if (outcome.address != null) {
                await widget.onLocated(outcome.address!, outcome.cityId);
              } else {
                widget.onError(outcome.error ?? LocateError.failed);
              }
              if (context.mounted) Navigator.of(context).pop(false);
            },
          ),
          ListTile(
            leading: const Icon(Icons.edit_outlined),
            title: Text(l.typeManually),
            enabled: !_locating,
            onTap: () => Navigator.of(context).pop(true),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
