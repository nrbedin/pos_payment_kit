import '../../../core/formatters/money.dart';
import '../../../core/l10n/l10n.dart';
import '../domain/entities/terminal_message.dart';
import '../domain/enums/rejection_reason.dart';
import '../domain/exceptions/checkout_exception.dart';
import 'controller/checkout_controller.dart';
import 'mobx/checkout_state.dart';

/// UI texts of the checkout module, from the states and enums.
extension CheckoutTexts on AppLocalizations {
  String formError(PaymentFormError error) => switch (error) {
        PaymentFormError.invalidAmount => formErrorInvalidAmount,
        PaymentFormError.amountTooHigh => formErrorAmountTooHigh(
            formatCents(CheckoutController.maxAmountInCents)),
        PaymentFormError.installmentsNotAllowed => formErrorInstallments,
      };

  String rejectionTitle(RejectionReason reason) => switch (reason) {
        RejectionReason.declined => rejectionDeclinedTitle,
        RejectionReason.insufficientFunds => rejectionInsufficientFundsTitle,
        RejectionReason.timedOut => rejectionTimedOutTitle,
        RejectionReason.cancelledByCustomer => rejectionCancelledTitle,
        RejectionReason.terminalError => rejectionTerminalErrorTitle,
      };

  String rejectionText(RejectionReason reason) => switch (reason) {
        RejectionReason.declined => rejectionDeclinedText,
        RejectionReason.insufficientFunds => rejectionInsufficientFundsText,
        RejectionReason.timedOut => rejectionTimedOutText,
        RejectionReason.cancelledByCustomer => rejectionCancelledText,
        RejectionReason.terminalError => rejectionTerminalErrorText,
      };

  String checkoutFailure(CheckoutFailure failure) => switch (failure) {
        CheckoutFailure.busy => terminalBusy,
        CheckoutFailure.notReady => failureNotReady,
        CheckoutFailure.invalidPayment => failureInvalidPayment,
        CheckoutFailure.unexpected => failureUnexpected,
      };

  /// Text of a step in the processing list (not for display messages,
  /// whose text comes from the terminal).
  String terminalStep(TerminalMessage message) => switch (message.kind) {
        TerminalMessageKind.display => message.text ?? '',
        TerminalMessageKind.cardRead =>
          message.text == null ? stepCardRead : stepCardReadWith(message.text!),
        TerminalMessageKind.processing => stepAuthorizing,
        TerminalMessageKind.finished => stepFinished,
      };
}
