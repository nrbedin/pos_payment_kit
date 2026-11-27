import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_modular/flutter_modular.dart';

import 'core/l10n/l10n.dart';

/// `MaterialApp` with the Modular routes.
class AppWidget extends StatelessWidget {
  /// Creates the app.
  const AppWidget({super.key});

  static const _seed = Color(0xFF6D4C41); // Coffee brown.

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      onGenerateTitle: (context) => context.l10n.appTitle,
      // The UI is in Brazilian Portuguese only (lib/l10n/app_pt.arb). Adding
      // a language is adding an .arb file; the code does not change.
      locale: const Locale('pt', 'BR'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: _seed, useMaterial3: true),
      darkTheme: ThemeData(
        colorSchemeSeed: _seed,
        brightness: Brightness.dark,
        useMaterial3: true,
      ),
      routerConfig: Modular.routerConfig,
    );
  }
}
