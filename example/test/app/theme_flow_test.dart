import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_checkout_demo/app/core/data/app_theme_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_harness.dart';

void main() {
  testWidgets('pick light or dark, or follow the phone', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    final app = AppHarness(tester);
    await app.start();

    Brightness brightness() =>
        Theme.of(tester.element(find.byKey(const Key('amount-field'))))
            .brightness;

    Future<void> pick(String mode) async {
      await tester.tap(find.byKey(const Key('theme-menu')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(Key('theme-$mode')));
      await tester.pumpAndSettle();
    }

    // At first the app follows the phone, here in dark mode.
    expect(brightness(), Brightness.dark);
    expect(find.byIcon(Icons.brightness_auto), findsOneWidget);

    // Light, even with the phone in dark mode; the choice is saved.
    await pick('light');
    expect(brightness(), Brightness.light);
    expect(find.byIcon(Icons.light_mode), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(AppThemeStorage.storageKey), 'light');

    await pick('dark');
    expect(brightness(), Brightness.dark);

    // Back to the phone's setting: it follows the phone again.
    await pick('system');
    expect(prefs.getString(AppThemeStorage.storageKey), 'system');
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    await tester.pumpAndSettle();
    expect(brightness(), Brightness.light);
  });
}
