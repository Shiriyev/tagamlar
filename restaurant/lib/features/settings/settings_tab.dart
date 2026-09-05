import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../../data/demo.dart';
import '../../l10n/app_localizations.dart';
import '../../state/settings_controller.dart';
import '../../state/menu_controller.dart';
import '../onboarding/language_screen.dart';

class SettingsTab extends StatelessWidget {
  const SettingsTab({super.key});

  static const _nativeNames = {
    'tk': 'Türkmençe',
    'ru': 'Русский',
    'en': 'English',
    'tr': 'Türkçe',
  };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final settings = context.watch<SettingsController>();
    final code = settings.locale?.languageCode ?? 'tk';

    return Scaffold(
      appBar: AppBar(title: Text(l.navSettings)),
      body: ListView(
        children: [
          const SizedBox(height: 16),
          Center(
            child: CircleAvatar(
              radius: 40,
              backgroundColor: AppTheme.brand,
              child: const Icon(Icons.storefront,
                  size: 40, color: Colors.white),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              myRestaurantName,
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 24),
          const Divider(height: 1),
          SwitchListTile(
            secondary: Icon(
              settings.isOpen ? Icons.storefront : Icons.door_front_door,
              color: settings.isOpen ? AppTheme.brand : scheme.error,
            ),
            title: Text(l.acceptingOrders),
            subtitle: Text(l.acceptingOrdersHint),
            value: settings.isOpen,
            onChanged: (v) {
              context.read<SettingsController>().setOpen(v);
              // Publish it so customers see the restaurant open or closed.
              context.read<OwnerMenuController>().setOpen(v);
            },
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.language),
            title: Text(l.language),
            subtitle: Text(_nativeNames[code] ?? code),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const LanguageScreen(isOnboarding: false),
              ),
            ),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: Text(l.appName),
            subtitle: const Text('v1.0.0 · demo'),
          ),
        ],
      ),
    );
  }
}
