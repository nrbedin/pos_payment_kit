import 'package:pos_payment_kit/pos_payment_kit.dart' as pos;

/// Result of a cancellation as the plugin returned it, in a form that can
/// be saved as JSON.
class CancellationResultModel {
  /// Creates the model.
  const CancellationResultModel({
    required this.cancelled,
    this.errorCode,
    this.message,
  });

  /// Model of a plugin result.
  factory CancellationResultModel.fromPlugin(pos.CancellationResult result) =>
      switch (result) {
        pos.CancellationSucceeded(:final message) =>
          CancellationResultModel(cancelled: true, message: message),
        pos.CancellationRejected(:final errorCode, :final message) =>
          CancellationResultModel(
            cancelled: false,
            errorCode: errorCode.code,
            message: message,
          ),
      };

  /// Reads a model saved with [toJson].
  factory CancellationResultModel.fromJson(Map<String, Object?> json) =>
      CancellationResultModel(
        cancelled: json['cancelled']! as bool,
        errorCode: json['errorCode'] as String?,
        message: json['message'] as String?,
      );

  final bool cancelled;

  /// Plugin error code (`TRANSACTION_NOT_FOUND`...), when not cancelled.
  final String? errorCode;
  final String? message;

  Map<String, Object?> toJson() => {
        'cancelled': cancelled,
        if (errorCode != null) 'errorCode': errorCode,
        if (message != null) 'message': message,
      };
}
