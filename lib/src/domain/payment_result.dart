import 'pos_error_code.dart';

/// Outcome of a payment.
///
/// It is a sealed class, so a `switch` over it must handle every outcome.
sealed class PaymentResult {
  const PaymentResult();
}

/// The payment was approved.
final class PaymentApproved extends PaymentResult {
  /// Creates an approved result.
  const PaymentApproved({
    required this.transactionId,
    required this.authorizationCode,
    this.cardBrand,
    this.maskedPan,
  });

  /// Gateway id of the transaction. Use it to cancel the payment.
  final String transactionId;

  /// Authorization code from the issuer.
  final String authorizationCode;

  /// Card brand, such as "Visa". Null for Pix.
  final String? cardBrand;

  /// Card number with only the last digits visible, such as
  /// "**** **** **** 1234". Null for Pix. The full number never leaves the
  /// native side.
  final String? maskedPan;

  @override
  String toString() => 'PaymentApproved(transactionId: $transactionId, '
      'authorizationCode: $authorizationCode, cardBrand: $cardBrand, '
      'maskedPan: $maskedPan)';
}

/// The issuer declined the payment, for example for insufficient funds.
final class PaymentDeclined extends PaymentResult {
  /// Creates a declined result.
  const PaymentDeclined({required this.errorCode, this.message});

  /// Why the payment was declined.
  final PosErrorCode errorCode;

  /// Message to show to the operator, if any.
  final String? message;

  @override
  String toString() =>
      'PaymentDeclined(errorCode: ${errorCode.code}, message: $message)';
}

/// The customer cancelled the payment on the terminal.
final class PaymentCancelled extends PaymentResult {
  /// Creates a cancelled result.
  const PaymentCancelled({this.message});

  /// Message to show to the operator, if any.
  final String? message;

  @override
  String toString() => 'PaymentCancelled(message: $message)';
}

/// The terminal did not finish the payment in time.
final class PaymentTimedOut extends PaymentResult {
  /// Creates a timed out result.
  const PaymentTimedOut({this.message});

  /// Message to show to the operator, if any.
  final String? message;

  @override
  String toString() => 'PaymentTimedOut(message: $message)';
}

/// The terminal or its SDK failed during the payment.
final class PaymentFailed extends PaymentResult {
  /// Creates a failed result.
  const PaymentFailed({required this.errorCode, this.message});

  /// What failed.
  final PosErrorCode errorCode;

  /// Message to show to the operator, if any.
  final String? message;

  @override
  String toString() =>
      'PaymentFailed(errorCode: ${errorCode.code}, message: $message)';
}
