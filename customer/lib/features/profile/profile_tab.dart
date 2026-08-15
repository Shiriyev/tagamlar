import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/city.dart';
import '../../models/localized_text.dart';
import '../../state/auth_controller.dart';
import '../../state/locale_controller.dart';
import '../onboarding/language_screen.dart';

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  static const _nativeNames = {
    'tk': 'Türkmençe',
    'ru': 'Русский',
    'en': 'English',
    'tr': 'Türkçe',
  };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lang = context.lang;
    final scheme = Theme.of(context).colorScheme;
    final code = context.watch<LocaleController>().locale?.languageCode ?? 'en';
    final user = context.watch<AuthController>().current;

    return Scaffold(
      appBar: AppBar(title: Text(l.navProfile)),
      body: ListView(
        children: [
          const SizedBox(height: 16),
          Center(
            child: CircleAvatar(
              radius: 40,
              backgroundColor: AppTheme.brand,
              child: const Icon(Icons.person, size: 44, color: Colors.white),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              user?.fullName ?? l.guest,
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          if (user != null) ...[
            Center(
              child: Text(user.phone,
                  style: TextStyle(color: scheme.outline)),
            ),
            Center(
              child: Text(user.email,
                  style: TextStyle(color: scheme.outline, fontSize: 13)),
            ),
            Center(
              child: Text(
                cityById(user.city).name.of(lang),
                style: TextStyle(color: scheme.outline, fontSize: 13),
              ),
            ),
          ],
          const SizedBox(height: 24),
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
            leading: Icon(Icons.logout, color: scheme.error),
            title: Text(l.logout, style: TextStyle(color: scheme.error)),
            onTap: () => context.read<AuthController>().logout(),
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
