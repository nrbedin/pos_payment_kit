import 'package:flutter_test/flutter_test.dart';
import 'package:pos_checkout_demo/app/core/data/app_language_storage.dart';
import 'package:pos_checkout_demo/app/core/data/models/transaction_record_model.dart';
import 'package:pos_checkout_demo/app/core/data/terminal_datasource.dart';
import 'package:pos_checkout_demo/app/core/data/terminal_settings_storage.dart';
import 'package:pos_checkout_demo/app/core/data/transactions_local_datasource.dart';
import 'package:pos_checkout_demo/app/core/domain/payment_method.dart';
import 'package:pos_checkout_demo/app/core/domain/terminal_settings.dart';
import 'package:pos_checkout_demo/app/modules/transactions/data/datasources/cancellation_datasource.dart';
import 'package:pos_checkout_demo/app/modules/transactions/data/models/cancellation_result_model.dart';
import 'package:pos_checkout_demo/app/modules/transactions/data/repositories/transactions_repository_impl.dart';
import 'package:pos_checkout_demo/app/modules/transactions/domain/entities/cancellation_outcome.dart';
import 'package:pos_checkout_demo/app/modules/transactions/domain/enums/cancellation_refusal.dart';
import 'package:pos_checkout_demo/app/modules/transactions/domain/enums/transaction_status.dart';
import 'package:pos_payment_kit/pos_payment_kit.dart' as pos;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../fakes/fake_pos_platform.dart';
import '../../../fakes/records.dart';

/// Cancellation datasource that returns a canned result or throws.
class _FakeCancellation implements CancellationDatasource {
  CancellationResultModel result =
      const CancellationResultModel(cancelled: true);
  Object? error;
  final calls = <String>[];

  @override
  Future<CancellationResultModel> cancel(String transactionId) async {
    calls.add(transactionId);
    final pending = error;
    if (pending != null) throw pending;
    return result;
  }
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('CancellationResultModel', () {
    test('reads plugin results and survives a JSON round trip', () {
      final done = CancellationResultModel.fromPlugin(
          const pos.CancellationSucceeded(message: 'Done'));
      expect(done.toJson(), {'cancelled': true, 'message': 'Done'});

      final refused = CancellationResultModel.fromJson(
        CancellationResultModel.fromPlugin(const pos.CancellationRejected(
                errorCode: pos.PosErrorCode.alreadyCancelled))
            .toJson(),
      );
      expect(refused.cancelled, isFalse);
      expect(refused.errorCode, 'ALREADY_CANCELLED');
    });
  });

  group('PosCancellationDatasource', () {
    test('starts the terminal, then cancels', () async {
      final platform = FakePosPlatform(stepDelay: Duration.zero);
      addTearDown(platform.close);
      final kit = pos.PosPaymentKit(platform: platform);
      final datasource = PosCancellationDatasource(
        kit,
        TerminalDatasource(
            kit, TerminalSettingsStorage(), AppLanguageStorage()),
      );

      final result = await datasource.cancel('NP-404');

      expect(platform.initializeCalls, hasLength(1));
      expect(platform.cancelRequests, ['NP-404']);
      expect(result.cancelled, isFalse);
      expect(result.errorCode, 'TRANSACTION_NOT_FOUND');
    });
  });

  group('TransactionsRepositoryImpl', () {
    late TransactionsLocalDatasource history;
    late _FakeCancellation cancellation;
    late TransactionsRepositoryImpl repository;

    setUp(() async {
      history = TransactionsLocalDatasource();
      cancellation = _FakeCancellation();
      repository = TransactionsRepositoryImpl(history, cancellation);
      await history.save(record('NP-1'));
    });

    test('lists and finds transactions', () async {
      final transaction = (await repository.list()).single;

      expect(transaction.id, 'NP-1');
      expect(transaction.method, PaymentMethod.credit);
      expect(transaction.gateway, Gateway.novaPay);
      expect(transaction.status, TransactionStatus.approved);
      expect(transaction.canCancel, isTrue);
      expect(await repository.find('NP-9'), isNull);
    });

    test('a cancellation marks the transaction as cancelled', () async {
      final outcome = await repository.cancel('NP-1');

      final cancelled = (outcome as TransactionCancelled).transaction;
      expect(cancelled.status, TransactionStatus.cancelled);
      expect(cancelled.cancelledAt, isNotNull);
      expect((await history.find('NP-1'))!.status,
          TransactionRecordModel.cancelled);
    });

    test('a cancelled transaction is refused without asking the terminal',
        () async {
      await repository.cancel('NP-1');
      cancellation.calls.clear();

      final outcome = await repository.cancel('NP-1');

      expect((outcome as CancellationRefused).reason,
          CancellationRefusal.alreadyCancelled);
      expect(cancellation.calls, isEmpty);
    });

    test('maps the terminal refusals', () async {
      Future<CancellationRefusal> refusalFor(String code) async {
        cancellation.result =
            CancellationResultModel(cancelled: false, errorCode: code);
        return ((await repository.cancel('NP-1')) as CancellationRefused)
            .reason;
      }

      expect(await refusalFor('TRANSACTION_NOT_FOUND'),
          CancellationRefusal.notFound);
      expect(await refusalFor('GATEWAY_BUSY'), CancellationRefusal.busy);
      expect(await refusalFor('TIMEOUT'), CancellationRefusal.timedOut);
      expect(await refusalFor('TERMINAL_ERROR'),
          CancellationRefusal.terminalError);
      expect((await history.find('NP-1'))!.status,
          TransactionRecordModel.approved);
    });

    test('ALREADY_CANCELLED from the terminal updates the history', () async {
      cancellation.result = const CancellationResultModel(
          cancelled: false, errorCode: 'ALREADY_CANCELLED');

      final outcome = await repository.cancel('NP-1');

      expect((outcome as CancellationRefused).reason,
          CancellationRefusal.alreadyCancelled);
      expect((await history.find('NP-1'))!.status,
          TransactionRecordModel.cancelled);
    });

    test('plugin errors become refusals', () async {
      cancellation.error =
          const pos.PosPaymentException(pos.PosErrorCode.gatewayBusy);

      final outcome = await repository.cancel('NP-1');

      expect((outcome as CancellationRefused).reason, CancellationRefusal.busy);
    });

    test('an id that is not in the history is not found', () async {
      final outcome = await repository.cancel('NP-9');

      expect((outcome as CancellationRefused).reason,
          CancellationRefusal.notFound);
      expect(cancellation.calls, isEmpty);
    });
  });
}
