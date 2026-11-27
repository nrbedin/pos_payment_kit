import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:pos_checkout_demo/app/core/domain/payment_method.dart';
import 'package:pos_checkout_demo/app/core/domain/terminal_settings.dart';
import 'package:pos_checkout_demo/app/modules/transactions/domain/entities/cancellation_outcome.dart';
import 'package:pos_checkout_demo/app/modules/transactions/domain/entities/transaction.dart';
import 'package:pos_checkout_demo/app/modules/transactions/domain/enums/cancellation_refusal.dart';
import 'package:pos_checkout_demo/app/modules/transactions/domain/enums/transaction_status.dart';
import 'package:pos_checkout_demo/app/modules/transactions/domain/repositories/transactions_repository.dart';
import 'package:pos_checkout_demo/app/modules/transactions/presentation/controller/transactions_controller.dart';
import 'package:pos_checkout_demo/app/modules/transactions/presentation/mobx/transactions_state.dart';
import 'package:pos_checkout_demo/app/modules/transactions/presentation/mobx/transactions_store.dart';

Transaction transaction(String id,
        {TransactionStatus status = TransactionStatus.approved}) =>
    Transaction(
      id: id,
      orderId: 'ORD-$id',
      amountInCents: 2590,
      method: PaymentMethod.credit,
      installments: 1,
      authorizationCode: 'A1',
      gateway: Gateway.novaPay,
      approvedAt: DateTime(2026, 11, 26),
      status: status,
    );

/// Repository with an in-memory list. A cancellation waits for the test to
/// complete [pendingCancel], so the test sees the "in progress" state.
class _FakeRepository implements TransactionsRepository {
  List<Transaction> items = [];
  Object? listError;
  Completer<CancellationOutcome>? pendingCancel;
  var cancelCalls = 0;

  @override
  Future<List<Transaction>> list() async {
    final error = listError;
    if (error != null) throw error;
    return items;
  }

  @override
  Future<Transaction?> find(String id) async {
    for (final item in items) {
      if (item.id == id) return item;
    }
    return null;
  }

  @override
  Future<CancellationOutcome> cancel(String id) {
    cancelCalls++;
    return (pendingCancel = Completer()).future;
  }
}

void main() {
  late _FakeRepository repository;
  late TransactionsStore store;
  late TransactionsController controller;

  setUp(() {
    repository = _FakeRepository();
    store = TransactionsStore();
    controller = TransactionsController(repository, store);
  });

  group('history', () {
    test('empty, loaded and failed', () async {
      await controller.loadHistory();
      expect(store.history, isA<HistoryEmpty>());

      repository.items = [transaction('NP-1'), transaction('NP-2')];
      await controller.loadHistory();
      expect((store.history as HistoryLoaded).transactions, hasLength(2));

      repository.listError = Exception('disk');
      await controller.loadHistory();
      expect(store.history, isA<HistoryFailed>());
    });
  });

  group('detail', () {
    test('loads the transaction or shows not found', () async {
      repository.items = [transaction('NP-1')];

      await controller.openDetail('NP-1');
      expect((store.detail as DetailLoaded).transaction.id, 'NP-1');
      expect(store.cancellation, isA<CancellationIdle>());

      await controller.openDetail('NP-9');
      expect(store.detail, isA<DetailNotFound>());
    });
  });

  group('cancellation', () {
    setUp(() async {
      repository.items = [transaction('NP-1')];
      await controller.openDetail('NP-1');
    });

    test('in progress, then done with the new status', () async {
      final future = controller.cancelTransaction();
      expect(store.cancellation, isA<CancellationInProgress>());
      expect(store.isCancelling, isTrue);

      final cancelled =
          transaction('NP-1', status: TransactionStatus.cancelled);
      repository.items = [cancelled];
      repository.pendingCancel!.complete(TransactionCancelled(cancelled));
      await future;

      expect(store.cancellation, isA<CancellationDone>());
      expect(store.isCancelling, isFalse);
      expect((store.detail as DetailLoaded).transaction.status,
          TransactionStatus.cancelled);
      expect(
        (store.history as HistoryLoaded).transactions.single.status,
        TransactionStatus.cancelled,
      );
    });

    test('a second tap while cancelling is ignored', () async {
      final first = controller.cancelTransaction();
      await controller.cancelTransaction();

      expect(repository.cancelCalls, 1);
      repository.pendingCancel!
          .complete(const CancellationRefused(CancellationRefusal.timedOut));
      await first;
    });

    test('a refusal shows its reason', () async {
      final future = controller.cancelTransaction();
      repository.pendingCancel!
          .complete(const CancellationRefused(CancellationRefusal.notFound));
      await future;

      final failed = store.cancellation as CancellationFailed;
      expect(failed.reason, CancellationRefusal.notFound);
      expect(failed.reason.canRetry, isFalse);
    });

    test('an error from the repository is a terminal error', () async {
      final future = controller.cancelTransaction();
      repository.pendingCancel!.completeError(Exception('boom'));
      await future;

      expect((store.cancellation as CancellationFailed).reason,
          CancellationRefusal.terminalError);
    });

    test('a cancelled transaction cannot be cancelled again', () async {
      repository.items = [
        transaction('NP-1', status: TransactionStatus.cancelled)
      ];
      await controller.openDetail('NP-1');

      await controller.cancelTransaction();

      expect(repository.cancelCalls, 0);
      expect(store.cancellation, isA<CancellationIdle>());
    });
  });
}
