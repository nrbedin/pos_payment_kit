import 'package:pos_payment_kit/pos_payment_kit.dart';

import '../../domain/entities/checkout_request.dart';
import '../../domain/entities/payment_outcome.dart';
import '../../domain/entities/terminal_message.dart';
import '../../domain/exceptions/checkout_exception.dart';
import '../../domain/repositories/checkout_repository.dart';
import '../datasources/payment_datasource.dart';
import '../models/payment_request_model.dart';

/// [CheckoutRepository] on top of the [PaymentDatasource]. Turns plugin
/// results into domain outcomes and plugin errors into
/// [CheckoutException]s.
class CheckoutRepositoryImpl implements CheckoutRepository {
  /// Creates the repository.
  CheckoutRepositoryImpl(this._datasource);

  final PaymentDatasource _datasource;

  @override
  Future<PaymentOutcome> pay(CheckoutRequest request) async {
    try {
      final result =
          await _datasource.pay(PaymentRequestModel.fromEntity(request));
      return result.toOutcome(request, DateTime.now());
    } on PosPaymentException catch (error) {
      throw _toCheckoutException(error);
    } on ArgumentError catch (error) {
      throw CheckoutException('Invalid payment: ${error.message}',
          canRetry: false);
    }
  }

  @override
  Stream<TerminalMessage> get messages =>
      _datasource.messages.map((model) => model.toEntity());

  static CheckoutException _toCheckoutException(PosPaymentException error) =>
      switch (error.code) {
        PosErrorCode.gatewayBusy => const CheckoutException(
            'The terminal is busy with another operation. Wait a moment.'),
        PosErrorCode.notInitialized ||
        PosErrorCode.unknownGateway ||
        PosErrorCode.terminalError =>
          const CheckoutException(
              'The terminal is not ready. Check it in Settings.'),
        PosErrorCode.invalidArgument => CheckoutException(
            'Invalid payment: ${error.message ?? 'check the values'}',
            canRetry: false,
          ),
        _ => CheckoutException(
            'Something went wrong with the terminal (${error.code.code}).'),
      };
}
