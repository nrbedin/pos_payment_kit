// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transactions_store.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$TransactionsStore on TransactionsStoreBase, Store {
  Computed<bool>? _$isCancellingComputed;

  @override
  bool get isCancelling =>
      (_$isCancellingComputed ??= Computed<bool>(() => super.isCancelling,
              name: 'TransactionsStoreBase.isCancelling'))
          .value;

  late final _$historyAtom =
      Atom(name: 'TransactionsStoreBase.history', context: context);

  @override
  HistoryState get history {
    _$historyAtom.reportRead();
    return super.history;
  }

  @override
  set history(HistoryState value) {
    _$historyAtom.reportWrite(value, super.history, () {
      super.history = value;
    });
  }

  late final _$detailAtom =
      Atom(name: 'TransactionsStoreBase.detail', context: context);

  @override
  DetailState get detail {
    _$detailAtom.reportRead();
    return super.detail;
  }

  @override
  set detail(DetailState value) {
    _$detailAtom.reportWrite(value, super.detail, () {
      super.detail = value;
    });
  }

  late final _$cancellationAtom =
      Atom(name: 'TransactionsStoreBase.cancellation', context: context);

  @override
  CancellationState get cancellation {
    _$cancellationAtom.reportRead();
    return super.cancellation;
  }

  @override
  set cancellation(CancellationState value) {
    _$cancellationAtom.reportWrite(value, super.cancellation, () {
      super.cancellation = value;
    });
  }

  late final _$TransactionsStoreBaseActionController =
      ActionController(name: 'TransactionsStoreBase', context: context);

  @override
  void setHistory(HistoryState value) {
    final _$actionInfo = _$TransactionsStoreBaseActionController.startAction(
        name: 'TransactionsStoreBase.setHistory');
    try {
      return super.setHistory(value);
    } finally {
      _$TransactionsStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void setDetail(DetailState value) {
    final _$actionInfo = _$TransactionsStoreBaseActionController.startAction(
        name: 'TransactionsStoreBase.setDetail');
    try {
      return super.setDetail(value);
    } finally {
      _$TransactionsStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void setCancellation(CancellationState value) {
    final _$actionInfo = _$TransactionsStoreBaseActionController.startAction(
        name: 'TransactionsStoreBase.setCancellation');
    try {
      return super.setCancellation(value);
    } finally {
      _$TransactionsStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  String toString() {
    return '''
history: ${history},
detail: ${detail},
cancellation: ${cancellation},
isCancelling: ${isCancelling}
    ''';
  }
}
