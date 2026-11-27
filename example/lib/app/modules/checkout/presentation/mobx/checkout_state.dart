import '../../domain/entities/checkout_request.dart';
import '../../domain/entities/receipt.dart';
import '../../domain/entities/terminal_message.dart';
import '../../domain/enums/rejection_reason.dart';
import '../../domain/exceptions/checkout_exception.dart';

/// States of the checkout screen.
sealed class CheckoutState {
  const CheckoutState();
}

/// What is wrong with the form.
enum PaymentFormError {
  /// Empty, zero or not an amount.
  invalidAmount,

  /// Above `CheckoutController.maxAmountInCents`.
  amountTooHigh,

  /// Installments on a method other than credit.
  installmentsNotAllowed,
}

/// The operator is filling in the payment. [error] explains invalid input.
final class EnteringPayment extends CheckoutState {
  /// Creates the state.
  const EnteringPayment({this.error});

  /// Error for the form, if any.
  final PaymentFormError? error;
}

/// The payment runs on the terminal. The operator cannot leave the screen.
final class ProcessingPayment extends CheckoutState {
  /// Creates the state.
  const ProcessingPayment({required this.request, this.messages = const []});

  /// Payment in progress.
  final CheckoutRequest request;

  /// Terminal messages so far, oldest first.
  final List<TerminalMessage> messages;

  /// Latest text the terminal shows to the customer.
  String? get screenText {
    for (final message in messages.reversed) {
      if (message.kind == TerminalMessageKind.display) return message.text;
    }
    return null;
  }

  /// Copy with [message] added.
  ProcessingPayment withMessage(TerminalMessage message) =>
      ProcessingPayment(request: request, messages: [...messages, message]);
}

/// The payment was approved.
final class ShowingReceipt extends CheckoutState {
  /// Creates the state.
  const ShowingReceipt(this.receipt);

  /// Proof of the payment.
  final Receipt receipt;
}

/// The payment ended without approval.
final class PaymentNotApproved extends CheckoutState {
  /// Creates the state.
  const PaymentNotApproved({required this.request, required this.reason});

  /// Payment that was not approved, to try again.
  final CheckoutRequest request;

  /// Why it was not approved.
  final RejectionReason reason;
}

/// The payment could not start or gave no result.
final class CheckoutFailed extends CheckoutState {
  /// Creates the state.
  const CheckoutFailed({required this.request, required this.failure});

  /// Payment that failed.
  final CheckoutRequest request;

  /// What went wrong.
  final CheckoutFailure failure;

  /// Whether trying again can work.
  bool get canRetry => failure.canRetry;
}
