import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:flutter_modular/flutter_modular.dart';

import '../domain/app_language.dart';
import '../l10n/l10n.dart';
import 'language_controller.dart';

/// App bar button to switch the app (and the terminal display) between
/// Portuguese and English. Each language shows its own name.
class LanguageMenuButton extends StatelessWidget {
  /// Creates the button.
  const LanguageMenuButton({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Modular.get<LanguageController>();
    return Observer(
      builder: (_) => PopupMenuButton<AppLanguage>(
        key: const Key('language-menu'),
        tooltip: context.l10n.languageTooltip,
        icon: const Icon(Icons.translate),
        initialValue: controller.store.language,
        onSelected: controller.change,
        itemBuilder: (_) => [
          for (final language in AppLanguage.values)
            CheckedPopupMenuItem(
              key: Key('language-${language.name}'),
              value: language,
              checked: language == controller.store.language,
              child: Text(language.nativeName),
            ),
        ],
      ),
    );
  }
}
