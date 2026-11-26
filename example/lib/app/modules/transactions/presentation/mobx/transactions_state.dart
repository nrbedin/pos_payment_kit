import '../../domain/entities/transaction.dart';
import '../../domain/enums/cancellation_refusal.dart';

/// States of the history list.
sealed class HistoryState {
  const HistoryState();
}

/// Reading the history.
final class HistoryLoading extends HistoryState {
  const HistoryLoading();
}

/// The history has transactions, newest first.
final class HistoryLoaded extends HistoryState {
  const HistoryLoaded(this.transactions);

  final List<Transaction> transactions;
}

/// No payment was approved yet.
final class HistoryEmpty extends HistoryState {
  const HistoryEmpty();
}

/// The history could not be read.
final class HistoryFailed extends HistoryState {
  const HistoryFailed(this.message);

  final String message;
}

/// States of the detail screen.
sealed class DetailState {
  const DetailState();
}

/// Reading the transaction.
final class DetailLoading extends DetailState {
  const DetailLoading();
}

/// The transaction is not in the history.
final class DetailNotFound extends DetailState {
  const DetailNotFound();
}

/// The transaction to show.
final class DetailLoaded extends DetailState {
  const DetailLoaded(this.transaction);

  final Transaction transaction;
}

/// States of a cancellation on the detail screen.
sealed class CancellationState {
  const CancellationState();
}

/// No cancellation was asked for.
final class CancellationIdle extends CancellationState {
  const CancellationIdle();
}

/// The terminal is cancelling. The operator cannot leave the screen.
final class CancellationInProgress extends CancellationState {
  const CancellationInProgress();
}

/// The transaction was cancelled.
final class CancellationDone extends CancellationState {
  const CancellationDone();
}

/// The cancellation did not go through.
final class CancellationFailed extends CancellationState {
  const CancellationFailed(this.reason);

  final CancellationRefusal reason;
}
