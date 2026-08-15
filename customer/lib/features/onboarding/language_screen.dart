import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../state/locale_controller.dart';

class LanguageScreen extends StatelessWidget {
  final bool isOnboarding;
  const LanguageScreen({super.key, required this.isOnboarding});

  static const _languages = <({String code, String native})>[
    (code: 'tk', native: 'Türkmençe'),
    (code: 'ru', native: 'Русский'),
    (code: 'en', native: 'English'),
    (code: 'tr', native: 'Türkçe'),
  ];

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final current = context.watch<LocaleController>().locale?.languageCode;

    return Scaffold(
      appBar: isOnboarding ? null : AppBar(title: Text(l.language)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            if (isOnboarding) ...[
              const SizedBox(height: 24),
              const Center(child: Text('🍽️', style: TextStyle(fontSize: 64))),
              const SizedBox(height: 12),
              Center(
                child: Text(
                  'Tagamlar',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.brand,
                      ),
                ),
              ),
              const SizedBox(height: 32),
            ],
            Text(l.chooseLanguage,
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            for (final lang in _languages)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Material(
                  color: current == lang.code
                      ? AppTheme.brand.withValues(alpha: 0.12)
                      : scheme.surfaceContainerHighest.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => _select(context, lang.code),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 16),
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: AppTheme.brand,
                            foregroundColor: Colors.white,
                            child: Text(lang.code.toUpperCase(),
                                style: const TextStyle(
                                    fontSize: 13, fontWeight: FontWeight.bold)),
                          ),
                          const SizedBox(width: 16),
                          Text(lang.native,
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.w600)),
                          const Spacer(),
                          if (current == lang.code)
                            const Icon(Icons.check_circle,
                                color: AppTheme.brand),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _select(BuildContext context, String code) async {
    await context.read<LocaleController>().setLocale(Locale(code));
    if (!context.mounted) return;
    // Onboarding: no navigation needed — the app gate in app.dart swaps to
    // the next step (sign-in or home) as soon as the locale is set.
    if (!isOnboarding) Navigator.of(context).maybePop();
  }
}
