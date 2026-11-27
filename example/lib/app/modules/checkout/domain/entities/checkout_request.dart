import '../../../../core/domain/payment_method.dart';

/// A payment the operator asked for.
class CheckoutRequest {
  /// Creates the request.
  const CheckoutRequest({
    required this.orderId,
    required this.amountInCents,
    required this.method,
    this.installments = 1,
  });

  /// Id of the order in the app. Terminal messages carry it too.
  final String orderId;

  /// Amount in cents.
  final int amountInCents;

  /// How the customer pays.
  final PaymentMethod method;

  /// Number of installments (credit only).
  final int installments;

  /// Same payment with another [orderId], to try again.
  CheckoutRequest retryAs(String orderId) => CheckoutRequest(
        orderId: orderId,
        amountInCents: amountInCents,
        method: method,
        installments: installments,
      );
}
