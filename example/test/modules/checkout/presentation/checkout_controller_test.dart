import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pos_checkout_demo/app/core/domain/payment_method.dart';
import 'package:pos_checkout_demo/app/modules/checkout/domain/entities/checkout_request.dart';
import 'package:pos_checkout_demo/app/modules/checkout/domain/entities/payment_outcome.dart';
import 'package:pos_checkout_demo/app/modules/checkout/domain/entities/receipt.dart';
import 'package:pos_checkout_demo/app/modules/checkout/domain/entities/terminal_message.dart';
import 'package:pos_checkout_demo/app/modules/checkout/domain/enums/rejection_reason.dart';
import 'package:pos_checkout_demo/app/modules/checkout/domain/exceptions/checkout_exception.dart';
import 'package:pos_checkout_demo/app/modules/checkout/domain/repositories/checkout_repository.dart';
import 'package:pos_checkout_demo/app/modules/checkout/presentation/controller/checkout_controller.dart';
import 'package:pos_checkout_demo/app/modules/checkout/presentation/mobx/checkout_state.dart';
import 'package:pos_checkout_demo/app/modules/checkout/presentation/mobx/checkout_store.dart';

/// Repository that plays the NovaPay timeline: a message every second, then
/// the outcome set in [outcome] (or [error]).
class _NovaPayLikeRepository implements CheckoutRepository {
  final _messages = StreamController<TerminalMessage>.broadcast();
  final requests = <CheckoutRequest>[];
  PaymentOutcome Function(CheckoutRequest request)? outcome;
  CheckoutException? error;

  static const timeline = [
    (TerminalMessageKind.display, 'Insira ou aproxime o cartão'),
    (TerminalMessageKind.cardRead, 'Chip'),
    (TerminalMessageKind.display, 'Digite a senha'),
    (TerminalMessageKind.processing, null),
  ];

  @override
  Stream<TerminalMessage> get messages => _messages.stream;

  @override
  Future<PaymentOutcome> pay(CheckoutRequest request) async {
    requests.add(request);
    final pending = error;
    if (pending != null) throw pending;
    for (final (kind, text) in timeline) {
      await Future<void>.delayed(const Duration(seconds: 1));
      _messages.add(TerminalMessage(
        kind: kind,
        text: text,
        orderId: request.orderId,
        time: DateTime.now(),
      ));
    }
    await Future<void>.delayed(const Duration(seconds: 1));
    return outcome?.call(request) ??
        ApprovedPayment(Receipt(
          request: request,
          transactionId: 'NP-1',
          authorizationCode: 'A1',
          approvedAt: DateTime.now(),
        ));
  }

  /// Sends a message that belongs to another order.
  void sendForeign() => _messages.add(TerminalMessage(
        kind: TerminalMessageKind.display,
        text: 'Not for us',
        orderId: 'OTHER',
        time: DateTime.now(),
      ));

  Future<void> close() => _messages.close();
}

void main() {
  late _NovaPayLikeRepository repository;
  late CheckoutStore store;
  late CheckoutController controller;

  setUp(() {
    repository = _NovaPayLikeRepository();
    store = CheckoutStore();
    controller = CheckoutController(repository, store);
  });

  tearDown(() => repository.close());

  test('starts on an empty form', () {
    expect(store.state, isA<EnteringPayment>());
    expect(store.isProcessing, isFalse);
  });

  group('form validation', () {
    Future<PaymentFormError?> errorFor(String amount,
        {PaymentMethod method = PaymentMethod.debit,
        int installments = 1}) async {
      await controller.submit(
          amountText: amount, method: method, installments: installments);
      return (store.state as EnteringPayment).error;
    }

    test('rejects empty, zero and invalid amounts', () async {
      expect(await errorFor(''), PaymentFormError.invalidAmount);
      expect(await errorFor('0'), PaymentFormError.invalidAmount);
      expect(await errorFor('abc'), PaymentFormError.invalidAmount);
    });

    test('accepts the Brazilian format', () async {
      await controller.submit(
          amountText: '1.234,56', method: PaymentMethod.pix);

      expect(repository.requests.single.amountInCents, 123456);
    });

    test('rejects amounts above the limit', () async {
      expect(await errorFor('100.000,01'), PaymentFormError.amountTooHigh);
    });

    test('rejects installments on debit', () async {
      expect(await errorFor('10', installments: 3),
          PaymentFormError.installmentsNotAllowed);
      expect(repository.requests, isEmpty);
    });
  });

  test('shows the NovaPay messages live, then the receipt', () {
    fakeAsync((async) {
      unawaited(controller.submit(
        amountText: '25,90',
        method: PaymentMethod.credit,
        installments: 3,
      ));
      async.flushMicrotasks();

      final started = store.state as ProcessingPayment;
      expect(started.request.amountInCents, 2590);
      expect(started.request.installments, 3);
      expect(started.messages, isEmpty);
      expect(store.isProcessing, isTrue);

      async.elapse(const Duration(seconds: 1));
      expect((store.state as ProcessingPayment).screenText,
          'Insira ou aproxime o cartão');

      async.elapse(const Duration(seconds: 2));
      final afterPin = store.state as ProcessingPayment;
      expect(afterPin.screenText, 'Digite a senha');
      expect(afterPin.messages.map((m) => m.kind), [
        TerminalMessageKind.display,
        TerminalMessageKind.cardRead,
        TerminalMessageKind.display,
      ]);

      async.elapse(const Duration(seconds: 2));
      final done = store.state as ShowingReceipt;
      expect(done.receipt.request.orderId, startsWith('ORD-'));
      expect(store.isProcessing, isFalse);
    });
  });

  test('ignores messages from another order', () {
    fakeAsync((async) {
      unawaited(controller.submit(amountText: '10', method: PaymentMethod.pix));
      async.flushMicrotasks();

      repository.sendForeign();
      async.flushMicrotasks();

      expect((store.state as ProcessingPayment).messages, isEmpty);
      async.elapse(const Duration(seconds: 5));
    });
  });

  test('a second submit while processing is ignored', () {
    fakeAsync((async) {
      unawaited(controller.submit(amountText: '10', method: PaymentMethod.pix));
      unawaited(controller.submit(amountText: '20', method: PaymentMethod.pix));
      async.elapse(const Duration(seconds: 5));

      expect(repository.requests, hasLength(1));
    });
  });

  test('a rejected payment can be tried again with a new order id', () {
    fakeAsync((async) {
      repository.outcome = (_) => const RejectedPayment(
          RejectionReason.insufficientFunds,
          message: 'Insufficient funds');
      unawaited(
          controller.submit(amountText: '25.05', method: PaymentMethod.debit));
      async.elapse(const Duration(seconds: 5));

      final rejected = store.state as PaymentNotApproved;
      expect(rejected.reason, RejectionReason.insufficientFunds);

      repository.outcome = null;
      unawaited(controller.retry());
      async.flushMicrotasks();
      expect(store.state, isA<ProcessingPayment>());
      async.elapse(const Duration(seconds: 5));

      expect(store.state, isA<ShowingReceipt>());
      expect(repository.requests, hasLength(2));
      expect(repository.requests.last.amountInCents, 2505);
      expect(repository.requests.last.orderId,
          isNot(repository.requests.first.orderId));
    });
  });

  test('a CheckoutException shows the failure and keeps the request', () async {
    repository.error = const CheckoutException(CheckoutFailure.busy);

    await controller.submit(amountText: '10', method: PaymentMethod.debit);

    final failed = store.state as CheckoutFailed;
    expect(failed.failure, CheckoutFailure.busy);
    expect(failed.canRetry, isTrue);
    expect(failed.request.amountInCents, 1000);
  });

  test('retry does nothing when the failure cannot be retried', () async {
    repository.error = const CheckoutException(CheckoutFailure.invalidPayment);
    await controller.submit(amountText: '10', method: PaymentMethod.debit);

    await controller.retry();

    expect(repository.requests, hasLength(1));
  });

  test('newPayment goes back to the form, but not while processing', () {
    fakeAsync((async) {
      unawaited(controller.submit(amountText: '10', method: PaymentMethod.pix));
      async.flushMicrotasks();

      controller.newPayment();
      expect(store.state, isA<ProcessingPayment>());

      async.elapse(const Duration(seconds: 5));
      controller.newPayment();
      expect(store.state, isA<EnteringPayment>());
    });
  });
}
