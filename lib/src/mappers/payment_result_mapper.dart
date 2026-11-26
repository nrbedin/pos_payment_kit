import '../domain/payment_result.dart';
import '../domain/pos_error_code.dart';
import 'map_reader.dart';

/// Reads the map returned by the `pay` method.
abstract final class PaymentResultMapper {
  /// Returns the result in [map]. Throws a [FormatException] when the map
  /// is not a valid result.
  static PaymentResult fromMap(Map<Object?, Object?> map) {
    final status = map.requireField<String>('status');
    final message = map.optionalField<String>('message');
    return switch (status) {
      'approved' => PaymentApproved(
          transactionId: map.requireField<String>('transactionId'),
          authorizationCode: map.requireField<String>('authorizationCode'),
          cardBrand: map.optionalField<String>('cardBrand'),
          maskedPan: map.optionalField<String>('maskedPan'),
        ),
      'declined' => PaymentDeclined(
          errorCode: _errorCode(map, fallback: PosErrorCode.declined),
          message: message,
        ),
      'cancelled' => PaymentCancelled(message: message),
      'timedOut' => PaymentTimedOut(message: message),
      'failed' => PaymentFailed(
          errorCode: _errorCode(map, fallback: PosErrorCode.terminalError),
          message: message,
        ),
      _ => throw FormatException('Unknown payment status "$status"'),
    };
  }

  static PosErrorCode _errorCode(
    Map<Object?, Object?> map, {
    required PosErrorCode fallback,
  }) {
    final code = map.optionalField<String>('errorCode');
    return code == null ? fallback : PosErrorCode.fromCode(code);
  }
}
