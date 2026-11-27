import 'package:flutter/material.dart';

import '../../../../core/formatters/date_time.dart';
import '../../../../core/formatters/money.dart';
import '../../../../core/l10n/l10n.dart';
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final request = receipt.request;
    final rows = <(String, String)>[
      (
        l10n.fieldMethod,
        l10n.paymentMethodWithInstallments(
            request.method, request.installments),
      ),
      if (receipt.cardBrand != null) (l10n.fieldCard, receipt.cardBrand!),
      if (receipt.maskedPan != null) (l10n.fieldNumber, receipt.maskedPan!),
      (l10n.fieldAuthorization, receipt.authorizationCode),
      (l10n.fieldTransaction, receipt.transactionId),
      (l10n.fieldOrder, request.orderId),
      (l10n.fieldDate, formatDateTime(receipt.approvedAt)),
    ];

    return Column(
      key: const Key('receipt'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Icon(Icons.check_circle, size: 72, color: theme.colorScheme.primary),
        const SizedBox(height: 8),
        Text(l10n.receiptApproved,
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
          child: Text(l10n.newPaymentButton),
        ),
      ],
    );
  }
}
