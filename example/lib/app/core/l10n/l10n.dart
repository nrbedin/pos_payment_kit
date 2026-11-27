import 'package:flutter/widgets.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../domain/payment_method.dart';

export '../../../l10n/gen/app_localizations.dart';

/// Short access to the UI texts: `context.l10n.formTitle`.
///
/// The texts live in `lib/l10n/app_pt.arb` (Brazilian Portuguese). Domain
/// and controllers never hold UI texts: they return enums, and the pages
/// turn them into texts here or in each module's `*_texts.dart`.
extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// Texts shared by more than one module.
extension SharedTexts on AppLocalizations {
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
