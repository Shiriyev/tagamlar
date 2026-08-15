import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../state/settings_controller.dart';
import '../shell/shell.dart';

class LanguageScreen extends StatelessWidget {
  final bool isOnboarding;
  const LanguageScreen({super.key, required this.isOnboarding});

  static const _languages = [
    (code: 'tk', name: 'Türkmençe', flag: '🇹🇲'),
    (code: 'ru', name: 'Русский', flag: '🇷🇺'),
    (code: 'en', name: 'English', flag: '🇬🇧'),
    (code: 'tr', name: 'Türkçe', flag: '🇹🇷'),
  ];

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final current =
        context.watch<SettingsController>().locale?.languageCode;

    return Scaffold(
      appBar: isOnboarding ? null : AppBar(title: Text(l.language)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (isOnboarding) ...[
                const Spacer(),
                const Icon(Icons.storefront, size: 64, color: AppTheme.brand),
                const SizedBox(height: 12),
                Center(
                  child: Text(
                    l.appName,
                    style: Theme.of(context)
                        .textTheme
                        .headlineMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 32),
              ],
              Text(
                l.chooseLanguage,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
              for (final lang in _languages)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      side: BorderSide(
                        color: current == lang.code
                            ? AppTheme.brand
                            : Theme.of(context).colorScheme.outlineVariant,
                        width: current == lang.code ? 2 : 1,
                      ),
                    ),
                    onPressed: () async {
                      await context
                          .read<SettingsController>()
                          .setLocale(Locale(lang.code));
                      if (!context.mounted) return;
                      if (isOnboarding) {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                              builder: (_) => const RestaurantShell()),
                        );
                      } else {
                        Navigator.of(context).pop();
                      }
                    },
                    child: Row(
                      children: [
                        Text(lang.flag,
                            style: const TextStyle(fontSize: 22)),
                        const SizedBox(width: 12),
                        Text(lang.name,
                            style: const TextStyle(fontSize: 16)),
                        const Spacer(),
                        if (current == lang.code)
                          const Icon(Icons.check_circle,
                              color: AppTheme.brand),
                      ],
                    ),
                  ),
                ),
              if (isOnboarding) const Spacer(flex: 2),
            ],
          ),
        ),
      ),
    );
  }
}
