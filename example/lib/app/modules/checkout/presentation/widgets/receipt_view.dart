import 'package:flutter/material.dart';

import '../../../../core/formatters/money.dart';
import '../../domain/entities/receipt.dart';

/// Receipt of an approved payment.
class ReceiptView extends StatelessWidget {
  /// Creates the view.
  const ReceiptView({
    required this.receipt,
    required this.onNewPayment,
    super.key,
  });

  /// Proof of the payment.
  final Receipt receipt;

  /// Starts a new payment.
  final VoidCallback onNewPayment;

  static String _time(DateTime time) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${time.year}-${two(time.month)}-${two(time.day)} '
        '${two(time.hour)}:${two(time.minute)}:${two(time.second)}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final request = receipt.request;
    final rows = <(String, String)>[
      (
        'Method',
        request.installments > 1
            ? '${request.method.label} · ${request.installments}x'
            : request.method.label
      ),
      if (receipt.cardBrand != null) ('Card', receipt.cardBrand!),
      if (receipt.maskedPan != null) ('Number', receipt.maskedPan!),
      ('Authorization', receipt.authorizationCode),
      ('Transaction', receipt.transactionId),
      ('Order', request.orderId),
      ('Date', _time(receipt.approvedAt)),
    ];

    return Column(
      key: const Key('receipt'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Icon(Icons.check_circle, size: 72, color: theme.colorScheme.primary),
        const SizedBox(height: 8),
        Text('Payment approved',
            textAlign: TextAlign.center, style: theme.textTheme.titleLarge),
        Text(
          formatCents(request.amountInCents),
          textAlign: TextAlign.center,
          style: theme.textTheme.displaySmall,
        ),
        const SizedBox(height: 4),
        Text('Café Aurora',
            textAlign: TextAlign.center, style: theme.textTheme.bodyMedium),
        const SizedBox(height: 24),
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              children: [
                for (final (label, value) in rows)
                  ListTile(
                    dense: true,
                    title: Text(label),
                    trailing: SelectableText(value,
                        style: theme.textTheme.bodyMedium),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        FilledButton(
          key: const Key('new-payment'),
          onPressed: onNewPayment,
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          child: const Text('New payment'),
        ),
      ],
    );
  }
}
