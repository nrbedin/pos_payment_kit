import 'package:mobx/mobx.dart';

import 'transactions_state.dart';

part 'transactions_store.g.dart';

/// Observable state of the history and detail screens.
///
/// It only holds the state; `TransactionsController` decides the
/// transitions.
class TransactionsStore = TransactionsStoreBase with _$TransactionsStore;

/// Base of [TransactionsStore], used by mobx_codegen.
abstract class TransactionsStoreBase with Store {
  /// State of the history list.
  @observable
  HistoryState history = const HistoryLoading();

  /// State of the detail screen.
  @observable
  DetailState detail = const DetailLoading();

  /// State of the cancellation on the detail screen.
  @observable
  CancellationState cancellation = const CancellationIdle();

  /// Whether the terminal is cancelling. While it is, the operator cannot
  /// leave the detail screen.
  @computed
  bool get isCancelling => cancellation is CancellationInProgress;

  @action
  void setHistory(HistoryState value) => history = value;

  @action
  void setDetail(DetailState value) => detail = value;

  @action
  void setCancellation(CancellationState value) => cancellation = value;
}
