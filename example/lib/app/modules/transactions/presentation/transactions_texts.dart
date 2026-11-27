import '../../../core/l10n/l10n.dart';
import '../domain/enums/cancellation_refusal.dart';
import '../domain/enums/transaction_status.dart';

/// UI texts of the transactions module, from its enums.
extension TransactionsTexts on AppLocalizations {
  String transactionStatus(TransactionStatus status) => switch (status) {
        TransactionStatus.approved => statusApproved,
        TransactionStatus.cancelled => statusCancelled,
      };

  String cancellationRefusal(CancellationRefusal reason) => switch (reason) {
        CancellationRefusal.notFound => refusalNotFound,
        CancellationRefusal.alreadyCancelled => refusalAlreadyCancelled,
        CancellationRefusal.busy => terminalBusy,
        CancellationRefusal.timedOut => refusalTimedOut,
        CancellationRefusal.terminalError => refusalTerminalError,
      };
}
