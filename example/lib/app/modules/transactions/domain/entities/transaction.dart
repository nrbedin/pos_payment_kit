import '../../../../core/domain/payment_method.dart';
import '../../../../core/domain/terminal_settings.dart';
import '../enums/transaction_status.dart';

/// An approved payment in the history.
class Transaction {
  /// Creates the transaction.
  const Transaction({
    required this.id,
    required this.orderId,
    required this.amountInCents,
    required this.method,
    required this.installments,
    required this.authorizationCode,
    this.gateway,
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

  final PaymentMethod method;
  final int installments;
  final String authorizationCode;

  /// Gateway that approved it. Null when the saved name is unknown.
  final Gateway? gateway;
  final DateTime approvedAt;
  final TransactionStatus status;
  final String? cardBrand;
  final String? maskedPan;
  final DateTime? cancelledAt;

  /// Whether it can still be cancelled.
  bool get canCancel => status == TransactionStatus.approved;
}
