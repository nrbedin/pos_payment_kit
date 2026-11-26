import 'package:pos_payment_kit/pos_payment_kit.dart' as pos;

import '../../domain/entities/checkout_request.dart';
import '../../domain/entities/payment_outcome.dart';
import '../../domain/entities/receipt.dart';
import '../../domain/enums/rejection_reason.dart';

/// Result of a payment as the plugin returned it, in a flat form that can be
/// saved as JSON.
class PaymentResultModel {
  /// Creates the model.
  const PaymentResultModel({
    required this.status,
    this.transactionId,
    this.authorizationCode,
    this.cardBrand,
    this.maskedPan,
    this.errorCode,
    this.message,
  });

  /// Model of a plugin result.
  factory PaymentResultModel.fromPlugin(pos.PaymentResult result) =>
      switch (result) {
        pos.PaymentApproved() => PaymentResultModel(
            status: approved,
            transactionId: result.transactionId,
            authorizationCode: result.authorizationCode,
            cardBrand: result.cardBrand,
            maskedPan: result.maskedPan,
          ),
        pos.PaymentDeclined() => PaymentResultModel(
            status: declined,
            errorCode: result.errorCode.code,
            message: result.message,
          ),
        pos.PaymentCancelled() =>
          PaymentResultModel(status: cancelled, message: result.message),
        pos.PaymentTimedOut() =>
          PaymentResultModel(status: timedOut, message: result.message),
        pos.PaymentFailed() => PaymentResultModel(
            status: failed,
            errorCode: result.errorCode.code,
            message: result.message,
          ),
      };

  /// Reads a model saved with [toJson].
  factory PaymentResultModel.fromJson(Map<String, Object?> json) =>
      PaymentResultModel(
        status: json['status']! as String,
        transactionId: json['transactionId'] as String?,
        authorizationCode: json['authorizationCode'] as String?,
        cardBrand: json['cardBrand'] as String?,
        maskedPan: json['maskedPan'] as String?,
        errorCode: json['errorCode'] as String?,
        message: json['message'] as String?,
      );

  static const approved = 'approved';
  static const declined = 'declined';
  static const cancelled = 'cancelled';
  static const timedOut = 'timedOut';
  static const failed = 'failed';

  final String status;
  final String? transactionId;
  final String? authorizationCode;
  final String? cardBrand;
  final String? maskedPan;
  final String? errorCode;
  final String? message;

  Map<String, Object?> toJson() => {
        'status': status,
        if (transactionId != null) 'transactionId': transactionId,
        if (authorizationCode != null) 'authorizationCode': authorizationCode,
        if (cardBrand != null) 'cardBrand': cardBrand,
        if (maskedPan != null) 'maskedPan': maskedPan,
        if (errorCode != null) 'errorCode': errorCode,
        if (message != null) 'message': message,
      };

  /// Outcome of [request] for the domain. [approvedAt] is used when it was
  /// approved.
  PaymentOutcome toOutcome(CheckoutRequest request, DateTime approvedAt) {
    if (status == approved) {
      return ApprovedPayment(Receipt(
        request: request,
        transactionId: transactionId ?? '',
        authorizationCode: authorizationCode ?? '',
        approvedAt: approvedAt,
        cardBrand: cardBrand,
        maskedPan: maskedPan,
      ));
    }
    final reason = switch (status) {
      declined when errorCode == pos.PosErrorCode.insufficientFunds.code =>
        RejectionReason.insufficientFunds,
      declined => RejectionReason.declined,
      cancelled => RejectionReason.cancelledByCustomer,
      timedOut => RejectionReason.timedOut,
      _ => RejectionReason.terminalError,
    };
    return RejectedPayment(reason, message: message);
  }
}
