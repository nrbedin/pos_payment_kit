import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:pos_checkout_demo/app/core/data/app_language_storage.dart';
import 'package:pos_checkout_demo/app/core/data/terminal_datasource.dart';
import 'package:pos_checkout_demo/app/core/data/terminal_settings_storage.dart';
import 'package:pos_checkout_demo/app/core/data/transactions_local_datasource.dart';
import 'package:pos_checkout_demo/app/core/domain/payment_method.dart';
import 'package:pos_checkout_demo/app/modules/checkout/data/datasources/payment_datasource.dart';
import 'package:pos_checkout_demo/app/modules/checkout/data/models/payment_request_model.dart';
import 'package:pos_checkout_demo/app/modules/checkout/data/models/payment_result_model.dart';
import 'package:pos_checkout_demo/app/modules/checkout/data/models/terminal_message_model.dart';
import 'package:pos_checkout_demo/app/modules/checkout/data/repositories/checkout_repository_impl.dart';
import 'package:pos_checkout_demo/app/modules/checkout/domain/entities/checkout_request.dart';
import 'package:pos_checkout_demo/app/modules/checkout/domain/entities/payment_outcome.dart';
import 'package:pos_checkout_demo/app/modules/checkout/domain/entities/terminal_message.dart';
import 'package:pos_checkout_demo/app/modules/checkout/domain/enums/rejection_reason.dart';
import 'package:pos_checkout_demo/app/modules/checkout/domain/exceptions/checkout_exception.dart';
import 'package:pos_payment_kit/pos_payment_kit.dart' as pos;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../fakes/fake_pos_platform.dart';

const _request = CheckoutRequest(
  orderId: 'ORD-1',
  amountInCents: 2590,
  method: PaymentMethod.credit,
  installments: 3,
);

/// Datasource that returns a canned result or throws.
class _FakeDatasource implements PaymentDatasource {
  PaymentResultModel result =
      const PaymentResultModel(status: PaymentResultModel.approved);
  Object? error;
  final controller = StreamController<TerminalMessageModel>.broadcast();

  Future<void> close() => controller.close();

  @override
  Future<PaymentResultModel> pay(PaymentRequestModel request) async {
    final pending = error;
    if (pending != null) throw pending;
    return result;
  }

  @override
  Stream<TerminalMessageModel> get messages => controller.stream;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('PaymentRequestModel', () {
    test('converts the entity, JSON and the plugin request', () {
      final model = PaymentRequestModel.fromEntity(_request);
      final json = model.toJson();

      expect(json, {
        'orderId': 'ORD-1',
        'amountInCents': 2590,
        'method': 'credit',
        'installments': 3,
      });
      final back = PaymentRequestModel.fromJson(json).toEntity();
      expect(back.method, PaymentMethod.credit);
      expect(back.installments, 3);

      final plugin = model.toPlugin();
      expect(plugin.method, pos.PaymentMethod.credit);
      expect(plugin.amountInCents, 2590);
    });
  });

  group('PaymentResultModel', () {
    test('reads every plugin result', () {
      expect(
        PaymentResultModel.fromPlugin(const pos.PaymentApproved(
          transactionId: 'NP-1',
          authorizationCode: 'A1',
          cardBrand: 'Elo',
          maskedPan: '**** 5100',
        )).toJson(),
        {
          'status': 'approved',
          'transactionId': 'NP-1',
          'authorizationCode': 'A1',
          'cardBrand': 'Elo',
          'maskedPan': '**** 5100',
        },
      );
      expect(
        PaymentResultModel.fromPlugin(const pos.PaymentDeclined(
                errorCode: pos.PosErrorCode.insufficientFunds))
            .errorCode,
        'INSUFFICIENT_FUNDS',
      );
      expect(PaymentResultModel.fromPlugin(const pos.PaymentTimedOut()).status,
          'timedOut');
    });

    test('JSON round trip keeps every field', () {
      const model = PaymentResultModel(
        status: 'failed',
        errorCode: 'TERMINAL_ERROR',
        message: 'Chip error',
      );

      final back = PaymentResultModel.fromJson(model.toJson());

      expect(back.status, 'failed');
      expect(back.errorCode, 'TERMINAL_ERROR');
      expect(back.message, 'Chip error');
    });

    test('toOutcome builds the receipt of an approved payment', () {
      final time = DateTime(2026, 11, 26, 10);
      const model = PaymentResultModel(
        status: 'approved',
        transactionId: 'NP-1',
        authorizationCode: 'A1',
        cardBrand: 'Elo',
        maskedPan: '**** 5100',
      );

      final outcome = model.toOutcome(_request, time) as ApprovedPayment;

      expect(outcome.receipt.transactionId, 'NP-1');
      expect(outcome.receipt.approvedAt, time);
      expect(outcome.receipt.request, same(_request));
    });

    test('toOutcome maps each rejection to a reason', () {
      RejectionReason reasonOf(PaymentResultModel model) =>
          (model.toOutcome(_request, DateTime(2026)) as RejectedPayment).reason;

      expect(
        reasonOf(const PaymentResultModel(
            status: 'declined', errorCode: 'INSUFFICIENT_FUNDS')),
        RejectionReason.insufficientFunds,
      );
      expect(reasonOf(const PaymentResultModel(status: 'declined')),
          RejectionReason.declined);
      expect(reasonOf(const PaymentResultModel(status: 'cancelled')),
          RejectionReason.cancelledByCustomer);
      expect(reasonOf(const PaymentResultModel(status: 'timedOut')),
          RejectionReason.timedOut);
      expect(reasonOf(const PaymentResultModel(status: 'failed')),
          RejectionReason.terminalError);
    });
  });

  group('TerminalMessageModel', () {
    test('reads plugin events and survives a JSON round trip', () {
      final time = DateTime(2026, 11, 26, 10);
      final model = TerminalMessageModel.fromPlugin(pos.PaymentDisplayMessage(
        message: 'Digite a senha',
        timestamp: time,
        orderId: 'ORD-1',
      ));

      final entity = TerminalMessageModel.fromJson(model.toJson()).toEntity();

      expect(entity.kind, TerminalMessageKind.display);
      expect(entity.text, 'Digite a senha');
      expect(entity.orderId, 'ORD-1');
      expect(entity.time, time);
      expect(
        TerminalMessageModel.fromPlugin(
                pos.PaymentProcessingStarted(timestamp: time))
            .toEntity()
            .kind,
        TerminalMessageKind.processing,
      );
    });
  });

  group('PosPaymentDatasource', () {
    late FakePosPlatform platform;
    late PosPaymentDatasource datasource;

    setUp(() {
      platform = FakePosPlatform(stepDelay: Duration.zero);
      final kit = pos.PosPaymentKit(platform: platform);
      datasource = PosPaymentDatasource(
        kit,
        TerminalDatasource(
            kit, TerminalSettingsStorage(), AppLanguageStorage()),
      );
    });

    tearDown(() => platform.close());

    test('starts the terminal once, then pays', () async {
      final request = PaymentRequestModel.fromEntity(_request);

      final first = await datasource.pay(request);
      await datasource.pay(request);

      expect(platform.initializeCalls, hasLength(1));
      expect(platform.payRequests, hasLength(2));
      expect(first.status, PaymentResultModel.approved);
      expect(platform.payRequests.first.installments, 3);
    });

    test('forwards the terminal events', () async {
      final kinds = <String>[];
      final subscription = datasource.messages.listen((m) => kinds.add(m.kind));

      await datasource.pay(PaymentRequestModel.fromEntity(_request));
      await pumpEventQueue();
      await subscription.cancel();

      expect(
          kinds, ['display', 'cardRead', 'display', 'processing', 'finished']);
    });
  });

  group('CheckoutRepositoryImpl', () {
    late _FakeDatasource datasource;
    late TransactionsLocalDatasource history;
    late CheckoutRepositoryImpl repository;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      datasource = _FakeDatasource();
      history = TransactionsLocalDatasource();
      repository = CheckoutRepositoryImpl(
        datasource,
        history,
        TerminalDatasource(
          pos.PosPaymentKit(platform: FakePosPlatform()),
          TerminalSettingsStorage(),
          AppLanguageStorage(),
        ),
      );
    });

    test('saves an approved payment in the history', () async {
      datasource.result = const PaymentResultModel(
        status: 'approved',
        transactionId: 'NP-1',
        authorizationCode: 'A1',
        cardBrand: 'Elo',
        maskedPan: '**** 5100',
      );

      await repository.pay(_request);

      final saved = (await history.readAll()).single;
      expect(saved.transactionId, 'NP-1');
      expect(saved.orderId, 'ORD-1');
      expect(saved.amountInCents, 2590);
      expect(saved.method, 'credit');
      expect(saved.installments, 3);
      expect(saved.gateway, 'novaPay');
      expect(saved.status, 'approved');
    });

    test('does not save payments that were not approved', () async {
      datasource.result = const PaymentResultModel(status: 'declined');

      await repository.pay(_request);

      expect(await history.readAll(), isEmpty);
    });

    tearDown(() => datasource.close());

    test('returns the outcome of the payment', () async {
      datasource.result = const PaymentResultModel(
          status: 'declined', errorCode: 'INSUFFICIENT_FUNDS');

      final outcome = await repository.pay(_request);

      expect(
        outcome,
        isA<RejectedPayment>().having(
            (o) => o.reason, 'reason', RejectionReason.insufficientFunds),
      );
    });

    test('turns plugin errors into CheckoutException', () async {
      Future<CheckoutException> errorFor(Object error) async {
        datasource.error = error;
        try {
          await repository.pay(_request);
        } on CheckoutException catch (e) {
          return e;
        }
        throw StateError('no exception');
      }

      final busy = await errorFor(
          const pos.PosPaymentException(pos.PosErrorCode.gatewayBusy));
      expect(busy.failure, CheckoutFailure.busy);
      expect(busy.failure.canRetry, isTrue);

      final notReady = await errorFor(
          const pos.PosPaymentException(pos.PosErrorCode.notInitialized));
      expect(notReady.failure, CheckoutFailure.notReady);

      final other = await errorFor(
          const pos.PosPaymentException(pos.PosErrorCode.invalidResponse));
      expect(other.failure, CheckoutFailure.unexpected);
      expect(other.detail, contains('INVALID_RESPONSE'));

      final invalid = await errorFor(ArgumentError('bad amount'));
      expect(invalid.failure, CheckoutFailure.invalidPayment);
      expect(invalid.failure.canRetry, isFalse);
    });

    test('maps the terminal messages to entities', () async {
      final next = repository.messages.first;
      datasource.controller.add(const TerminalMessageModel(
          kind: 'cardRead', timestamp: 0, text: 'Chip'));

      final message = await next;

      expect(message.kind, TerminalMessageKind.cardRead);
      expect(message.text, 'Chip');
    });
  });
}
