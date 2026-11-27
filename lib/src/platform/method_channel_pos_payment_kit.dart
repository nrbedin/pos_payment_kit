import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../domain/cancellation_result.dart';
import '../domain/gateway_type.dart';
import '../domain/payment_event.dart';
import '../domain/payment_request.dart';
import '../domain/payment_result.dart';
import '../domain/pos_payment_exception.dart';
import '../domain/terminal_language.dart';
import '../domain/terminal_status.dart';
import '../mappers/cancellation_result_mapper.dart';
import '../mappers/map_reader.dart';
import '../mappers/payment_event_mapper.dart';
import '../mappers/payment_request_mapper.dart';
import '../mappers/payment_result_mapper.dart';
import '../mappers/pos_payment_exception_mapper.dart';
import '../mappers/terminal_status_mapper.dart';
import 'pos_payment_kit_platform.dart';

/// [PosPaymentKitPlatform] that talks to the native side through a
/// [MethodChannel] (commands) and an [EventChannel] (terminal messages).
///
/// Every error that leaves this class is a [PosPaymentException]:
/// a [PlatformException] keeps its native code, and a response in an
/// unexpected format becomes `INVALID_RESPONSE`.
class MethodChannelPosPaymentKit extends PosPaymentKitPlatform {
  /// Channel for commands.
  @visibleForTesting
  static const methodChannel = MethodChannel('dev.nrbedin/pos_payment_kit');

  /// Channel for terminal messages.
  @visibleForTesting
  static const eventChannel =
      EventChannel('dev.nrbedin/pos_payment_kit/events');

  Stream<PaymentEvent>? _events;

  @override
  Future<void> initialize({
    required GatewayType gateway,
    required String terminalId,
    required Duration paymentTimeout,
    required TerminalLanguage language,
  }) =>
      _invoke('initialize', {
        'gateway': gateway.name,
        'terminalId': terminalId,
        'timeoutMs': paymentTimeout.inMilliseconds,
        'language': language.code,
      });

  @override
  Future<PaymentResult> pay(PaymentRequest request) => _invokeAndRead(
        'pay',
        PaymentRequestMapper.toMap(request),
        PaymentResultMapper.fromMap,
      );

  @override
  Future<CancellationResult> cancel(String transactionId) => _invokeAndRead(
        'cancel',
        {'transactionId': transactionId},
        CancellationResultMapper.fromMap,
      );

  @override
  Future<TerminalStatus> getStatus() =>
      _invokeAndRead('getStatus', null, TerminalStatusMapper.fromMap);

  @override
  Future<void> dispose() => _invoke('dispose');

  /// One broadcast stream shared by all listeners. The native side starts
  /// sending events when the first listener subscribes.
  @override
  Stream<PaymentEvent> get events => _events ??= eventChannel
      .receiveBroadcastStream()
      .transform(StreamTransformer<dynamic, PaymentEvent>.fromHandlers(
        handleData: (data, sink) {
          try {
            sink.add(PaymentEventMapper.fromMap(asChannelMap(data)));
          } on FormatException catch (error) {
            sink.addError(PosPaymentExceptionMapper.fromFormatException(error));
          }
        },
        handleError: (error, stackTrace, sink) {
          sink.addError(
            error is PlatformException
                ? PosPaymentExceptionMapper.fromPlatformException(error)
                : error,
            stackTrace,
          );
        },
      ));

  Future<Object?> _invoke(String method, [Object? arguments]) async {
    try {
      return await methodChannel.invokeMethod<Object?>(method, arguments);
    } on PlatformException catch (error) {
      throw PosPaymentExceptionMapper.fromPlatformException(error);
    }
  }

  Future<T> _invokeAndRead<T>(
    String method,
    Object? arguments,
    T Function(Map<Object?, Object?> map) read,
  ) async {
    final response = await _invoke(method, arguments);
    try {
      return read(asChannelMap(response));
    } on FormatException catch (error) {
      throw PosPaymentExceptionMapper.fromFormatException(error);
    }
  }
}
