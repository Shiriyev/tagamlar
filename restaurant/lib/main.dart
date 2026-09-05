import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'state/menu_controller.dart';
import 'state/orders_controller.dart';
import 'state/settings_controller.dart';

Future<void> main() async {
  // Must come first: the controllers below read shared_preferences, and
  // plugins are unusable until the Flutter binding is initialized.
  WidgetsFlutterBinding.ensureInitialized();

  final settings = SettingsController()..load();
  final menu = OwnerMenuController();
  final orders = OrdersController();

  // Connect to Firebase. If it fails the app still opens (showing an empty
  // menu/board) instead of refusing to start.
  try {
    await Firebase.initializeApp();
    if (FirebaseAuth.instance.currentUser == null) {
      await FirebaseAuth.instance.signInAnonymously();
    }
    await menu.seedIfEmpty();
    menu.start();
    orders.start();
  } catch (_) {
    // Offline — nothing to stream yet.
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider.value(value: menu),
        ChangeNotifierProvider.value(value: orders),
      ],
      child: const TagamlarRestoranApp(),
    ),
  );
}
