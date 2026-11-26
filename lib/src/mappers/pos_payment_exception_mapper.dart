import 'package:flutter/services.dart';

import '../domain/pos_error_code.dart';
import '../domain/pos_payment_exception.dart';

/// Turns errors from the platform channel into [PosPaymentException]s.
abstract final class PosPaymentExceptionMapper {
  /// Maps a native error. Its code becomes a [PosErrorCode].
  static PosPaymentException fromPlatformException(PlatformException error) =>
      PosPaymentException(
        PosErrorCode.fromCode(error.code),
        message: error.message,
        rawCode: error.code,
      );

  /// Maps a response that could not be read.
  static PosPaymentException fromFormatException(FormatException error) =>
      PosPaymentException(
        PosErrorCode.invalidResponse,
        message: error.message,
      );
}
