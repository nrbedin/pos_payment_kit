import '../../domain/entities/cancellation_outcome.dart';
import '../../domain/enums/cancellation_refusal.dart';
import '../../domain/repositories/transactions_repository.dart';
import '../mobx/transactions_state.dart';
import '../mobx/transactions_store.dart';

/// Rules of the history and detail screens.
class TransactionsController {
  /// Creates the controller.
  TransactionsController(this._repository, this.store);

  final TransactionsRepository _repository;

  /// Observable state of the screens.
  final TransactionsStore store;

  /// Reads the history.
  Future<void> loadHistory() async {
    if (store.history is! HistoryLoaded) {
      store.setHistory(const HistoryLoading());
    }
    try {
      final transactions = await _repository.list();
      store.setHistory(transactions.isEmpty
          ? const HistoryEmpty()
          : HistoryLoaded(transactions));
    } on Exception {
      store.setHistory(
          const HistoryFailed('The history could not be read. Try again.'));
    }
  }

  /// Reads the transaction [id] for the detail screen.
  Future<void> openDetail(String id) async {
    store
      ..setDetail(const DetailLoading())
      ..setCancellation(const CancellationIdle());
    try {
      final transaction = await _repository.find(id);
      store.setDetail(transaction == null
          ? const DetailNotFound()
          : DetailLoaded(transaction));
    } on Exception {
      store.setDetail(const DetailNotFound());
    }
  }

  /// Cancels the transaction on the detail screen. Does nothing while a
  /// cancellation runs or when it cannot be cancelled.
  Future<void> cancelTransaction() async {
    final detail = store.detail;
    if (store.isCancelling ||
        detail is! DetailLoaded ||
        !detail.transaction.canCancel) {
      return;
    }
    store.setCancellation(const CancellationInProgress());

    final CancellationOutcome outcome;
    try {
      outcome = await _repository.cancel(detail.transaction.id);
    } on Exception {
      store.setCancellation(
          const CancellationFailed(CancellationRefusal.terminalError));
      return;
    }

    switch (outcome) {
      case TransactionCancelled(:final transaction):
        store
          ..setDetail(DetailLoaded(transaction))
          ..setCancellation(const CancellationDone());
      case CancellationRefused(:final reason):
        if (reason == CancellationRefusal.alreadyCancelled) {
          // The history was updated: show the new status.
          final updated = await _repository.find(detail.transaction.id);
          if (updated != null) store.setDetail(DetailLoaded(updated));
        }
        store.setCancellation(CancellationFailed(reason));
    }
    // The list behind the detail screen shows the new status too.
    await loadHistory();
  }
}
