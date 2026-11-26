import 'package:pos_checkout_demo/app/core/data/models/transaction_record_model.dart';

/// An approved credit record for tests.
TransactionRecordModel record(String id, {int approvedAt = 1000}) =>
    TransactionRecordModel(
      transactionId: id,
      orderId: 'ORD-$id',
      amountInCents: 2590,
      method: 'credit',
      installments: 1,
      authorizationCode: 'A1',
      gateway: 'novaPay',
      approvedAt: approvedAt,
      cardBrand: 'Elo',
      maskedPan: '**** 5100',
    );
