/// An approved payment as saved in the local history.
///
/// Written by the checkout module and read by the transactions module, so it
/// lives in core. All values are plain JSON types.
class TransactionRecordModel {
  /// Creates the record.
  const TransactionRecordModel({
    required this.transactionId,
    required this.orderId,
    required this.amountInCents,
    required this.method,
    required this.installments,
    required this.authorizationCode,
    required this.gateway,
    required this.approvedAt,
    this.status = approved,
    this.cardBrand,
    this.maskedPan,
    this.cancelledAt,
  });

  /// Reads a record saved with [toJson].
  factory TransactionRecordModel.fromJson(Map<String, Object?> json) =>
      TransactionRecordModel(
        transactionId: json['transactionId']! as String,
        orderId: json['orderId']! as String,
        amountInCents: json['amountInCents']! as int,
        method: json['method']! as String,
        installments: json['installments']! as int,
        authorizationCode: json['authorizationCode']! as String,
        gateway: json['gateway']! as String,
        approvedAt: json['approvedAt']! as int,
        status: json['status']! as String,
        cardBrand: json['cardBrand'] as String?,
        maskedPan: json['maskedPan'] as String?,
        cancelledAt: json['cancelledAt'] as int?,
      );

  static const approved = 'approved';
  static const cancelled = 'cancelled';

  /// Gateway id; unique in the history.
  final String transactionId;
  final String orderId;
  final int amountInCents;

  /// Payment method name (`credit`, `debit`, `voucher`, `pix`).
  final String method;
  final int installments;
  final String authorizationCode;

  /// Gateway name (`simPay`, `novaPay`).
  final String gateway;

  /// Milliseconds since the epoch.
  final int approvedAt;

  /// [approved] or [cancelled].
  final String status;
  final String? cardBrand;
  final String? maskedPan;

  /// Milliseconds since the epoch, when cancelled.
  final int? cancelledAt;

  Map<String, Object?> toJson() => {
        'transactionId': transactionId,
        'orderId': orderId,
        'amountInCents': amountInCents,
        'method': method,
        'installments': installments,
        'authorizationCode': authorizationCode,
        'gateway': gateway,
        'approvedAt': approvedAt,
        'status': status,
        if (cardBrand != null) 'cardBrand': cardBrand,
        if (maskedPan != null) 'maskedPan': maskedPan,
        if (cancelledAt != null) 'cancelledAt': cancelledAt,
      };

  /// Copy marked as cancelled at [time].
  TransactionRecordModel cancelledOn(DateTime time) => TransactionRecordModel(
        transactionId: transactionId,
        orderId: orderId,
        amountInCents: amountInCents,
        method: method,
        installments: installments,
        authorizationCode: authorizationCode,
        gateway: gateway,
        approvedAt: approvedAt,
        status: cancelled,
        cardBrand: cardBrand,
        maskedPan: maskedPan,
        cancelledAt: time.millisecondsSinceEpoch,
      );
}
