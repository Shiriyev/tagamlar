import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'state/menu_controller.dart';
import 'state/orders_controller.dart';
import 'state/settings_controller.dart';

void main() {
  // Must come first: the controllers below read shared_preferences, and
  // plugins are unusable until the Flutter binding is initialized.
  WidgetsFlutterBinding.ensureInitialized();

  final settings = SettingsController()..load();
  final menu = OwnerMenuController()..load();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider.value(value: menu),
        ChangeNotifierProvider(
          create: (_) => OrdersController(menuCtrl: menu, settings: settings),
        ),
      ],
      child: const TagamlarRestoranApp(),
    ),
  );
}
