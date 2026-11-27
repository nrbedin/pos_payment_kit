import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:flutter_modular/flutter_modular.dart';

import 'core/l10n/l10n.dart';
import 'core/language/language_controller.dart';

/// `MaterialApp` with the Modular routes, in the language the operator
/// picked (Portuguese or English).
class AppWidget extends StatefulWidget {
  /// Creates the app.
  const AppWidget({super.key});

  @override
  State<AppWidget> createState() => _AppWidgetState();
}

class _AppWidgetState extends State<AppWidget> {
  static const _seed = Color(0xFF6D4C41); // Coffee brown.

  final _language = Modular.get<LanguageController>();

  @override
  void initState() {
    super.initState();
    _language.load();
  }

  @override
  Widget build(BuildContext context) {
    // A new language redraws the whole app at once.
    return Observer(
      builder: (_) => MaterialApp.router(
        onGenerateTitle: (context) => context.l10n.appTitle,
        locale: _language.store.language.locale,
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
      ),
    );
  }
}
