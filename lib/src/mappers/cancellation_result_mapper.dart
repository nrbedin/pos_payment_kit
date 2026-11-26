import '../domain/cancellation_result.dart';
import '../domain/pos_error_code.dart';
import 'map_reader.dart';

/// Reads the map returned by the `cancel` method.
abstract final class CancellationResultMapper {
  /// Returns the result in [map]. Throws a [FormatException] when the map
  /// is not a valid result.
  static CancellationResult fromMap(Map<Object?, Object?> map) {
    final status = map.requireField<String>('status');
    final message = map.optionalField<String>('message');
    return switch (status) {
      'cancelled' => CancellationSucceeded(message: message),
      'rejected' => CancellationRejected(
          errorCode:
              PosErrorCode.fromCode(map.optionalField<String>('errorCode')),
          message: message,
        ),
      _ => throw FormatException('Unknown cancellation status "$status"'),
    };
  }
}
