import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'state/address_controller.dart';
import 'state/auth_controller.dart';
import 'state/cart_controller.dart';
import 'state/favorites_controller.dart';
import 'state/locale_controller.dart';
import 'state/orders_controller.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LocaleController()..load()),
        ChangeNotifierProvider(create: (_) => CartController()..load()),
        ChangeNotifierProvider(create: (_) => OrdersController()),
        ChangeNotifierProvider(create: (_) => FavoritesController()..load()),
        ChangeNotifierProvider(create: (_) => AddressController()..load()),
        ChangeNotifierProvider(create: (_) => AuthController()..load()),
      ],
      child: const TagamlarApp(),
    ),
  );
}
