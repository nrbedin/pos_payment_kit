import '../enums/rejection_reason.dart';
import 'receipt.dart';

/// Result of a payment, as the checkout sees it.
sealed class PaymentOutcome {
  const PaymentOutcome();
}

/// The payment was approved.
final class ApprovedPayment extends PaymentOutcome {
  /// Creates the outcome.
  const ApprovedPayment(this.receipt);

  /// Proof of the payment.
  final Receipt receipt;
}

/// The payment ended without approval.
final class RejectedPayment extends PaymentOutcome {
  /// Creates the outcome.
  const RejectedPayment(this.reason, {this.message});

  /// Why it was not approved.
  final RejectionReason reason;

  /// Message from the terminal, if any.
  final String? message;
}
