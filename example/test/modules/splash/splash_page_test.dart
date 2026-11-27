import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_checkout_demo/app/core/l10n/l10n.dart';
import 'package:pos_checkout_demo/app/modules/splash/presentation/pages/splash_page.dart';
import 'package:pos_checkout_demo/app/modules/splash/presentation/widgets/splash_logo_painter.dart';

void main() {
  Future<int Function()> pumpSplash(
    WidgetTester tester, {
    bool disableAnimations = false,
  }) async {
    var finished = 0;
    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(disableAnimations: disableAnimations),
        child: MaterialApp(
          locale: const Locale('pt', 'BR'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: SplashPage(onFinished: () => finished++),
        ),
      ),
    );
    return () => finished;
  }

  testWidgets('plays the animation, shows the app name, then finishes once',
      (tester) async {
    final finished = await pumpSplash(tester);
    expect(find.byKey(const Key('splash')), findsOneWidget);

    await tester.pump(SplashPage.duration * 0.8);
    expect(find.text('POS Checkout Demo'), findsOneWidget);
    expect(find.text('nrbedin.github.io'), findsOneWidget);
    expect(finished(), 0);

    // The animation starts on the first frame after the pump above.
    await tester.pump(SplashPage.duration * 0.2);
    await tester.pump(const Duration(milliseconds: 100));
    expect(finished(), 1);

    await tester.pump(const Duration(seconds: 5));
    expect(finished(), 1);
  });

  testWidgets('with animations off, shows the final picture and finishes',
      (tester) async {
    final finished = await pumpSplash(tester, disableAnimations: true);

    await tester.pump(SplashPage.reducedMotionDuration);
    expect(finished(), 1);
  });

  test('the painter repaints only when the progress changes', () {
    const painter = SplashLogoPainter(0.5);
    expect(painter.shouldRepaint(const SplashLogoPainter(0.5)), isFalse);
    expect(painter.shouldRepaint(const SplashLogoPainter(0.6)), isTrue);
  });
}
