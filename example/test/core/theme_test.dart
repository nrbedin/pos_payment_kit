import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_checkout_demo/app/core/data/app_theme_storage.dart';
import 'package:pos_checkout_demo/app/core/domain/app_theme_mode.dart';
import 'package:pos_checkout_demo/app/core/theme/app_theme_mode_ui.dart';
import 'package:pos_checkout_demo/app/core/theme/theme_controller.dart';
import 'package:pos_checkout_demo/app/core/theme/theme_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('AppThemeStorage', () {
    test('follows the phone at first, then what was saved', () async {
      final storage = AppThemeStorage();
      expect(await storage.read(), AppThemeMode.system);

      await storage.write(AppThemeMode.dark);

      expect(await storage.read(), AppThemeMode.dark);
    });

    test('an unknown saved value falls back to the phone', () async {
      SharedPreferences.setMockInitialValues(
          {AppThemeStorage.storageKey: 'sepia'});

      expect(await AppThemeStorage().read(), AppThemeMode.system);
    });
  });

  test('each mode maps to the Flutter ThemeMode', () {
    expect(AppThemeMode.values.map((m) => m.themeMode),
        [ThemeMode.system, ThemeMode.light, ThemeMode.dark]);
  });

  test('ThemeController loads, changes and saves', () async {
    final store = ThemeStore();
    final controller = ThemeController(store, AppThemeStorage());
    await controller.load();
    expect(store.mode, AppThemeMode.system);

    await controller.change(AppThemeMode.light);

    expect(store.mode, AppThemeMode.light);
    expect(await AppThemeStorage().read(), AppThemeMode.light);
  });
}
