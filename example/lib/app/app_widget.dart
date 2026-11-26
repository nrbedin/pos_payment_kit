import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';

/// `MaterialApp` with the Modular routes.
class AppWidget extends StatelessWidget {
  /// Creates the app.
  const AppWidget({super.key});

  static const _seed = Color(0xFF6D4C41); // Coffee brown.

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'POS Checkout Demo',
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
