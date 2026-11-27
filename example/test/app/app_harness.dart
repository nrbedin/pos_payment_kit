import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_checkout_demo/app/app_module.dart';
import 'package:pos_checkout_demo/app/app_widget.dart';
import 'package:pos_checkout_demo/app/modules/checkout/presentation/pages/checkout_page.dart';
import 'package:pos_payment_kit/pos_payment_kit_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fakes/fake_pos_platform.dart';

/// Helpers for the full-app tests in this folder.
///
/// **One `ModularApp` per test file.** modular_core caches the injector of
/// each imported module (here `CoreModule`) by type, and does not clear that
/// cache when the app is destroyed, while the binds inside it are removed.
/// A second `ModularApp` in the same process would get an empty
/// `CoreModule`. `flutter test` runs each file in its own process, so each
/// file pumps the app once and runs its whole flow in one test.
class AppHarness {
  AppHarness(this.tester);

  final WidgetTester tester;

  /// Time between two messages of the fake terminal.
  static const step = Duration(milliseconds: 500);

  late final FakePosPlatform platform;

  /// Replaces the plugin's native side, starts with an empty history and
  /// pumps the app.
  Future<void> start() async {
    SharedPreferences.setMockInitialValues({});
    final original = PosPaymentKitPlatform.instance;
    platform = FakePosPlatform(stepDelay: step);
    PosPaymentKitPlatform.instance = platform;
    addTearDown(() async {
      PosPaymentKitPlatform.instance = original;
      await platform.close();
    });

    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ModularApp(module: AppModule(), child: const AppWidget()),
    );
    await tester.pumpAndSettle();
  }

  /// Fills in the form and taps "Charge".
  Future<void> charge(String amount, {String method = 'credit'}) async {
    await tester.enterText(find.byKey(const Key('amount-field')), amount);
    await tester.tap(find.byKey(Key('method-$method')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('charge')));
    await tester.pump();
    await tester.pump();
  }

  /// Runs the fake terminal until the payment ends.
  Future<void> finishPayment() async {
    for (var i = 0; i < 6; i++) {
      await tester.pump(step);
    }
    await tester.pumpAndSettle();
  }

  /// Taps "New payment" / "Change payment" and waits for the form.
  Future<void> backToForm() async {
    await tester.tap(find.byKey(const Key('new-payment')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('amount-field')), findsOneWidget);
  }

  /// Taps the app bar back button. Not `tester.pageBack()`: it looks for
  /// the English "Back" tooltip, and the app is in Portuguese.
  Future<void> goBack() async {
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
  }

  /// Whether the checkout screen lets the user go back.
  bool get canPop => tester
      .widget<PopScope<Object?>>(find
          .descendant(
              of: find.byType(CheckoutPage), matching: find.byType(PopScope))
          .first)
      .canPop;
}
