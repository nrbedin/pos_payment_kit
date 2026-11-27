import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_checkout_demo/app/core/data/app_language_storage.dart';
import 'package:pos_payment_kit/pos_payment_kit.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_harness.dart';

void main() {
  testWidgets('switch to English and back; the terminal follows',
      (tester) async {
    final app = AppHarness(tester);
    await app.start();
    expect(find.text('Novo pagamento'), findsOneWidget);

    Future<void> pick(String language) async {
      await tester.tap(find.byKey(const Key('language-menu')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(Key('language-$language')));
      await tester.pumpAndSettle();
    }

    // English: the UI changes at once, the amounts stay in reais.
    await pick('english');
    expect(find.text('New payment'), findsOneWidget);
    expect(find.text('Charge'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(AppLanguageStorage.storageKey), 'english');

    // The terminal was not running yet: its first start is in English, and
    // so are its screen texts.
    await app.charge('25.90');
    expect(find.text('Insert or tap the card'), findsOneWidget);
    await app.finishPayment();
    expect(find.text('Payment approved'), findsOneWidget);
    expect(find.text(r'R$ 25.90'), findsOneWidget);
    expect(
        app.platform.initializeCalls.single.language, TerminalLanguage.english);

    // Back to Portuguese: the running terminal restarts in Portuguese.
    await app.backToForm();
    await pick('portuguese');
    expect(find.text('Novo pagamento'), findsOneWidget);
    expect(app.platform.disposeCalls, 1);
    expect(app.platform.initializeCalls.last.language,
        TerminalLanguage.portugueseBrazil);

    await app.charge('10,00');
    expect(find.text('Insira ou aproxime o cartão'), findsOneWidget);
    await app.finishPayment();
    expect(find.text('Pagamento aprovado'), findsOneWidget);
  });
}
