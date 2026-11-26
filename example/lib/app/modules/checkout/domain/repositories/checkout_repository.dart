import '../entities/checkout_request.dart';
import '../entities/payment_outcome.dart';
import '../entities/terminal_message.dart';

/// What the checkout needs from the terminal.
abstract interface class CheckoutRepository {
  /// Runs [request] on the terminal and waits for the outcome.
  ///
  /// Throws a `CheckoutException` when the payment cannot start or the
  /// terminal gives no result.
  Future<PaymentOutcome> pay(CheckoutRequest request);

  /// Messages from the terminal while a payment runs.
  Stream<TerminalMessage> get messages;
}
