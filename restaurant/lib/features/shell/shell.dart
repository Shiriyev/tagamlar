import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../state/orders_controller.dart';
import '../menu/menu_tab.dart';
import '../orders/orders_tab.dart';
import '../settings/settings_tab.dart';

class RestaurantShell extends StatefulWidget {
  const RestaurantShell({super.key});

  @override
  State<RestaurantShell> createState() => _RestaurantShellState();
}

class _RestaurantShellState extends State<RestaurantShell> {
  int _index = 0;

  static const _pages = [OrdersTab(), MenuTab(), SettingsTab()];

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final newCount = context.watch<OrdersController>().incomingCount;
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          NavigationDestination(
            icon: Badge.count(
              count: newCount,
              isLabelVisible: newCount > 0,
              child: const Icon(Icons.receipt_long_outlined),
            ),
            selectedIcon: Badge.count(
              count: newCount,
              isLabelVisible: newCount > 0,
              child: const Icon(Icons.receipt_long),
            ),
            label: l.navOrders,
          ),
          NavigationDestination(
            icon: const Icon(Icons.restaurant_menu_outlined),
            selectedIcon: const Icon(Icons.restaurant_menu),
            label: l.navMenu,
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings),
            label: l.navSettings,
          ),
        ],
      ),
    );
  }
}
