import 'package:pos_payment_kit/pos_payment_kit.dart';

import '../../../../core/data/models/transaction_record_model.dart';
import '../../../../core/data/transactions_local_datasource.dart';
import '../../../../core/domain/terminal_settings.dart';
import '../../domain/entities/cancellation_outcome.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/enums/cancellation_refusal.dart';
import '../../domain/enums/transaction_status.dart';
import '../../domain/repositories/transactions_repository.dart';
import '../datasources/cancellation_datasource.dart';
import '../models/cancellation_result_model.dart';

/// [TransactionsRepository] on top of the local history and the plugin.
class TransactionsRepositoryImpl implements TransactionsRepository {
  /// Creates the repository.
  TransactionsRepositoryImpl(this._history, this._cancellation);

  final TransactionsLocalDatasource _history;
  final CancellationDatasource _cancellation;

  @override
  Future<List<Transaction>> list() async =>
      [for (final record in await _history.readAll()) _toEntity(record)];

  @override
  Future<Transaction?> find(String id) async {
    final record = await _history.find(id);
    return record == null ? null : _toEntity(record);
  }

  @override
  Future<CancellationOutcome> cancel(String id) async {
    final record = await _history.find(id);
    if (record == null) {
      return const CancellationRefused(CancellationRefusal.notFound);
    }
    // The history already knows it: no need to ask the terminal.
    if (record.status == TransactionRecordModel.cancelled) {
      return const CancellationRefused(CancellationRefusal.alreadyCancelled);
    }

    final CancellationResultModel result;
    try {
      result = await _cancellation.cancel(id);
    } on PosPaymentException catch (error) {
      return CancellationRefused(_refusalFor(error.code.code));
    }

    if (result.cancelled) {
      final updated = record.cancelledOn(DateTime.now());
      await _history.save(updated);
      return TransactionCancelled(_toEntity(updated));
    }
    final refusal = _refusalFor(result.errorCode);
    if (refusal == CancellationRefusal.alreadyCancelled) {
      // The terminal already cancelled it: keep the history in line.
      await _history.save(record.cancelledOn(DateTime.now()));
    }
    return CancellationRefused(refusal);
  }

  static CancellationRefusal _refusalFor(String? errorCode) =>
      switch (errorCode) {
        'TRANSACTION_NOT_FOUND' => CancellationRefusal.notFound,
        'ALREADY_CANCELLED' => CancellationRefusal.alreadyCancelled,
        'GATEWAY_BUSY' => CancellationRefusal.busy,
        'TIMEOUT' => CancellationRefusal.timedOut,
        _ => CancellationRefusal.terminalError,
      };

  static Transaction _toEntity(TransactionRecordModel record) => Transaction(
        id: record.transactionId,
        orderId: record.orderId,
        amountInCents: record.amountInCents,
        methodLabel: switch (record.method) {
          'credit' => 'Credit',
          'debit' => 'Debit',
          'voucher' => 'Voucher',
          'pix' => 'Pix',
          final other => other,
        },
        installments: record.installments,
        authorizationCode: record.authorizationCode,
        gatewayLabel:
            Gateway.values.asNameMap()[record.gateway]?.label ?? record.gateway,
        approvedAt: DateTime.fromMillisecondsSinceEpoch(record.approvedAt),
        status: record.status == TransactionRecordModel.cancelled
            ? TransactionStatus.cancelled
            : TransactionStatus.approved,
        cardBrand: record.cardBrand,
        maskedPan: record.maskedPan,
        cancelledAt: record.cancelledAt == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(record.cancelledAt!),
      );
}
