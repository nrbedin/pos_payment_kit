import '../domain/payment_request.dart';

/// Turns a [PaymentRequest] into the arguments of the `pay` method.
abstract final class PaymentRequestMapper {
  /// Returns the `pay` arguments for [request].
  static Map<String, Object> toMap(PaymentRequest request) => {
        'amountInCents': request.amountInCents,
        'method': request.method.name,
        'installments': request.installments,
        'orderId': request.orderId,
      };
}
