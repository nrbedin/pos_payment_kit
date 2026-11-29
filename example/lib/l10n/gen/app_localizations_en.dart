import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'POS Checkout Demo';

  @override
  String get languageTooltip => 'Language';

  @override
  String get themeTooltip => 'Theme';

  @override
  String get themeSystem => 'Same as the phone';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get methodCredit => 'Credit';

  @override
  String get methodDebit => 'Debit';

  @override
  String get methodVoucher => 'Meal voucher';

  @override
  String get methodPix => 'Pix';

  @override
  String methodWithInstallments(String method, int count) {
    return '$method · ${count}x';
  }

  @override
  String get retryButton => 'Try again';

  @override
  String get newPaymentButton => 'New payment';

  @override
  String get terminalBusy => 'The terminal is busy with another operation. Wait a moment.';

  @override
  String get checkoutHistoryTooltip => 'Transactions';

  @override
  String get checkoutSettingsTooltip => 'Settings';

  @override
  String get formTitle => 'New payment';

  @override
  String get formAmountLabel => 'Amount';

  @override
  String get formAmountHint => '0.00';

  @override
  String get formInstallmentsLabel => 'Installments';

  @override
  String get formSinglePayment => 'Single payment';

  @override
  String formInstallmentOption(int count) {
    return '${count}x';
  }

  @override
  String get formChargeButton => 'Charge';

  @override
  String get formTestAmountsTitle => 'Test amounts';

  @override
  String get formTestAmountsHint => 'The simulated gateways pick the outcome from the cents.';

  @override
  String get formErrorInvalidAmount => 'Enter an amount above zero.';

  @override
  String formErrorAmountTooHigh(String max) {
    return 'The highest amount is $max.';
  }

  @override
  String get formErrorInstallments => 'Only credit payments can have installments.';

  @override
  String get magicApproved => 'Approved';

  @override
  String get magicDeclined => 'Declined';

  @override
  String get magicTimeout => 'No answer';

  @override
  String get magicTerminalError => 'Terminal error';

  @override
  String get magicCustomerCancels => 'Customer cancels';

  @override
  String magicChip(String label, String cents) {
    return '$label · ,$cents';
  }

  @override
  String get processingConnecting => 'Connecting to the terminal...';

  @override
  String get processingHint => 'Follow the instructions on the terminal. Do not leave this screen.';

  @override
  String get stepCardRead => 'Card read';

  @override
  String stepCardReadWith(String mode) {
    return 'Card read ($mode)';
  }

  @override
  String get stepAuthorizing => 'Authorizing...';

  @override
  String get stepFinished => 'Finished';

  @override
  String get receiptApproved => 'Payment approved';

  @override
  String get fieldMethod => 'Payment method';

  @override
  String get fieldCard => 'Card';

  @override
  String get fieldNumber => 'Number';

  @override
  String get fieldAuthorization => 'Authorization';

  @override
  String get fieldTransaction => 'Transaction';

  @override
  String get fieldOrder => 'Order';

  @override
  String get fieldDate => 'Date';

  @override
  String get fieldGateway => 'Gateway';

  @override
  String get fieldApprovedAt => 'Approved on';

  @override
  String get fieldCancelledAt => 'Cancelled on';

  @override
  String get rejectionDeclinedTitle => 'Payment declined';

  @override
  String get rejectionDeclinedText => 'The card issuer declined the payment.';

  @override
  String get rejectionInsufficientFundsTitle => 'Insufficient funds';

  @override
  String get rejectionInsufficientFundsText => 'The card does not have enough balance or limit.';

  @override
  String get rejectionTimedOutTitle => 'The terminal did not answer';

  @override
  String get rejectionTimedOutText => 'Check the terminal before you charge again.';

  @override
  String get rejectionCancelledTitle => 'Cancelled on the terminal';

  @override
  String get rejectionCancelledText => 'The customer cancelled the payment.';

  @override
  String get rejectionTerminalErrorTitle => 'Terminal error';

  @override
  String get rejectionTerminalErrorText => 'The terminal could not finish the payment.';

  @override
  String get failedTitle => 'The payment did not start';

  @override
  String get failureNotReady => 'The terminal is not ready. Check it in Settings.';

  @override
  String get failureInvalidPayment => 'Invalid payment. Check the values.';

  @override
  String get failureUnexpected => 'Unexpected error. Check the terminal before you charge again.';

  @override
  String get changePaymentButton => 'Change payment';

  @override
  String get transactionsTitle => 'Transactions';

  @override
  String get historyEmpty => 'No payments yet. Approved payments show up here.';

  @override
  String get historyFailed => 'The history could not be read.';

  @override
  String get statusApproved => 'Approved';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get detailTitle => 'Transaction';

  @override
  String get detailNotFound => 'This transaction is not in the history.';

  @override
  String get cancelDialogTitle => 'Cancel this transaction?';

  @override
  String cancelDialogBody(String amount) {
    return '$amount goes back to the customer. This cannot be undone.';
  }

  @override
  String get cancelDialogKeep => 'Keep it';

  @override
  String get cancelTransactionButton => 'Cancel transaction';

  @override
  String get cancelInProgress => 'Cancelling on the terminal... Do not leave this screen.';

  @override
  String get cancelDone => 'Transaction cancelled.';

  @override
  String get refusalNotFound => 'The terminal does not know this transaction. It may be from another gateway or from an earlier session of the simulated terminal.';

  @override
  String get refusalAlreadyCancelled => 'This transaction was already cancelled.';

  @override
  String get refusalTimedOut => 'The terminal did not answer. Try again.';

  @override
  String get refusalTerminalError => 'The terminal could not cancel the transaction.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get terminalCardTitle => 'Terminal';

  @override
  String get refreshTooltip => 'Refresh';

  @override
  String get statusUnknown => 'Unknown';

  @override
  String get statusNotStarted => 'Not started (starts on the first payment)';

  @override
  String statusReady(String gateway) {
    return '$gateway · ready';
  }

  @override
  String statusBusy(String gateway) {
    return '$gateway · busy';
  }

  @override
  String get statusUnknownGateway => 'Unknown gateway';

  @override
  String get gatewayTitle => 'Gateway';

  @override
  String get simPayDescription => 'Blocking SDK, run on a background thread. One \"processing\" message per payment.';

  @override
  String get novaPayDescription => 'Callback SDK with live screen messages: insert the card, enter the PIN, remove the card.';

  @override
  String get terminalIdLabel => 'Terminal id';

  @override
  String get timeoutLabel => 'Payment timeout';

  @override
  String timeoutOption(int seconds) {
    return '$seconds seconds';
  }

  @override
  String get applyButton => 'Apply';

  @override
  String applying(String gateway) {
    return 'Restarting the terminal with $gateway...';
  }

  @override
  String applied(String gateway, String terminalId) {
    return '$gateway is ready on terminal $terminalId.';
  }

  @override
  String get settingsInvalidTerminalId => 'The terminal id takes 3 to 20 letters, digits or dashes.';

  @override
  String get settingsBusy => 'The terminal is busy. Wait for the payment or cancellation to finish.';

  @override
  String get settingsInvalid => 'Check the settings and try again.';

  @override
  String get settingsStartFailed => 'The terminal did not start with these settings. The next payment tries again.';
}
