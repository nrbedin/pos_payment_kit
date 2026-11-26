import '../entities/cancellation_outcome.dart';
import '../entities/transaction.dart';

/// What the transactions module needs.
abstract interface class TransactionsRepository {
  /// Every transaction in the history, newest first.
  Future<List<Transaction>> list();

  /// The transaction [id], or null when it is not in the history.
  Future<Transaction?> find(String id);

  /// Cancels (voids) the transaction [id] on the terminal and, when it
  /// works, marks it as cancelled in the history.
  Future<CancellationOutcome> cancel(String id);
}
