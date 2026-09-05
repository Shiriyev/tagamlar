import 'package:flutter/cupertino.dart' show CupertinoLocalizations;
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'core/theme.dart';
import 'features/auth/sign_in_screen.dart';
import 'features/onboarding/language_screen.dart';
import 'features/shell/home_shell.dart';
import 'l10n/app_localizations.dart';
import 'state/auth_controller.dart';
import 'state/orders_controller.dart';
import 'state/locale_controller.dart';

class TagamlarApp extends StatelessWidget {
  const TagamlarApp({super.key});

  @override
  Widget build(BuildContext context) {
    final localeCtrl = context.watch<LocaleController>();
    final auth = context.watch<AuthController>();
    // Follow this customer's live orders once they are signed in.
    context.read<OrdersController>().watchFor(auth.current?.phone);
    return MaterialApp(
      onGenerateTitle: (ctx) => AppLocalizations.of(ctx).appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.light,
      locale: localeCtrl.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: [
        AppLocalizations.delegate,
        // Turkmen isn't in Flutter's built-in Material/Cupertino localizations,
        // so fall those back to Russian while our own strings stay Turkmen.
        const _TkMaterialLocalizationsDelegate(),
        const _TkCupertinoLocalizationsDelegate(),
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: _home(localeCtrl, auth),
    );
  }

  /// Gate: language first, then sign-in, then the app.
  Widget _home(LocaleController c, AuthController auth) {
    if (!c.loaded || !auth.loaded) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (!c.hasChosen) return const LanguageScreen(isOnboarding: true);
    if (auth.current == null) return const SignInScreen();
    return const HomeShell();
  }
}

class _TkMaterialLocalizationsDelegate
    extends LocalizationsDelegate<MaterialLocalizations> {
  const _TkMaterialLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'tk';

  @override
  Future<MaterialLocalizations> load(Locale locale) =>
      GlobalMaterialLocalizations.delegate.load(const Locale('ru'));

  @override
  bool shouldReload(covariant LocalizationsDelegate<MaterialLocalizations> old) =>
      false;
}

class _TkCupertinoLocalizationsDelegate
    extends LocalizationsDelegate<CupertinoLocalizations> {
  const _TkCupertinoLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'tk';

  @override
  Future<CupertinoLocalizations> load(Locale locale) =>
      GlobalCupertinoLocalizations.delegate.load(const Locale('ru'));

  @override
  bool shouldReload(
          covariant LocalizationsDelegate<CupertinoLocalizations> old) =>
      false;
}
