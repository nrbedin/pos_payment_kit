import 'checkout_request.dart';

/// Proof of an approved payment.
class Receipt {
  /// Creates the receipt.
  const Receipt({
    required this.request,
    required this.transactionId,
    required this.authorizationCode,
    required this.approvedAt,
    this.cardBrand,
    this.maskedPan,
  });

  /// Payment that was approved.
  final CheckoutRequest request;

  /// Gateway id of the transaction, used to cancel it.
  final String transactionId;

  /// Authorization code from the issuer.
  final String authorizationCode;

  /// When the app got the approval.
  final DateTime approvedAt;

  /// Card brand. Null for Pix.
  final String? cardBrand;

  /// Masked card number. Null for Pix.
  final String? maskedPan;
}
