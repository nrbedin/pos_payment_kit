import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:flutter_modular/flutter_modular.dart';

import '../domain/app_theme_mode.dart';
import '../l10n/l10n.dart';
import 'app_theme_mode_ui.dart';
import 'theme_controller.dart';

/// App bar button to pick the light or dark theme, or to follow the phone.
/// The icon shows the mode in use.
class ThemeMenuButton extends StatelessWidget {
  /// Creates the button.
  const ThemeMenuButton({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Modular.get<ThemeController>();
    return Observer(
      builder: (_) => PopupMenuButton<AppThemeMode>(
        key: const Key('theme-menu'),
        tooltip: context.l10n.themeTooltip,
        icon: Icon(controller.store.mode.icon),
        initialValue: controller.store.mode,
        onSelected: controller.change,
        itemBuilder: (context) => [
          for (final mode in AppThemeMode.values)
            CheckedPopupMenuItem(
              key: Key('theme-${mode.name}'),
              value: mode,
              checked: mode == controller.store.mode,
              child: Text(mode.label(context)),
            ),
        ],
      ),
    );
  }
}
