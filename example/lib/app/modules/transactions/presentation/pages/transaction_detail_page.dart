import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:flutter_modular/flutter_modular.dart';

import '../../../../core/formatters/date_time.dart';
import '../../../../core/formatters/money.dart';
import '../../domain/entities/transaction.dart';
import '../controller/transactions_controller.dart';
import '../mobx/transactions_state.dart';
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
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel this transaction?'),
        content: Text(
          '${formatCents(transaction.amountInCents)} goes back to the '
          'customer. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep it'),
          ),
          FilledButton(
            key: const Key('confirm-cancel'),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Cancel transaction'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) await _controller.cancelTransaction();
  }

  @override
  Widget build(BuildContext context) {
    final store = _controller.store;
    return Observer(
      // No way back while the terminal cancels.
      builder: (_) => PopScope(
        canPop: !store.isCancelling,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Transaction'),
            automaticallyImplyLeading: !store.isCancelling,
          ),
          body: switch (store.detail) {
            DetailLoading() => const Center(child: CircularProgressIndicator()),
            DetailNotFound() => const Center(
                key: Key('detail-not-found'),
                child: Text('This transaction is not in the history.'),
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
    final rows = <(String, String)>[
      (
        'Method',
        transaction.installments > 1
            ? '${transaction.methodLabel} · ${transaction.installments}x'
            : transaction.methodLabel
      ),
      if (transaction.cardBrand != null) ('Card', transaction.cardBrand!),
      if (transaction.maskedPan != null) ('Number', transaction.maskedPan!),
      ('Authorization', transaction.authorizationCode),
      ('Transaction', transaction.id),
      ('Order', transaction.orderId),
      ('Gateway', transaction.gatewayLabel),
      ('Approved', formatDateTime(transaction.approvedAt)),
      if (transaction.cancelledAt != null)
        ('Cancelled', formatDateTime(transaction.cancelledAt!)),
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
        ..._cancellationSection(theme),
      ],
    );
  }

  List<Widget> _cancellationSection(ThemeData theme) {
    final banner = switch (cancellation) {
      CancellationIdle() => null,
      CancellationInProgress() => const _Banner(
          key: Key('cancelling'),
          icon: SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          text: 'Cancelling on the terminal... Do not leave this screen.',
        ),
      CancellationDone() => const _Banner(
          key: Key('cancel-done'),
          icon: Icon(Icons.check_circle_outline),
          text: 'Transaction cancelled.',
        ),
      CancellationFailed(:final reason) => _Banner(
          key: const Key('cancel-failed'),
          icon: Icon(Icons.error_outline, color: theme.colorScheme.error),
          text: reason.message,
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
          label: const Text('Cancel transaction'),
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
