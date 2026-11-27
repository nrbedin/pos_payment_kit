import 'package:flutter/widgets.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../domain/app_language.dart';
import '../domain/payment_method.dart';
import '../formatters/date_time.dart';
import '../formatters/money.dart';

export '../../../l10n/gen/app_localizations.dart';

/// Short access to the UI texts: `context.l10n.formTitle`.
///
/// The texts live in `lib/l10n/app_pt.arb` and `lib/l10n/app_en.arb`.
/// Domain and controllers never hold UI texts: they return enums, and the
/// pages turn them into texts here or in each module's `*_texts.dart`.
extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// Locale of each [AppLanguage].
extension AppLanguageLocale on AppLanguage {
  Locale get locale => switch (this) {
        AppLanguage.portuguese => const Locale('pt', 'BR'),
        AppLanguage.english => const Locale('en'),
      };
}

/// Texts and formats shared by more than one module.
extension SharedTexts on AppLocalizations {
  bool get _isPortuguese => localeName.startsWith('pt');

  /// Amount in reais, with the separators of the language.
  String money(int cents) => formatCents(cents, decimalComma: _isPortuguese);

  /// Amount for the amount field, with the decimal sign of the language.
  String amountInput(int cents) =>
      formatCentsForInput(cents, decimalComma: _isPortuguese);

  /// Date and time in the format of the language.
  String dateTime(DateTime time) =>
      formatDateTime(time, brazilian: _isPortuguese);

  /// Name of a payment method.
  String paymentMethod(PaymentMethod method) => switch (method) {
        PaymentMethod.credit => methodCredit,
        PaymentMethod.debit => methodDebit,
        PaymentMethod.voucher => methodVoucher,
        PaymentMethod.pix => methodPix,
      };

  /// Payment method, with the installments when there is more than one.
  String paymentMethodWithInstallments(
          PaymentMethod method, int installments) =>
      installments > 1
          ? methodWithInstallments(paymentMethod(method), installments)
          : paymentMethod(method);
}
