import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:flutter_modular/flutter_modular.dart';

import '../../../../core/formatters/date_time.dart';
import '../../../../core/formatters/money.dart';
import '../../../../core/l10n/l10n.dart';
import '../../domain/entities/transaction.dart';
import '../controller/transactions_controller.dart';
import '../mobx/transactions_state.dart';
import '../transactions_texts.dart';
import '../widgets/status_chip.dart';

/// Detail of one transaction, with "Cancel transaction".
class TransactionDetailPage extends StatefulWidget {
  /// Creates the screen for the transaction [transactionId].
  const TransactionDetailPage({required this.transactionId, super.key});

  final String transactionId;

  @override
  State<TransactionDetailPage> createState() => _TransactionDetailPageState();
}

class _TransactionDetailPageState extends State<TransactionDetailPage> {
  final _controller = Modular.get<TransactionsController>();

  @override
  void initState() {
    super.initState();
    _controller.openDetail(widget.transactionId);
  }

  Future<void> _confirmCancel(Transaction transaction) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.cancelDialogTitle),
        content:
            Text(l10n.cancelDialogBody(formatCents(transaction.amountInCents))),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancelDialogKeep),
          ),
          FilledButton(
            key: const Key('confirm-cancel'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.cancelTransactionButton),
          ),
        ],
      ),
    );
    if (confirmed ?? false) await _controller.cancelTransaction();
  }

  @override
  Widget build(BuildContext context) {
    final store = _controller.store;
    final l10n = context.l10n;
    return Observer(
      // No way back while the terminal cancels.
      builder: (_) => PopScope(
        canPop: !store.isCancelling,
        child: Scaffold(
          appBar: AppBar(
            title: Text(l10n.detailTitle),
            automaticallyImplyLeading: !store.isCancelling,
          ),
          body: switch (store.detail) {
            DetailLoading() => const Center(child: CircularProgressIndicator()),
            DetailNotFound() => Center(
                key: const Key('detail-not-found'),
                child: Text(l10n.detailNotFound),
              ),
            DetailLoaded(:final transaction) => _Detail(
                transaction: transaction,
                cancellation: store.cancellation,
                onCancel: () => _confirmCancel(transaction),
              ),
          },
        ),
      ),
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail({
    required this.transaction,
    required this.cancellation,
    required this.onCancel,
  });

  final Transaction transaction;
  final CancellationState cancellation;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final rows = <(String, String)>[
      (
        l10n.fieldMethod,
        l10n.paymentMethodWithInstallments(
            transaction.method, transaction.installments),
      ),
      if (transaction.cardBrand != null)
        (l10n.fieldCard, transaction.cardBrand!),
      if (transaction.maskedPan != null)
        (l10n.fieldNumber, transaction.maskedPan!),
      (l10n.fieldAuthorization, transaction.authorizationCode),
      (l10n.fieldTransaction, transaction.id),
      (l10n.fieldOrder, transaction.orderId),
      (
        l10n.fieldGateway,
        transaction.gateway?.label ?? l10n.statusUnknownGateway,
      ),
      (l10n.fieldApprovedAt, formatDateTime(transaction.approvedAt)),
      if (transaction.cancelledAt != null)
        (l10n.fieldCancelledAt, formatDateTime(transaction.cancelledAt!)),
    ];

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(
          formatCents(transaction.amountInCents),
          textAlign: TextAlign.center,
          style: theme.textTheme.displaySmall,
        ),
        const SizedBox(height: 8),
        Center(
          child: StatusChip(transaction.status, key: const Key('status')),
        ),
        const SizedBox(height: 16),
        Card(
          child: Column(
            children: [
              for (final (label, value) in rows)
                ListTile(
                  dense: true,
                  title: Text(label),
                  trailing:
                      SelectableText(value, style: theme.textTheme.bodyMedium),
                ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        ..._cancellationSection(theme, l10n),
      ],
    );
  }

  List<Widget> _cancellationSection(ThemeData theme, AppLocalizations l10n) {
    final banner = switch (cancellation) {
      CancellationIdle() => null,
      CancellationInProgress() => _Banner(
          key: const Key('cancelling'),
          icon: const SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          text: l10n.cancelInProgress,
        ),
      CancellationDone() => _Banner(
          key: const Key('cancel-done'),
          icon: const Icon(Icons.check_circle_outline),
          text: l10n.cancelDone,
        ),
      CancellationFailed(:final reason) => _Banner(
          key: const Key('cancel-failed'),
          icon: Icon(Icons.error_outline, color: theme.colorScheme.error),
          text: l10n.cancellationRefusal(reason),
        ),
    };
    final canTry = transaction.canCancel &&
        switch (cancellation) {
          CancellationIdle() => true,
          CancellationFailed(:final reason) => reason.canRetry,
          CancellationInProgress() || CancellationDone() => false,
        };
    return [
      if (banner != null) banner,
      if (canTry) ...[
        const SizedBox(height: 16),
        OutlinedButton.icon(
          key: const Key('cancel-transaction'),
          onPressed: onCancel,
          icon: const Icon(Icons.undo),
          label: Text(l10n.cancelTransactionButton),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
            foregroundColor: theme.colorScheme.error,
          ),
        ),
      ],
    ];
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.icon, required this.text, super.key});

  final Widget icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(leading: icon, title: Text(text)),
    );
  }
}
