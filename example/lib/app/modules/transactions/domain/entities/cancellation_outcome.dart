import '../enums/cancellation_refusal.dart';
import 'transaction.dart';

/// Result of cancelling a transaction.
sealed class CancellationOutcome {
  const CancellationOutcome();
}

/// The transaction was cancelled; [transaction] has the new status.
final class TransactionCancelled extends CancellationOutcome {
  /// Creates the outcome.
  const TransactionCancelled(this.transaction);

  final Transaction transaction;
}

/// The cancellation did not go through.
final class CancellationRefused extends CancellationOutcome {
  /// Creates the outcome.
  const CancellationRefused(this.reason);

  final CancellationRefusal reason;
}
