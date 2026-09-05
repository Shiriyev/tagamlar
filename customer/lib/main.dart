import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'state/address_controller.dart';
import 'state/auth_controller.dart';
import 'state/cart_controller.dart';
import 'state/catalog_controller.dart';
import 'state/favorites_controller.dart';
import 'state/locale_controller.dart';
import 'state/orders_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Connect to Firebase. If it fails (no internet, bad config) the app still
  // runs on the built-in sample catalogue rather than refusing to start.
  var online = false;
  try {
    await Firebase.initializeApp();
    // Anonymous sign-in gives every device an id for the security rules.
    if (FirebaseAuth.instance.currentUser == null) {
      await FirebaseAuth.instance.signInAnonymously();
    }
    online = true;
  } catch (_) {
    online = false;
  }

  final catalog = CatalogController();
  if (online) catalog.start();
  final cart = CartController()..catalog = catalog;
  cart.load();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LocaleController()..load()),
        ChangeNotifierProvider.value(value: cart),
        ChangeNotifierProvider(create: (_) => OrdersController()),
        ChangeNotifierProvider(create: (_) => FavoritesController()..load()),
        ChangeNotifierProvider(create: (_) => AddressController()..load()),
        ChangeNotifierProvider(create: (_) => AuthController()..load()),
        ChangeNotifierProvider.value(value: catalog),
      ],
      child: const TagamlarApp(),
    ),
  );
}
