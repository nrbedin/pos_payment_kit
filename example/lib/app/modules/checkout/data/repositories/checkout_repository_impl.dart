import 'package:flutter/foundation.dart';
import 'package:pos_payment_kit/pos_payment_kit.dart';

import '../../../../core/data/models/transaction_record_model.dart';
import '../../../../core/data/terminal_datasource.dart';
import '../../../../core/data/transactions_local_datasource.dart';
import '../../domain/entities/checkout_request.dart';
import '../../domain/entities/payment_outcome.dart';
import '../../domain/entities/receipt.dart';
import '../../domain/entities/terminal_message.dart';
import '../../domain/exceptions/checkout_exception.dart';
import '../../domain/repositories/checkout_repository.dart';
import '../datasources/payment_datasource.dart';
import '../models/payment_request_model.dart';

/// [CheckoutRepository] on top of the [PaymentDatasource]. Turns plugin
/// results into domain outcomes and plugin errors into
/// [CheckoutException]s, and saves every approved payment in the local
/// history.
class CheckoutRepositoryImpl implements CheckoutRepository {
  /// Creates the repository.
  CheckoutRepositoryImpl(this._datasource, this._history, this._terminal);

  final PaymentDatasource _datasource;
  final TransactionsLocalDatasource _history;
  final TerminalDatasource _terminal;

  @override
  Future<PaymentOutcome> pay(CheckoutRequest request) async {
    final PaymentOutcome outcome;
    try {
      final result =
          await _datasource.pay(PaymentRequestModel.fromEntity(request));
      outcome = result.toOutcome(request, DateTime.now());
    } on PosPaymentException catch (error) {
      throw _toCheckoutException(error);
    } on ArgumentError catch (error) {
      throw CheckoutException('Invalid payment: ${error.message}',
          canRetry: false);
    }
    if (outcome is ApprovedPayment) await _saveToHistory(outcome.receipt);
    return outcome;
  }

  @override
  Stream<TerminalMessage> get messages =>
      _datasource.messages.map((model) => model.toEntity());

  /// The payment is approved even if the history cannot be written, so a
  /// failure here is only logged.
  Future<void> _saveToHistory(Receipt receipt) async {
    final request = receipt.request;
    try {
      await _history.save(TransactionRecordModel(
        transactionId: receipt.transactionId,
        orderId: request.orderId,
        amountInCents: request.amountInCents,
        method: request.method.name,
        installments: request.installments,
        authorizationCode: receipt.authorizationCode,
        gateway: _terminal.settings.gateway.name,
        approvedAt: receipt.approvedAt.millisecondsSinceEpoch,
        cardBrand: receipt.cardBrand,
        maskedPan: receipt.maskedPan,
      ));
    } on Exception catch (error) {
      debugPrint('Could not save ${receipt.transactionId}: $error');
    }
  }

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
