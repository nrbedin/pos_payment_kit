import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'models/transaction_record_model.dart';

/// Local history of approved payments, as a JSON list in
/// shared_preferences.
///
/// Writes run one after the other, so two saves at the same time never
/// lose each other's change. Entries that cannot be read are skipped.
class TransactionsLocalDatasource {
  /// Key of the history in shared_preferences.
  static const storageKey = 'transactions.v1';

  Future<void> _lastWrite = Future.value();

  /// Every record, newest first.
  Future<List<TransactionRecordModel>> readAll() async {
    await _lastWrite;
    final records = await _read();
    records.sort((a, b) => b.approvedAt.compareTo(a.approvedAt));
    return records;
  }

  /// The record of [transactionId], or null.
  Future<TransactionRecordModel?> find(String transactionId) async {
    for (final record in await readAll()) {
      if (record.transactionId == transactionId) return record;
    }
    return null;
  }

  /// Adds [record], or replaces the one with the same transaction id.
  Future<void> save(TransactionRecordModel record) {
    final write = _lastWrite.then((_) async {
      final records = await _read()
        ..removeWhere((r) => r.transactionId == record.transactionId)
        ..add(record);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        storageKey,
        jsonEncode([for (final r in records) r.toJson()]),
      );
    });
    // A failed write must not block the next ones.
    _lastWrite = write.catchError((Object _) {});
    return write;
  }

  Future<List<TransactionRecordModel>> _read() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(storageKey);
    if (raw == null) return [];
    final Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException {
      return [];
    }
    if (decoded is! List<Object?>) return [];
    final records = <TransactionRecordModel>[];
    for (final item in decoded) {
      if (item is! Map<String, Object?>) continue;
      try {
        records.add(TransactionRecordModel.fromJson(item));
      } on TypeError {
        // Skip an entry with missing or wrong fields.
      }
    }
    return records;
  }
}
