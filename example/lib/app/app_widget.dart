import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:flutter_modular/flutter_modular.dart';

import 'core/l10n/l10n.dart';
import 'core/language/language_controller.dart';
import 'core/theme/app_theme_mode_ui.dart';
import 'core/theme/brand_theme.dart';
import 'core/theme/theme_controller.dart';

/// `MaterialApp` with the Modular routes, in the language (Portuguese or
/// English) and the theme (light, dark or the phone's) the operator picked.
class AppWidget extends StatefulWidget {
  /// Creates the app.
  const AppWidget({super.key});

  @override
  State<AppWidget> createState() => _AppWidgetState();
}

class _AppWidgetState extends State<AppWidget> {
  final _language = Modular.get<LanguageController>();
  final _theme = Modular.get<ThemeController>();

  @override
  void initState() {
    super.initState();
    _language.load();
    _theme.load();
  }

  @override
  Widget build(BuildContext context) {
    // A new language or theme redraws the whole app at once.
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
        theme: BrandTheme.light(),
        darkTheme: BrandTheme.dark(),
        themeMode: _theme.store.mode.themeMode,
        routerConfig: Modular.routerConfig,
      ),
    );
  }
}
