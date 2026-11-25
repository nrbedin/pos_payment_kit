import 'payment_method.dart';

/// A payment to run on the terminal.
///
/// The constructor checks the values and throws an [ArgumentError] when one
/// is invalid, so an invalid request never reaches the native side.
class PaymentRequest {
  /// Creates a payment request.
  PaymentRequest({
    required this.amountInCents,
    required this.method,
    required this.orderId,
    this.installments = 1,
  }) {
    if (amountInCents <= 0) {
      throw ArgumentError.value(
          amountInCents, 'amountInCents', 'must be greater than zero');
    }
    if (installments < 1 || installments > maxInstallments) {
      throw ArgumentError.value(installments, 'installments',
          'must be between 1 and $maxInstallments');
    }
    if (installments > 1 && method != PaymentMethod.credit) {
      throw ArgumentError.value(installments, 'installments',
          'only credit payments can have installments');
    }
    if (orderId.trim().isEmpty) {
      throw ArgumentError.value(orderId, 'orderId', 'must not be empty');
    }
  }

  /// Highest number of installments accepted.
  static const maxInstallments = 12;

  /// Amount in cents. The cents also pick the simulated outcome (see the
  /// "magic amounts" table in the README).
  final int amountInCents;

  /// How the customer pays.
  final PaymentMethod method;

  /// Number of installments. Only credit payments can have more than one.
  final int installments;

  /// Id of the order in the app. Terminal events carry it too.
  final String orderId;

  @override
  String toString() => 'PaymentRequest(orderId: $orderId, '
      'amountInCents: $amountInCents, method: ${method.name}, '
      'installments: $installments)';
}
