import '../enums/transaction_status.dart';

/// An approved payment in the history.
class Transaction {
  /// Creates the transaction.
  const Transaction({
    required this.id,
    required this.orderId,
    required this.amountInCents,
    required this.methodLabel,
    required this.installments,
    required this.authorizationCode,
    required this.gatewayLabel,
    required this.approvedAt,
    required this.status,
    this.cardBrand,
    this.maskedPan,
    this.cancelledAt,
  });

  /// Gateway transaction id, used to cancel it.
  final String id;
  final String orderId;
  final int amountInCents;

  /// Payment method, ready to show (for example "Credit").
  final String methodLabel;
  final int installments;
  final String authorizationCode;

  /// Gateway that approved it, ready to show (for example "NovaPay").
  final String gatewayLabel;
  final DateTime approvedAt;
  final TransactionStatus status;
  final String? cardBrand;
  final String? maskedPan;
  final DateTime? cancelledAt;

  /// Whether it can still be cancelled.
  bool get canCancel => status == TransactionStatus.approved;
}
