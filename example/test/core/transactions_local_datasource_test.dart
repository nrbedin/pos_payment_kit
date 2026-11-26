import 'package:flutter_test/flutter_test.dart';
import 'package:pos_checkout_demo/app/core/data/models/transaction_record_model.dart';
import 'package:pos_checkout_demo/app/core/data/transactions_local_datasource.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fakes/records.dart';

void main() {
  late TransactionsLocalDatasource history;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    history = TransactionsLocalDatasource();
  });

  test('starts empty', () async {
    expect(await history.readAll(), isEmpty);
    expect(await history.find('NP-1'), isNull);
  });

  test('saves records and lists them newest first', () async {
    await history.save(record('NP-1', approvedAt: 1000));
    await history.save(record('NP-2', approvedAt: 3000));
    await history.save(record('NP-3', approvedAt: 2000));

    final ids = [for (final r in await history.readAll()) r.transactionId];
    expect(ids, ['NP-2', 'NP-3', 'NP-1']);
  });

  test('replaces a record with the same transaction id', () async {
    await history.save(record('NP-1'));
    await history.save(record('NP-1').cancelledOn(DateTime(2026, 11, 26)));

    final all = await history.readAll();
    expect(all, hasLength(1));
    expect(all.single.status, TransactionRecordModel.cancelled);
    expect(
        all.single.cancelledAt, DateTime(2026, 11, 26).millisecondsSinceEpoch);
  });

  test('saves at the same time do not lose each other', () async {
    await Future.wait([
      for (var i = 0; i < 10; i++) history.save(record('NP-$i', approvedAt: i)),
    ]);

    expect(await history.readAll(), hasLength(10));
  });

  test('JSON round trip keeps every field', () {
    final original = record('NP-1').cancelledOn(DateTime(2026));

    final back = TransactionRecordModel.fromJson(original.toJson());

    expect(back.toJson(), original.toJson());
  });

  test('skips entries it cannot read and survives bad JSON', () async {
    SharedPreferences.setMockInitialValues({
      TransactionsLocalDatasource.storageKey:
          '[{"transactionId":"NP-1"},${_validJson()}]',
    });
    expect((await history.readAll()).single.transactionId, 'NP-2');

    SharedPreferences.setMockInitialValues(
        {TransactionsLocalDatasource.storageKey: 'not json'});
    expect(await TransactionsLocalDatasource().readAll(), isEmpty);
  });
}

String _validJson() =>
    '{"transactionId":"NP-2","orderId":"O","amountInCents":1,'
    '"method":"pix","installments":1,"authorizationCode":"A",'
    '"gateway":"simPay","approvedAt":1,"status":"approved"}';
